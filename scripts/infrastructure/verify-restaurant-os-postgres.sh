#!/usr/bin/env bash
set -euo pipefail

POSTGRES_SSH="${POSTGRES_SSH:-ubuntu@postgres}"

database_exists="$(
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
    "sudo -A -u postgres psql -X -tAc \"SELECT 1 FROM pg_database WHERE datname='restaurant_os'\""
)"

test "$database_exists" = "1"

ensambria_exists="$(
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
    "sudo -A -u postgres psql -X -tAc \"SELECT 1 FROM pg_database WHERE datname='ensambria'\""
)"

test "$ensambria_exists" = "1"

for role in \
  restaurant_migrator \
  restaurant_admin_platform \
  restaurant_admin_bff \
  restaurant_public_backend \
  restaurant_public_bff
do
  role_exists="$(
    ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
      "sudo -A -u postgres psql -X -tAc \"SELECT 1 FROM pg_roles WHERE rolname='$role'\""
  )"
  test "$role_exists" = "1"
done

ensambria_access="$(
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$POSTGRES_SSH" \
    "sudo -A -u postgres psql -d restaurant_os -X -tAc \"SELECT 1 FROM pg_tables WHERE schemaname='ensambria' LIMIT 1\""
)"

test -z "$ensambria_access"

printf 'Restaurant OS PostgreSQL isolation: OK\n'
