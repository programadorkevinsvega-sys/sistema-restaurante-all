-- Real row-level CRUD enforcement tests for core CATALOG reference tables.
-- Fixtures are created by the migration test owner; assertions run as a
-- restricted, non-owner, non-superuser, NOBYPASSRLS runtime role.
--
-- This is representative behavioral coverage, not a claim that all 26
-- catalog tables have independently exercised CRUD paths.

CREATE ROLE catalog_runtime_test
    NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;

GRANT USAGE ON SCHEMA catalog TO catalog_runtime_test;
GRANT SELECT, INSERT, UPDATE, DELETE ON
    catalog.units_of_measure,
    catalog.unit_conversions,
    catalog.categories,
    catalog.tags,
    catalog.tax_categories,
    catalog.allergens
TO catalog_runtime_test;

-- Seed one row per tenant in each independently tenant-scoped table.
INSERT INTO catalog.units_of_measure (
    id, tenant_id, unit_code, name, symbol, dimension_code
) VALUES
    ('00000000-0000-7000-8000-000000000201',
     '00000000-0000-7000-8000-000000000001',
     'rls-unit-a', 'RLS Unit A', 'ua', 'count'),
    ('00000000-0000-7000-8000-000000000202',
     '00000000-0000-7000-8000-000000000002',
     'rls-unit-b', 'RLS Unit B', 'ub', 'count');

INSERT INTO catalog.units_of_measure (
    id, tenant_id, unit_code, name, symbol, dimension_code
) VALUES
    ('00000000-0000-7000-8000-000000000203',
     '00000000-0000-7000-8000-000000000001',
     'rls-unit-a2', 'RLS Unit A2', 'ua2', 'count'),
    ('00000000-0000-7000-8000-000000000204',
     '00000000-0000-7000-8000-000000000002',
     'rls-unit-b2', 'RLS Unit B2', 'ub2', 'count');

INSERT INTO catalog.units_of_measure (
    id, tenant_id, unit_code, name, symbol, dimension_code
) VALUES
    ('00000000-0000-7000-8000-000000000205',
     '00000000-0000-7000-8000-000000000001',
     'rls-unit-a3', 'RLS Unit A3', 'ua3', 'count');

INSERT INTO catalog.unit_conversions (
    id, tenant_id, from_unit_id, to_unit_id, conversion_factor
) VALUES
    ('00000000-0000-7000-8000-000000000251',
     '00000000-0000-7000-8000-000000000001',
     '00000000-0000-7000-8000-000000000201',
     '00000000-0000-7000-8000-000000000203', 2),
    ('00000000-0000-7000-8000-000000000252',
     '00000000-0000-7000-8000-000000000002',
     '00000000-0000-7000-8000-000000000202',
     '00000000-0000-7000-8000-000000000204', 2);

INSERT INTO catalog.categories (id, tenant_id, category_code, name) VALUES
    ('00000000-0000-7000-8000-000000000241',
     '00000000-0000-7000-8000-000000000001',
     'rls-category-a', 'RLS Category A'),
    ('00000000-0000-7000-8000-000000000242',
     '00000000-0000-7000-8000-000000000002',
     'rls-category-b', 'RLS Category B');

INSERT INTO catalog.tags (id, tenant_id, tag_code, name) VALUES
    ('00000000-0000-7000-8000-000000000211',
     '00000000-0000-7000-8000-000000000001',
     'rls-tag-a', 'RLS Tag A'),
    ('00000000-0000-7000-8000-000000000212',
     '00000000-0000-7000-8000-000000000002',
     'rls-tag-b', 'RLS Tag B');

INSERT INTO catalog.tax_categories (
    id, tenant_id, tax_category_code, name, treatment
) VALUES
    ('00000000-0000-7000-8000-000000000221',
     '00000000-0000-7000-8000-000000000001',
     'RLS_TAX_A', 'RLS Tax A', 'taxable'),
    ('00000000-0000-7000-8000-000000000222',
     '00000000-0000-7000-8000-000000000002',
     'RLS_TAX_B', 'RLS Tax B', 'exempt');

