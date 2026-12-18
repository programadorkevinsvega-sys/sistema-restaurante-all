#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
POSTGRES_SSH="${POSTGRES_SSH:-ubuntu@postgres}"
REDIS_SSH="${REDIS_SSH:-ubuntu@redis}"

create_or_update_secret() {
  local secret_id="$1"
  local secret_json="$2"

  if aws secretsmanager describe-secret \
    --region "$AWS_REGION" \
    --secret-id "$secret_id" >/dev/null 2>&1
  then
    aws secretsmanager put-secret-value \
      --region "$AWS_REGION" \
      --secret-id "$secret_id" \
      --secret-string "$secret_json" >/dev/null
  else
    aws secretsmanager create-secret \
      --region "$AWS_REGION" \
      --name "$secret_id" \
      --secret-string "$secret_json" >/dev/null
  fi
}

random_password() {
  openssl rand -base64 36 | tr -d '\n'
}

put_string_parameter() {
  local name="$1"
  local value="$2"
  aws ssm put-parameter \
    --region "$AWS_REGION" \
    --name "$name" \
    --type String \
    --value "$value" \
    --overwrite >/dev/null
}

put_secure_parameter() {
  local name="$1"
  local value="$2"
  aws ssm put-parameter \
    --region "$AWS_REGION" \
    --name "$name" \
    --type SecureString \
    --key-id alias/aws/ssm \
    --value "$value" \
    --overwrite >/dev/null
}

put_string_parameter /restaurant-os/staging/postgres/database restaurant_os
put_string_parameter /restaurant-os/staging/postgres/host 100.124.217.53
put_string_parameter /restaurant-os/staging/postgres/port 5432
put_string_parameter /restaurant-os/staging/redis/host 10.0.12.19
put_string_parameter /restaurant-os/staging/redis/port 6379
put_string_parameter /restaurant-os/staging/nats/host 10.0.12.19
put_string_parameter /restaurant-os/staging/nats/port 4222

declare -A pg_roles=(
  [migrator]=restaurant_migrator
  [admin_platform]=restaurant_admin_platform
  [admin_bff]=restaurant_admin_bff
  [public_backend]=restaurant_public_backend
  [public_bff]=restaurant_public_bff
)

pg_sql_file=$(mktemp)
trap 'rm -f "$pg_sql_file"' EXIT

for secret_key in "${!pg_roles[@]}"; do
  role="${pg_roles[$secret_key]}"
  secret_id="restaurant-os/staging/postgres/$secret_key"

  if aws secretsmanager describe-secret \
    --region "$AWS_REGION" \
    --secret-id "$secret_id" >/dev/null 2>&1
  then
    password="$(
      aws secretsmanager get-secret-value \
        --region "$AWS_REGION" \
        --secret-id "$secret_id" \
        --query SecretString \
        --output text |
        python3 -c 'import json,sys; print(json.load(sys.stdin)["password"])'
    )"
  else
    password="$(random_password)"
  fi

  secret_json="$(
    python3 -c 'import json,sys; print(json.dumps({"username":sys.argv[1],"password":sys.argv[2],"host":"100.124.217.53","port":5432,"database":"restaurant_os"}))' \
      "$role" "$password"
  )"
  create_or_update_secret "$secret_id" "$secret_json"
  put_secure_parameter "/restaurant-os/staging/postgres/credentials/$secret_key" "$secret_json"

  password_sql="$(
    python3 -c 'import sys; print(sys.argv[1].replace(chr(39), chr(39) * 2).replace(chr(92), chr(92) * 2))' "$password"
  )"
  printf "ALTER ROLE %s LOGIN PASSWORD '%s';\n" "$role" "$password_sql" >>"$pg_sql_file"
done

ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
  "sudo -A -u postgres psql -X -v ON_ERROR_STOP=1 -d postgres" <"$pg_sql_file"

redis_secret_id="restaurant-os/staging/redis/acl"
if aws secretsmanager describe-secret \
  --region "$AWS_REGION" \
  --secret-id "$redis_secret_id" >/dev/null 2>&1
