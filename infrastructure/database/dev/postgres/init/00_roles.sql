-- Roles de desarrollo para Restaurant OS
-- Se ejecuta automáticamente al crear el contenedor por primera vez.
-- Solo para RESTAURANT_OS_ENV=development.
-- En staging y producción los roles se crean con provision-restaurant-os-postgres.sql.
--
-- En desarrollo un único password 'restaurant_dev' para todos los roles.
-- 20 módulos × 2 roles (migrator + runtime) = 40 roles de módulo
-- + 3 roles de sistema (backup_reader, monitoring_reader, replication_user)

-- ---------------------------------------------------------------------------
-- Extensiones
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Roles de módulo
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  roles text[] := ARRAY[
    -- PLATFORM (Admin Platform Backend)
    'platform_migrator',   'platform_runtime',
    -- IDENTITY
    'identity_migrator',   'identity_runtime',
    -- ORGANIZATION
    'organization_migrator', 'organization_runtime',
    -- CATALOG
    'catalog_migrator',    'catalog_runtime',
    -- SALES
    'sales_migrator',      'sales_runtime',
    -- PAYMENTS
    'payments_migrator',   'payments_runtime',
    -- CASH
    'cash_migrator',       'cash_runtime',
    -- KITCHEN
    'kitchen_migrator',    'kitchen_runtime',
    -- INVENTORY
    'inventory_migrator',  'inventory_runtime',
    -- PROCUREMENT
    'procurement_migrator','procurement_runtime',
    -- PRODUCTION
    'production_migrator', 'production_runtime',
    -- BILLING
    'billing_migrator',    'billing_runtime',
    -- FINANCE
    'finance_migrator',    'finance_runtime',
    -- WORKFORCE
    'workforce_migrator',  'workforce_runtime',
    -- CUSTOMERS
    'customers_migrator',  'customers_runtime',
    -- INTEGRATIONS
    'integrations_migrator','integrations_runtime',
    -- AUTOMATION
    'automation_migrator', 'automation_runtime',
    -- ANALYTICS
    'analytics_migrator',  'analytics_runtime',
    -- AUDIT
    'audit_migrator',      'audit_runtime',
    -- REPORTING
    'reporting_migrator',  'reporting_runtime'
  ];
  r text;
BEGIN
  FOREACH r IN ARRAY roles LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format(
        'CREATE ROLE %I LOGIN PASSWORD ''restaurant_dev''', r
      );
    END IF;
  END LOOP;
END;
$$;

-- ---------------------------------------------------------------------------
-- Roles de sistema
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'backup_reader') THEN
    CREATE ROLE backup_reader LOGIN PASSWORD 'restaurant_dev';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'monitoring_reader') THEN
    CREATE ROLE monitoring_reader LOGIN PASSWORD 'restaurant_dev';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'replication_user') THEN
    CREATE ROLE replication_user REPLICATION LOGIN PASSWORD 'restaurant_dev';
  END IF;
END;
$$;

-- ---------------------------------------------------------------------------
-- Privilegios sobre la base restaurant_os
-- En desarrollo todos los roles tienen acceso completo para facilitar
-- las migraciones y pruebas. En staging/producción los privilegios son
-- mínimos por módulo.
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  roles text[] := ARRAY[
    'platform_migrator',    'platform_runtime',
    'identity_migrator',    'identity_runtime',
    'organization_migrator','organization_runtime',
    'catalog_migrator',     'catalog_runtime',
    'sales_migrator',       'sales_runtime',
    'payments_migrator',    'payments_runtime',
    'cash_migrator',        'cash_runtime',
    'kitchen_migrator',     'kitchen_runtime',
    'inventory_migrator',   'inventory_runtime',
    'procurement_migrator', 'procurement_runtime',
    'production_migrator',  'production_runtime',
    'billing_migrator',     'billing_runtime',
    'finance_migrator',     'finance_runtime',
    'workforce_migrator',   'workforce_runtime',
    'customers_migrator',   'customers_runtime',
    'integrations_migrator','integrations_runtime',
    'automation_migrator',  'automation_runtime',
    'analytics_migrator',   'analytics_runtime',
    'audit_migrator',       'audit_runtime',
    'reporting_migrator',   'reporting_runtime',
    'backup_reader',
    'monitoring_reader'
  ];
  r text;
BEGIN
  FOREACH r IN ARRAY roles LOOP
    EXECUTE format(
      'GRANT ALL PRIVILEGES ON DATABASE restaurant_os TO %I', r
    );
    EXECUTE format(
      'GRANT ALL ON SCHEMA public TO %I', r
    );
  END LOOP;
END;
$$;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON TABLES TO PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON SEQUENCES TO PUBLIC;
