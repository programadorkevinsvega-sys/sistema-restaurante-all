-- Real PostgreSQL RLS negative tests against identity.users.
-- Rows are seeded as the database administrator, then all assertions run as a
-- non-owner, non-superuser, NOBYPASSRLS runtime role.

CREATE ROLE identity_runtime_test
    NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;

GRANT USAGE ON SCHEMA identity TO identity_runtime_test;
GRANT SELECT, INSERT ON identity.users TO identity_runtime_test;

INSERT INTO platform.tenants (
    id, tenant_code, slug, display_name, primary_contact_email
) VALUES
    ('00000000-0000-7000-8000-000000000001', 'rls-test-tenant-a',
     'rls-test-tenant-a', 'RLS Test Tenant A', 'rls-a@example.invalid'),
    ('00000000-0000-7000-8000-000000000002', 'rls-test-tenant-b',
     'rls-test-tenant-b', 'RLS Test Tenant B', 'rls-b@example.invalid');

INSERT INTO identity.users (
    id, tenant_id, user_code, email, full_name
) VALUES
    ('00000000-0000-7000-8000-000000000011',
     '00000000-0000-7000-8000-000000000001',
     'rls-user-a', 'rls-a-user@example.invalid', 'RLS User A'),
    ('00000000-0000-7000-8000-000000000012',
     '00000000-0000-7000-8000-000000000002',
     'rls-user-b', 'rls-b-user@example.invalid', 'RLS User B');

DO $$
DECLARE
    role_bypass boolean;
BEGIN
    SELECT rolbypassrls
      INTO role_bypass
      FROM pg_roles
     WHERE rolname = 'identity_runtime_test';

    IF role_bypass IS DISTINCT FROM false THEN
        RAISE EXCEPTION 'Test runtime role unexpectedly has BYPASSRLS';
    END IF;
END;
$$;

-- Tenant A sees its own row and cannot see Tenant B's row.
BEGIN;
SET LOCAL ROLE identity_runtime_test;
SET LOCAL app.tenant_id = '00000000-0000-7000-8000-000000000001';

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM identity.users;

    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A expected exactly one visible user; found %', visible_rows;
    END IF;

    IF EXISTS (
        SELECT 1 FROM identity.users
         WHERE id = '00000000-0000-7000-8000-000000000012'
    ) THEN
        RAISE EXCEPTION 'Tenant A can read Tenant B user';
    END IF;
END;
$$;

-- A tenant-A transaction cannot insert a row carrying Tenant B's tenant_id.
DO $$
BEGIN
    BEGIN
        INSERT INTO identity.users (
            tenant_id, user_code, email, full_name
        ) VALUES (
            '00000000-0000-7000-8000-000000000002',
            'rls-cross-tenant-insert',
            'rls-cross-tenant-insert@example.invalid',
            'Forbidden Cross Tenant User'
        );

        RAISE EXCEPTION 'RLS allowed a cross-tenant INSERT';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;
END;
$$;
COMMIT;

-- SET LOCAL must not leak the tenant context into the next pooled transaction.
BEGIN;
SET LOCAL ROLE identity_runtime_test;

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM identity.users;

    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant context leaked after transaction end; visible rows: %',
            visible_rows;
    END IF;
END;
$$;
COMMIT;