then
  redis_password="$(
    aws secretsmanager get-secret-value \
      --region "$AWS_REGION" \
      --secret-id "$redis_secret_id" \
      --query SecretString \
      --output text |
      python3 -c 'import json,sys; print(json.load(sys.stdin)["password"])'
  )"
else
  redis_password="$(random_password)"
fi

redis_json="$(
  python3 -c 'import json,sys; print(json.dumps({"username":"restaurant-os-cache","password":sys.argv[1],"host":"10.0.12.19","port":6379,"tls":True,"prefix":"restaurant-os:*"}))' \
    "$redis_password"
)"
create_or_update_secret "$redis_secret_id" "$redis_json"
put_secure_parameter /restaurant-os/staging/redis/credentials "$redis_json"

redis_password_hash="$(printf '%s' "$redis_password" | sha256sum | awk '{print $1}')"
ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
  "sudo -A bash -s" <<REDIS_ACL
set -euo pipefail
acl_file=/etc/redis/users.acl
backup=\${acl_file}.pre-restaurant-os-\$(date -u +%Y%m%dT%H%M%SZ)
cp -a "\$acl_file" "\$backup"
tmp_file=\$(mktemp)
grep -v '^user restaurant-os-cache ' "\$acl_file" >"\$tmp_file"
printf 'user restaurant-os-cache on #%s ~restaurant-os:* +@all -@dangerous\\n' '$redis_password_hash' >>"\$tmp_file"
install -o root -g redis -m 0640 "\$tmp_file" "\$acl_file"
rm -f "\$tmp_file"
systemctl restart redis-native
REDIS_ACL

nats_secret_id="restaurant-os/staging/nats/authorization"
nats_json="$(
  python3 -c 'import json; print(json.dumps({"identity":"CN=restaurant-os-nats","publish":"restaurant.os.>","subscribe":"_INBOX.>","server":"tls://10.0.12.19:4222"}))'
)"
create_or_update_secret "$nats_secret_id" "$nats_json"
put_secure_parameter /restaurant-os/staging/nats/authorization "$nats_json"

ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
  "sudo -A bash -s" <<NATS_AUTH
set -euo pipefail
auth_file=/etc/ensambria/nats/authorization.conf
backup=\${auth_file}.pre-restaurant-os-\$(date -u +%Y%m%dT%H%M%SZ)
cp -a "\$auth_file" "\$backup"
tmp_file=\$(mktemp)
python3 - "\$auth_file" "\$tmp_file" <<'PY'
from pathlib import Path
import sys
source = Path(sys.argv[1]).read_text()
target = Path(sys.argv[2])
source = source.replace(
    '    {\\n      user: "CN=ensambria-core"',
    '    {\\n      user: "CN=ensambria-core"',
)
block = '''    {
      user: "CN=restaurant-os-nats"
      permissions {
        publish { allow: ["restaurant.os.>"] }
        subscribe { allow: ["restaurant.os.>","_INBOX.>"] }
      }
    }'''
if 'CN=restaurant-os-nats' not in source:
    source = source.replace(
        '    }\\n  ]\\n}',
        '    },\\n' + block + '\\n  ]\\n}',
    )
target.write_text(source)
PY
install -o root -g nats -m 0640 "\$tmp_file" "\$auth_file"
rm -f "\$tmp_file"
systemctl restart nats-native
NATS_AUTH

policy_name=RestaurantOSRuntimeReadOnly
policy_file=$(mktemp)
cat >"$policy_file" <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ],
      "Resource": "arn:aws:secretsmanager:${AWS_REGION}:939529920494:secret:restaurant-os/staging/*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:GetParametersByPath"
      ],
      "Resource": "arn:aws:ssm:${AWS_REGION}:939529920494:parameter/restaurant-os/staging/*"
    }
  ]
}
POLICY

aws iam put-role-policy \
  --role-name instanceRole \
  --policy-name "$policy_name" \
  --policy-document "file://$policy_file"
rm -f "$policy_file"

printf 'Restaurant OS AWS secrets, parameters and runtime isolation provisioned.\n'
