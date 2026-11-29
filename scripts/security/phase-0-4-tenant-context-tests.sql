-- Exercise tenant-context helper functions under the same restricted runtime
-- role used by the RLS negative tests. Procurement is shared by its two
-- historical SQL files; Organization uses the equivalent inline expression.
--
-- This validates fail-closed context resolution, not row-level CRUD behavior
-- for every business table. Those table-level tests require module fixtures.

GRANT USAGE ON SCHEMA
    identity, catalog, sales, kitchen, inventory, procurement, production,
    payments, cash, customers, workforce, finance, billing, automation,
    integrations, analytics, audit, reporting
TO identity_runtime_test;

DO $$
DECLARE
    schema_name text;
    schemas constant text[] := ARRAY[
        'identity', 'catalog', 'sales', 'kitchen', 'inventory', 'procurement',
        'production', 'payments', 'cash', 'customers', 'workforce', 'finance',
        'billing', 'automation', 'integrations', 'analytics', 'audit', 'reporting'
    ];
BEGIN
    FOREACH schema_name IN ARRAY schemas LOOP
        EXECUTE format(
            'GRANT EXECUTE ON FUNCTION %I.current_tenant_id() TO identity_runtime_test',
            schema_name
        );
    END LOOP;
END;
$$;

DO $$
DECLARE
    runtime_role record;
BEGIN
    SELECT rolsuper, rolbypassrls
      INTO runtime_role
      FROM pg_roles
     WHERE rolname = 'identity_runtime_test';

    IF runtime_role.rolsuper IS DISTINCT FROM false
       OR runtime_role.rolbypassrls IS DISTINCT FROM false THEN
        RAISE EXCEPTION 'Runtime test role must be NOSUPERUSER and NOBYPASSRLS';
    END IF;
END;
$$;

BEGIN;
SET LOCAL ROLE identity_runtime_test;
SET LOCAL app.tenant_id = '';

DO $$
DECLARE
    schema_name text;
    resolved_tenant uuid;
    expected_tenant constant uuid := '00000000-0000-7000-8000-000000000001';
    schemas constant text[] := ARRAY[
        'identity', 'catalog', 'sales', 'kitchen', 'inventory', 'procurement',
        'production', 'payments', 'cash', 'customers', 'workforce', 'finance',
        'billing', 'automation', 'integrations', 'analytics', 'audit', 'reporting'
    ];
BEGIN
    -- Missing context must resolve to NULL in every module helper.
    FOREACH schema_name IN ARRAY schemas LOOP
        EXECUTE format('SELECT %I.current_tenant_id()', schema_name)
           INTO resolved_tenant;

        IF resolved_tenant IS NOT NULL THEN
            RAISE EXCEPTION '% returned tenant % with no tenant context',
                schema_name, resolved_tenant;
        END IF;
    END LOOP;

    -- A valid transaction-local context must resolve identically everywhere.
    PERFORM set_config('app.tenant_id', expected_tenant::text, true);

    FOREACH schema_name IN ARRAY schemas LOOP
        EXECUTE format('SELECT %I.current_tenant_id()', schema_name)
           INTO resolved_tenant;

        IF resolved_tenant IS DISTINCT FROM expected_tenant THEN
            RAISE EXCEPTION '% resolved tenant %, expected %',
                schema_name, resolved_tenant, expected_tenant;
        END IF;
    END LOOP;

    -- Malformed context must raise rather than silently selecting a tenant.
    PERFORM set_config('app.tenant_id', 'not-a-uuid', true);

    FOREACH schema_name IN ARRAY schemas LOOP
        BEGIN
            EXECUTE format('SELECT %I.current_tenant_id()', schema_name)
               INTO resolved_tenant;
            RAISE EXCEPTION '% accepted a malformed tenant context', schema_name;
        EXCEPTION
            WHEN invalid_text_representation THEN
                NULL;
        END;
    END LOOP;
END;
$$;
COMMIT;

-- Organization has no helper function; its RLS policy uses the same
-- NULLIF(current_setting(...), '')::uuid fail-closed expression. The catalog
-- audit verifies that the policy binds tenant_id to current_setting().
