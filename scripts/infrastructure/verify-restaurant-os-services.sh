#!/usr/bin/env bash
set -euo pipefail

REDIS_SSH="${REDIS_SSH:-ubuntu@redis}"
AWS_REGION="${AWS_REGION:-us-east-1}"

for secret in \
  restaurant-os/staging/postgres/migrator \
  restaurant-os/staging/postgres/admin_platform \
  restaurant-os/staging/postgres/admin_bff \
  restaurant-os/staging/postgres/public_backend \
  restaurant-os/staging/postgres/public_bff \
  restaurant-os/staging/redis/acl \
  restaurant-os/staging/nats/authorization
do
  aws secretsmanager describe-secret \
    --region "$AWS_REGION" \
    --secret-id "$secret" \
    --query 'Name' \
    --output text >/dev/null
done

for parameter in \
  /restaurant-os/staging/postgres/database \
  /restaurant-os/staging/postgres/host \
  /restaurant-os/staging/postgres/port \
  /restaurant-os/staging/redis/host \
  /restaurant-os/staging/redis/port \
  /restaurant-os/staging/nats/host \
  /restaurant-os/staging/nats/port
do
  aws ssm get-parameter \
    --region "$AWS_REGION" \
    --name "$parameter" \
    --query 'Parameter.Name' \
    --output text >/dev/null
done

redis_acl="$(
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
    "sudo -A grep -n '^user restaurant-os-cache ' /etc/redis/users.acl"
)"
test -n "$redis_acl"

nats_auth="$(
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
    "sudo -A grep -n 'CN=restaurant-os-nats' /etc/ensambria/nats/authorization.conf"
)"
test -n "$nats_auth"

ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
  'sudo -A test -s /etc/ensambria/credentials/restaurant-os/redis/client.crt &&
   sudo -A test -s /etc/ensambria/credentials/restaurant-os/redis/client.key &&
   sudo -A test -s /etc/ensambria/credentials/restaurant-os/nats/client.crt &&
   sudo -A test -s /etc/ensambria/credentials/restaurant-os/nats/client.key &&
   sudo -A test -s /etc/ensambria/credentials/restaurant-os/root.crt'

for role in \
  restaurant_migrator \
  restaurant_admin_platform \
  restaurant_admin_bff \
  restaurant_public_backend \
  restaurant_public_bff
do
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
    "sudo -A test -s /etc/ensambria/credentials/restaurant-os/postgresql/$role/client.crt &&
     sudo -A test -s /etc/ensambria/credentials/restaurant-os/postgresql/$role/client.key"
done

ssh -o BatchMode=yes -o ConnectTimeout=10 "$REDIS_SSH" \
  'systemctl is-active --quiet restaurant-os-cert-renew.timer'

printf 'Restaurant OS AWS, Redis, NATS and certificates: OK\n'
