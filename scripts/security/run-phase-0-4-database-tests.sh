#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:?PGHOST is required}"
: "${PGPORT:?PGPORT is required}"
: "${PGUSER:?PGUSER is required}"
: "${PGDATABASE:?PGDATABASE is required}"

mapfile -d '' migration_files < <(
  find migrations -maxdepth 1 -type f -name 'modulo_*_postgresql.sql' -print0 |
    sort -zV
)

if [[ ${#migration_files[@]} -ne 21 ]]; then
  printf 'Expected 21 historical module SQL files; found %s.\n' "${#migration_files[@]}" >&2
  exit 1
fi

for migration in "${migration_files[@]}"; do
  printf '\n==> Applying %s\n' "$migration"
  psql --no-psqlrc --set ON_ERROR_STOP=1 --file "$migration"
done

printf '\n==> Checking tenant-scoped table RLS coverage\n'
psql --no-psqlrc --set ON_ERROR_STOP=1 --file scripts/security/phase-0-4-rls-catalog-check.sql

printf '\n==> Running cross-tenant IDENTITY RLS negative tests\n'
psql --no-psqlrc --set ON_ERROR_STOP=1 --file scripts/security/phase-0-4-rls-negative-tests.sql

printf '\n==> Running ORGANIZATION RLS CRUD and negative tests\n'
psql --no-psqlrc --set ON_ERROR_STOP=1 --file scripts/security/phase-0-4-organization-rls-tests.sql

printf '\n==> Running CATALOG RLS CRUD and negative tests\n'
psql --no-psqlrc --set ON_ERROR_STOP=1 --file scripts/security/phase-0-4-catalog-rls-tests.sql

printf '\n==> Verifying tenant context helpers across business modules\n'
psql --no-psqlrc --set ON_ERROR_STOP=1 --file scripts/security/phase-0-4-tenant-context-tests.sql

printf '\nAll Phase 0.4 PostgreSQL migration and RLS checks passed.\n'
