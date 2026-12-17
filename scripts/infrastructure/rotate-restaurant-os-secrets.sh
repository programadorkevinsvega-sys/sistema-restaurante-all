#!/usr/bin/env bash
set -euo pipefail

# Rotación de credenciales de Restaurant OS (staging) sin Lambda.
#
# Rota las contraseñas de PostgreSQL y Redis, actualizando:
#   - Secrets Manager: restaurant-os/staging/{postgres/<role>,redis/acl}
#   - SSM SecureString: /restaurant-os/staging/{postgres/credentials/<role>,redis/credentials}
#
# No rota restaurant-os/staging/nats/authorization: contiene configuración
# (identity/publish/subscribe/server), no una credencial.
#
# Uso:
#   ./rotate-restaurant-os-secrets.sh --dry-run
#   ./rotate-restaurant-os-secrets.sh --only=pg
#   ./rotate-restaurant-os-secrets.sh --only=redis
#   ./rotate-restaurant-os-secrets.sh

AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_PROFILE_NAME="${AWS_PROFILE_NAME:-default}"
POSTGRES_SSH="${POSTGRES_SSH:-ubuntu@postgres}"
REDIS_SSH="${REDIS_SSH:-ubuntu@redis}"
PG_HOST="${PG_HOST:-100.124.217.53}"
PG_PORT="${PG_PORT:-5432}"
PG_DB="${PG_DB:-restaurant_os}"

DRY_RUN=0
ONLY=""

usage() {
  sed -n '3,17p' "$0" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --only=pg) ONLY="pg" ;;
    --only=redis) ONLY="redis" ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Argumento desconocido: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

log() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

aws_cli() { aws --profile "$AWS_PROFILE_NAME" --region "$AWS_REGION" "$@"; }

random_password() { openssl rand -base64 36 | tr -d '\n'; }

json_pg() {
  python3 -c 'import json,sys; print(json.dumps({"username":sys.argv[1],"password":sys.argv[2],"host":sys.argv[3],"port":int(sys.argv[4]),"database":sys.argv[5]}))' \
    "$1" "$2" "$PG_HOST" "$PG_PORT" "$PG_DB"
}

json_redis() {
  python3 -c 'import json,sys; print(json.dumps({"username":"restaurant-os-cache","password":sys.argv[1],"host":"10.0.12.19","port":6379,"tls":True,"prefix":"restaurant-os:*"}))' \
    "$1"
}

get_secret_json() {
  aws_cli secretsmanager get-secret-value --secret-id "$1" --query SecretString --output text
}

json_field() {
  python3 -c 'import json,sys; print(json.load(sys.stdin)[sys.argv[1]])' "$1"
}

sql_escape() {
  python3 -c 'import sys; print(sys.argv[1].replace(chr(39), chr(39)*2).replace(chr(92), chr(92)*2))' "$1"
}

with_input_file() {
  # Ejecuta un comando aws con --cli-input-json desde un archivo 0600.
  local payload="$1"; shift
  local tmp rc
  tmp="$(mktemp)"
  chmod 0600 "$tmp"
  printf '%s' "$payload" > "$tmp"
  if aws_cli "$@" --cli-input-json "file://$tmp"; then rc=0; else rc=$?; fi
  rm -f "$tmp"
  return $rc
}

put_secret() {
  local secret_id="$1" secret_json="$2" payload
  payload="$(python3 -c 'import json,sys; print(json.dumps({"SecretId":sys.argv[1],"SecretString":sys.argv[2]}))' "$secret_id" "$secret_json")"
  with_input_file "$payload" secretsmanager put-secret-value >/dev/null
}

put_secure_parameter() {
  local name="$1" value="$2" payload
  payload="$(python3 -c 'import json,sys; print(json.dumps({"Name":sys.argv[1],"Value":sys.argv[2],"Type":"SecureString","KeyId":"alias/aws/ssm","Overwrite":True}))' "$name" "$value")"
  with_input_file "$payload" ssm put-parameter >/dev/null
}

alter_role() {
  local role="$1" password="$2" escaped
  escaped="$(sql_escape "$password")"
  printf "ALTER ROLE %s LOGIN PASSWORD '%s';\n" "$role" "$escaped" |
    ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
      "sudo -A -u postgres psql -X -v ON_ERROR_STOP=1 -d postgres" >/dev/null
}

preflight() {
  aws_cli sts get-caller-identity >/dev/null || die "credenciales AWS no disponibles (perfil $AWS_PROFILE_NAME)"
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
    "sudo -A -u postgres psql -X -At -d postgres -c \"select count(*) from pg_roles where rolname in ('restaurant_migrator','restaurant_admin_platform','restaurant_admin_bff','restaurant_public_backend','restaurant_public_bff')\"" |
    grep -qx '5' || die "no se encontraron los 5 roles PostgreSQL esperados"
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
    "sudo -A test -r /etc/redis/users.acl && systemctl is-active --quiet redis-native" ||
    die "Redis no accesible o servicio redis-native inactivo"
  log "Preflight OK (AWS $AWS_REGION, perfil $AWS_PROFILE_NAME, PostgreSQL y Redis accesibles)"
}