INSERT INTO catalog.allergens (id, tenant_id, allergen_code, name) VALUES
    ('00000000-0000-7000-8000-000000000231',
     '00000000-0000-7000-8000-000000000001',
     'rls-allergen-a', 'RLS Allergen A'),
    ('00000000-0000-7000-8000-000000000232',
     '00000000-0000-7000-8000-000000000002',
     'rls-allergen-b', 'RLS Allergen B');

DO $$
DECLARE
    role_flags record;
BEGIN
    SELECT rolsuper, rolbypassrls
      INTO role_flags
      FROM pg_roles
     WHERE rolname = 'catalog_runtime_test';

    IF role_flags.rolsuper IS DISTINCT FROM false
       OR role_flags.rolbypassrls IS DISTINCT FROM false THEN
        RAISE EXCEPTION 'Catalog runtime role must be NOSUPERUSER and NOBYPASSRLS';
    END IF;

    IF EXISTS (
        SELECT 1
          FROM pg_class c
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE n.nspname = 'catalog'
           AND c.relname = ANY (ARRAY[
               'units_of_measure', 'tags', 'tax_categories', 'allergens'
           ])
           AND c.relowner = (
               SELECT oid FROM pg_roles WHERE rolname = 'catalog_runtime_test'
           )
    ) THEN
        RAISE EXCEPTION 'Catalog runtime role must not own tested tables';
    END IF;
END;
$$;

-- Tenant A sees only its own row in every tested table.
BEGIN;
SET LOCAL ROLE catalog_runtime_test;
SET LOCAL app.tenant_id = '00000000-0000-7000-8000-000000000001';

DO $$
DECLARE
    visible_rows integer;
    affected_rows integer;
    tenant_change_rejected boolean;
