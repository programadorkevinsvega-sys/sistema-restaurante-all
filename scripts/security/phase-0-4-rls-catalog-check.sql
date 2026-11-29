-- Static catalog verification of the tenant RLS DDL after applying all
-- historical module SQL to a clean PostgreSQL instance.
--
-- PLATFORM is intentionally excluded: it is the SaaS control plane and does
-- not use tenant-scoped runtime RLS. Its operator authorization is a separate
-- control and must not be replaced with a tenant_id policy.

DO $$
DECLARE
    item record;
    checked_tables integer := 0;
    policy_expression text;
BEGIN
    FOR item IN
        SELECT
            n.nspname AS schema_name,
            c.relname AS table_name,
            c.relrowsecurity AS rls_enabled,
            c.relforcerowsecurity AS rls_forced
        FROM information_schema.columns AS col
        JOIN pg_namespace AS n
          ON n.nspname = col.table_schema
        JOIN pg_class AS c
          ON c.relnamespace = n.oid
         AND c.relname = col.table_name
         AND c.relkind IN ('r', 'p')
        WHERE col.column_name = 'tenant_id'
          AND col.table_schema = ANY (ARRAY[
              'organization', 'identity', 'catalog', 'sales', 'kitchen',
              'inventory', 'procurement', 'production', 'payments', 'cash',
              'customers', 'workforce', 'finance', 'billing', 'automation',
              'integrations', 'analytics', 'audit', 'reporting'
          ])
        GROUP BY n.nspname, c.relname, c.relrowsecurity, c.relforcerowsecurity
        ORDER BY n.nspname, c.relname
    LOOP
        checked_tables := checked_tables + 1;

        IF NOT item.rls_enabled THEN
            RAISE EXCEPTION 'RLS is not enabled on %.%',
                item.schema_name, item.table_name;
        END IF;

        IF NOT item.rls_forced THEN
            RAISE EXCEPTION 'FORCE ROW LEVEL SECURITY is missing on %.%',
                item.schema_name, item.table_name;
        END IF;

        SELECT concat_ws(' ', p.qual, p.with_check)
          INTO policy_expression
          FROM pg_policies AS p
         WHERE p.schemaname = item.schema_name
           AND p.tablename = item.table_name
           AND p.policyname = 'tenant_isolation'
           AND p.qual IS NOT NULL
           AND p.with_check IS NOT NULL;

        IF policy_expression IS NULL THEN
            RAISE EXCEPTION 'Complete tenant_isolation USING/WITH CHECK policy is missing on %.%',
                item.schema_name, item.table_name;
        END IF;

        IF position('tenant_id' IN lower(policy_expression)) = 0
           OR (
               position('current_tenant_id' IN lower(policy_expression)) = 0
               AND position('current_setting' IN lower(policy_expression)) = 0
           ) THEN
            RAISE EXCEPTION 'Tenant policy does not bind tenant_id to trusted transaction context on %.%',
                item.schema_name, item.table_name;
        END IF;
    END LOOP;

    IF checked_tables = 0 THEN
        RAISE EXCEPTION 'No tenant-scoped tables were discovered; migration application or audit query is invalid';
    END IF;

    RAISE NOTICE 'Verified RLS enabled, forced, and tenant policy present on % tenant-scoped tables across 19 business schemas.',
        checked_tables;
END;
$$;