rotate_pg() {
  declare -A pg_roles=(
    [migrator]=restaurant_migrator
    [admin_platform]=restaurant_admin_platform
    [admin_bff]=restaurant_admin_bff
    [public_backend]=restaurant_public_backend
    [public_bff]=restaurant_public_bff
  )

  local key role secret_id param old_json old_pw new_pw new_json
  for key in migrator admin_platform admin_bff public_backend public_bff; do
    role="${pg_roles[$key]}"
    secret_id="restaurant-os/staging/postgres/$key"
    param="/restaurant-os/staging/postgres/credentials/$key"

    old_json="$(get_secret_json "$secret_id")" || die "no se pudo leer $secret_id"
    old_pw="$(printf '%s' "$old_json" | json_field password)"
    new_pw="$(random_password)"
    new_json="$(json_pg "$role" "$new_pw")"

    if (( DRY_RUN )); then
      log "DRY: rotaría $secret_id (rol $role) y $param"
      continue
    fi

    alter_role "$role" "$new_pw"
    if ! put_secret "$secret_id" "$new_json"; then
      alter_role "$role" "$old_pw" || true
      die "falló put-secret-value en $secret_id; se revirtió la contraseña del rol $role"
    fi
    if ! put_secure_parameter "$param" "$new_json"; then
      put_secret "$secret_id" "$old_json" || true
      alter_role "$role" "$old_pw" || true
      die "falló put-parameter en $param; se revirtieron secreto y rol $role"
    fi
    log "Rotado $secret_id"
  done
}

redis_acl_update() {
  local backup="$1" hash="$2"
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" "sudo -A bash -s" <<EOF
set -euo pipefail
acl_file=/etc/redis/users.acl
fragment=/etc/redis/restaurant-os.acl
cp -a "\$acl_file" "$backup"
if [[ -f "\$fragment" ]]; then cp -a "\$fragment" "$backup.fragment"; fi
tmp_fragment=\$(mktemp)
printf 'user restaurant-os-cache on #%s ~restaurant-os:* +@all -@dangerous\n' '$hash' >"\$tmp_fragment"
install -o root -g redis -m 0640 "\$tmp_fragment" "\$fragment"
rm -f "\$tmp_fragment"
tmp_file=\$(mktemp)
grep -v '^user restaurant-os-cache ' "\$acl_file" >"\$tmp_file" || true
cat "\$fragment" >>"\$tmp_file"
install -o root -g redis -m 0640 "\$tmp_file" "\$acl_file"
rm -f "\$tmp_file"
systemctl restart redis-native
EOF
}

redis_acl_restore() {
  local backup="$1"
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" "sudo -A bash -s" <<EOF
set -euo pipefail
install -o root -g redis -m 0640 "$backup" /etc/redis/users.acl
if [[ -f "$backup.fragment" ]]; then
  install -o root -g redis -m 0640 "$backup.fragment" /etc/redis/restaurant-os.acl
else
  rm -f /etc/redis/restaurant-os.acl
fi
systemctl restart redis-native
EOF
}

rotate_redis() {
  local secret_id="restaurant-os/staging/redis/acl"
  local param="/restaurant-os/staging/redis/credentials"
  local old_json old_pw new_pw new_json new_hash backup

  old_json="$(get_secret_json "$secret_id")" || die "no se pudo leer $secret_id"
  old_pw="$(printf '%s' "$old_json" | json_field password)"
  new_pw="$(random_password)"
  new_json="$(json_redis "$new_pw")"
  new_hash="$(printf '%s' "$new_pw" | sha256sum | awk '{print $1}')"
  backup="/etc/redis/users.acl.pre-rotation-$(date -u +%Y%m%dT%H%M%SZ)"

  if (( DRY_RUN )); then
    log "DRY: rotaría $secret_id y $param (backup $backup)"
    return 0
  fi

  redis_acl_update "$backup" "$new_hash"
  if ! put_secret "$secret_id" "$new_json"; then
    redis_acl_restore "$backup" || true
    die "falló put-secret-value en $secret_id; se restauró la ACL de Redis"
  fi
  if ! put_secure_parameter "$param" "$new_json"; then
    put_secret "$secret_id" "$old_json" || true
    redis_acl_restore "$backup" || true
    die "falló put-parameter en $param; se restauraron secreto y ACL de Redis"
  fi
  log "Rotado $secret_id"
}

verify() {
  local key secret_id param secret_json param_json secret_pw param_pw
  for key in migrator admin_platform admin_bff public_backend public_bff; do
    secret_id="restaurant-os/staging/postgres/$key"
    param="/restaurant-os/staging/postgres/credentials/$key"
    secret_json="$(get_secret_json "$secret_id")" || die "verificación: falta $secret_id"
    param_json="$(aws_cli ssm get-parameter --name "$param" --with-decryption --query Parameter.Value --output text)"
    secret_pw="$(printf '%s' "$secret_json" | json_field password)"
    param_pw="$(printf '%s' "$param_json" | json_field password)"
    [[ "$secret_pw" == "$param_pw" ]] || die "verificación: $secret_id y $param no coinciden"
  done
  secret_json="$(get_secret_json "restaurant-os/staging/redis/acl")"
  param_json="$(aws_cli ssm get-parameter --name /restaurant-os/staging/redis/credentials --with-decryption --query Parameter.Value --output text)"
  secret_pw="$(printf '%s' "$secret_json" | json_field password)"
  param_pw="$(printf '%s' "$param_json" | json_field password)"
  [[ "$secret_pw" == "$param_pw" ]] || die "verificación: secreto Redis y parámetro SSM no coinciden"
  log "Verificación OK: Secrets Manager y SSM coinciden para PostgreSQL y Redis"
}

preflight
if [[ -z "$ONLY" || "$ONLY" == "pg" ]]; then
  rotate_pg
fi
if [[ -z "$ONLY" || "$ONLY" == "redis" ]]; then
  rotate_redis
fi
if (( ! DRY_RUN )); then
  verify
fi
log "Rotación completada."