BEGIN
    SELECT count(*) INTO visible_rows FROM catalog.units_of_measure
     WHERE id = '00000000-0000-7000-8000-000000000201';
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog units: Tenant A fixture expected 1 row, found %', visible_rows;
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.categories
     WHERE id = '00000000-0000-7000-8000-000000000241';
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog categories: Tenant A fixture expected 1 row, found %', visible_rows;
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.unit_conversions
     WHERE id = '00000000-0000-7000-8000-000000000251';
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog conversions: Tenant A fixture expected 1 row, found %', visible_rows;
    END IF;

    BEGIN
        INSERT INTO catalog.categories (tenant_id, category_code, name)
        VALUES ('00000000-0000-7000-8000-000000000002',
                'rls-category-cross', 'Forbidden Category');
        RAISE EXCEPTION 'RLS allowed cross-tenant category INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    BEGIN
        INSERT INTO catalog.unit_conversions (
            tenant_id, from_unit_id, to_unit_id, conversion_factor
        ) VALUES (
            '00000000-0000-7000-8000-000000000002',
            '00000000-0000-7000-8000-000000000202',
            '00000000-0000-7000-8000-000000000204', 3
        );
        RAISE EXCEPTION 'RLS allowed cross-tenant conversion INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    UPDATE catalog.categories SET name = 'Compromised'
     WHERE id = '00000000-0000-7000-8000-000000000242';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A updated Tenant B category';
    END IF;

    DELETE FROM catalog.unit_conversions
     WHERE id = '00000000-0000-7000-8000-000000000252';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A deleted Tenant B conversion';
    END IF;

    UPDATE catalog.categories SET name = 'RLS Category A Updated'
     WHERE id = '00000000-0000-7000-8000-000000000241';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its category';
    END IF;

    UPDATE catalog.unit_conversions SET conversion_factor = 4
     WHERE id = '00000000-0000-7000-8000-000000000251';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its conversion';
    END IF;

    INSERT INTO catalog.categories (tenant_id, category_code, name)
    VALUES ('00000000-0000-7000-8000-000000000001',
            'rls-category-extra', 'RLS Category Extra');
    DELETE FROM catalog.categories WHERE category_code = 'rls-category-extra';

    INSERT INTO catalog.unit_conversions (
        tenant_id, from_unit_id, to_unit_id, conversion_factor
    ) VALUES (
        '00000000-0000-7000-8000-000000000001',
        '00000000-0000-7000-8000-000000000201',
        '00000000-0000-7000-8000-000000000205', 5
    );
    DELETE FROM catalog.unit_conversions
     WHERE tenant_id = '00000000-0000-7000-8000-000000000001'
       AND from_unit_id = '00000000-0000-7000-8000-000000000201'
       AND to_unit_id = '00000000-0000-7000-8000-000000000205';

    SELECT count(*) INTO visible_rows FROM catalog.tags;
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog tags: Tenant A expected 1 row, found %', visible_rows;
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.tax_categories;
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog tax categories: Tenant A expected 1 row, found %', visible_rows;
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.allergens;
    IF visible_rows <> 1 THEN
        RAISE EXCEPTION 'Catalog allergens: Tenant A expected 1 row, found %', visible_rows;
    END IF;

    -- WITH CHECK must reject cross-tenant INSERTs on every tested table.
    BEGIN
        INSERT INTO catalog.units_of_measure (
            tenant_id, unit_code, name, symbol, dimension_code
        ) VALUES (
            '00000000-0000-7000-8000-000000000002',
            'rls-unit-cross', 'Forbidden Unit', 'x', 'count'
        );
        RAISE EXCEPTION 'RLS allowed cross-tenant units_of_measure INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    BEGIN
        INSERT INTO catalog.tags (tenant_id, tag_code, name)
        VALUES (
            '00000000-0000-7000-8000-000000000002',
            'rls-tag-cross', 'Forbidden Tag'
        );
        RAISE EXCEPTION 'RLS allowed cross-tenant tags INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    BEGIN
        INSERT INTO catalog.tax_categories (
            tenant_id, tax_category_code, name, treatment
        ) VALUES (
            '00000000-0000-7000-8000-000000000002',
            'RLS_TAX_CROSS', 'Forbidden Tax', 'exempt'
        );
        RAISE EXCEPTION 'RLS allowed cross-tenant tax_categories INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    BEGIN
        INSERT INTO catalog.allergens (tenant_id, allergen_code, name)
        VALUES (
            '00000000-0000-7000-8000-000000000002',
            'rls-allergen-cross', 'Forbidden Allergen'
        );
        RAISE EXCEPTION 'RLS allowed cross-tenant allergens INSERT';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    -- UPDATE/DELETE against Tenant B rows must affect zero rows.
    UPDATE catalog.units_of_measure SET name = 'Compromised'
     WHERE id = '00000000-0000-7000-8000-000000000202';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A updated Tenant B catalog.units_of_measure';
    END IF;

    UPDATE catalog.tags SET name = 'Compromised'
     WHERE id = '00000000-0000-7000-8000-000000000212';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A updated Tenant B catalog.tags';
    END IF;

    DELETE FROM catalog.tax_categories
     WHERE id = '00000000-0000-7000-8000-000000000222';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A deleted Tenant B catalog.tax_categories';
    END IF;

    DELETE FROM catalog.allergens
     WHERE id = '00000000-0000-7000-8000-000000000232';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 0 THEN
        RAISE EXCEPTION 'Tenant A deleted Tenant B catalog.allergens';
    END IF;

    -- Positive CRUD verifies that Tenant A can manage its own rows.
    UPDATE catalog.units_of_measure SET name = 'RLS Unit A Updated'
     WHERE id = '00000000-0000-7000-8000-000000000201';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its own catalog unit';
    END IF;

    UPDATE catalog.tags SET name = 'RLS Tag A Updated'
     WHERE id = '00000000-0000-7000-8000-000000000211';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its own catalog tag';
    END IF;

    UPDATE catalog.tax_categories SET name = 'RLS Tax A Updated'
     WHERE id = '00000000-0000-7000-8000-000000000221';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its own catalog tax category';
    END IF;

    UPDATE catalog.allergens SET name = 'RLS Allergen A Updated'
     WHERE id = '00000000-0000-7000-8000-000000000231';
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Tenant A could not update its own catalog allergen';
    END IF;

    INSERT INTO catalog.units_of_measure (
        tenant_id, unit_code, name, symbol, dimension_code
    ) VALUES (
        '00000000-0000-7000-8000-000000000001',
        'rls-unit-a-extra', 'RLS Unit A Extra', 'ux', 'count'
    );
    DELETE FROM catalog.units_of_measure WHERE unit_code = 'rls-unit-a-extra';

    INSERT INTO catalog.tags (tenant_id, tag_code, name)
    VALUES ('00000000-0000-7000-8000-000000000001',
            'rls-tag-a-extra', 'RLS Tag A Extra');
    DELETE FROM catalog.tags WHERE tag_code = 'rls-tag-a-extra';

    INSERT INTO catalog.tax_categories (
        tenant_id, tax_category_code, name, treatment
    ) VALUES (
        '00000000-0000-7000-8000-000000000001',
        'RLS_TAX_A_EXTRA', 'RLS Tax A Extra', 'zero_rated'
    );
    DELETE FROM catalog.tax_categories WHERE tax_category_code = 'RLS_TAX_A_EXTRA';

    INSERT INTO catalog.allergens (tenant_id, allergen_code, name)
    VALUES ('00000000-0000-7000-8000-000000000001',
            'rls-allergen-a-extra', 'RLS Allergen A Extra');
    DELETE FROM catalog.allergens WHERE allergen_code = 'rls-allergen-a-extra';

    -- The immutable-tenant trigger must reject changing ownership in-place.
    tenant_change_rejected := false;
    BEGIN
        UPDATE catalog.tags
           SET tenant_id = '00000000-0000-7000-8000-000000000002'
         WHERE id = '00000000-0000-7000-8000-000000000211';
    EXCEPTION WHEN raise_exception THEN
        tenant_change_rejected := true;
    END;

    IF NOT tenant_change_rejected THEN
        RAISE EXCEPTION 'Catalog allowed changing a row tenant_id';
    END IF;
