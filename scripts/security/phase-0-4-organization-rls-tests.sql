-- Real row-level CRUD enforcement tests for the ORGANIZATION module.
-- Fixtures are created by the database owner; assertions run as a restricted,
-- non-owner, non-superuser, NOBYPASSRLS runtime role.

CREATE ROLE organization_runtime_test
    NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;

GRANT USAGE ON SCHEMA organization TO organization_runtime_test;
GRANT SELECT, INSERT, UPDATE, DELETE
    ON organization.locations, organization.companies
    TO organization_runtime_test;

-- Tenant fixtures are seeded by the migration test suite in the preceding
-- identity RLS test. Keep organization-owned fixtures local to this module.
INSERT INTO organization.locations (
    id, tenant_id, address_line_1, city
) VALUES
    ('00000000-0000-7000-8000-000000000101',
     '00000000-0000-7000-8000-000000000001',
     'Tenant A Test Street', 'Medellin'),
    ('00000000-0000-7000-8000-000000000102',
     '00000000-0000-7000-8000-000000000002',
     'Tenant B Test Street', 'Bogota');

INSERT INTO organization.companies (
    id, tenant_id, company_code, legal_name, entity_type
) VALUES
    ('00000000-0000-7000-8000-000000000111',
     '00000000-0000-7000-8000-000000000001',
     'rls-org-a', 'RLS Organization A', 'legal_entity'),
    ('00000000-0000-7000-8000-000000000112',
     '00000000-0000-7000-8000-000000000002',
     'rls-org-b', 'RLS Organization B', 'legal_entity');

DO $$
DECLARE
    role_flags record;
BEGIN
    SELECT rolsuper, rolbypassrls
      INTO role_flags
      FROM pg_roles
     WHERE rolname = 'organization_runtime_test';

    IF role_flags.rolsuper IS DISTINCT FROM false
       OR role_flags.rolbypassrls IS DISTINCT FROM false THEN
        RAISE EXCEPTION 'Organization runtime role must be NOSUPERUSER and NOBYPASSRLS';
    END IF;

    IF EXISTS (
        SELECT 1
          FROM pg_class c
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE n.nspname = 'organization'
           AND c.relname IN ('locations', 'companies')
           AND c.relowner = (
               SELECT oid FROM pg_roles WHERE rolname = 'organization_runtime_test'
           )
    ) THEN
        RAISE EXCEPTION 'Organization runtime role must not own tested tables';
    END IF;
END;
$$;

-- Tenant A can read/update/delete only its own rows and can insert only rows
-- carrying its authenticated transaction tenant context.
BEGIN;
SET LOCAL ROLE organization_runtime_test;
SET LOCAL app.tenant_id = '00000000-0000-7000-8000-000000000001';

DO $$
DECLARE
    visible_rows integer;
    affected_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM organization.locations;
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Organization locations: Tenant A expected 1 row, found %', visible_rows;
    END IF;

    SELECT count(*) INTO visible_rows FROM organization.companies;
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Organization companies: Tenant A expected 1 row, found %', visible_rows;
    END IF;

    -- Cross-tenant INSERT must be rejected by WITH CHECK.
    BEGIN
        INSERT INTO organization.locations (tenant_id, address_line_1, city)
        VALUES (
            '00000000-0000-7000-8000-000000000002',
            'Forbidden Cross Tenant Street', 'Cali'
        );
        RAISE EXCEPTION 'RLS allowed a cross-tenant organization.locations INSERT';
    EXCEPTION
        WHEN insufficient_privilege THEN NULL;
    END;

    BEGIN
        INSERT INTO organization.companies (
            tenant_id, company_code, legal_name, entity_type
        ) VALUES (
            '00000000-0000-7000-8000-000000000002',
            'rls-cross-tenant-company', 'Forbidden Cross Tenant Company', 'legal_entity'
        );
        RAISE EXCEPTION 'RLS allowed a cross-tenant organization.companies INSERT';
    EXCEPTION
        WHEN insufficient_privilege THEN NULL;
    END;

    -- UPDATE and DELETE targeting another tenant must affect zero rows.
    UPDATE organization.locations
       SET city = 'Compromised'
     WHERE id = '00000000-0000-7000-8000-000000000102';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A updated Tenant B organization.locations row';
    END IF;

    DELETE FROM organization.companies
     WHERE id = '00000000-0000-7000-8000-000000000112';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A deleted Tenant B organization.companies row';
    END IF;

    -- Positive CRUD proves the role has the intended table privileges.
    UPDATE organization.locations
       SET city = 'Medellin Updated'
     WHERE id = '00000000-0000-7000-8000-000000000101';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its own organization.locations row';
    END IF;

    INSERT INTO organization.locations (tenant_id, address_line_1, city)
    VALUES (
        '00000000-0000-7000-8000-000000000001',
        'Tenant A Inserted Street', 'Envigado'
    );

    DELETE FROM organization.locations
     WHERE id = '00000000-0000-7000-8000-000000000101';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not delete its own organization.locations row';
    END IF;
END;
$$;
COMMIT;

-- No tenant context must fail closed for reads and writes.
BEGIN;
SET LOCAL ROLE organization_runtime_test;
SET LOCAL app.tenant_id = '';

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM organization.locations;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Organization RLS exposed rows without tenant context';
    END IF;

    BEGIN
        INSERT INTO organization.locations (tenant_id, address_line_1, city)
        VALUES (
            '00000000-0000-7000-8000-000000000001',
            'No Context Street', 'Itagui'
        );
        RAISE EXCEPTION 'Organization RLS allowed INSERT without tenant context';
    EXCEPTION
        WHEN insufficient_privilege THEN NULL;
    END;
END;
$$;
COMMIT;

-- The role must not inherit a tenant context from a previous pooled transaction.
BEGIN;
SET LOCAL ROLE organization_runtime_test;

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM organization.locations;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Organization tenant context leaked across transactions';
    END IF;
END;
$$;
COMMIT;