END;
$$;
COMMIT;

-- Missing context must fail closed for reads and writes.
BEGIN;
SET LOCAL ROLE catalog_runtime_test;
SET LOCAL app.tenant_id = '';

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM catalog.units_of_measure;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog units exposed rows without tenant context';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.categories;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog categories exposed rows without tenant context';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.unit_conversions;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog conversions exposed rows without tenant context';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.tags;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tags exposed rows without tenant context';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.tax_categories;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tax categories exposed rows without tenant context';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.allergens;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog allergens exposed rows without tenant context';
    END IF;

    BEGIN
        INSERT INTO catalog.tags (tenant_id, tag_code, name)
        VALUES (
            '00000000-0000-7000-8000-000000000001',
            'rls-tag-no-context', 'Forbidden No Context Tag'
        );
        RAISE EXCEPTION 'Catalog allowed INSERT without tenant context';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
END;
$$;
COMMIT;

-- SET LOCAL must not leak a previous tenant into a pooled connection.
BEGIN;
SET LOCAL ROLE catalog_runtime_test;

DO $$
DECLARE
    visible_rows integer;
BEGIN
    SELECT count(*) INTO visible_rows FROM catalog.units_of_measure;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tenant context leaked into units_of_measure';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.tags;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tenant context leaked into tags';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.tax_categories;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tenant context leaked into tax_categories';
    END IF;

    SELECT count(*) INTO visible_rows FROM catalog.allergens;
    IF visible_rows <> 0 THEN
        RAISE EXCEPTION 'Catalog tenant context leaked into allergens';
    END IF;
END;
$$;
COMMIT;
