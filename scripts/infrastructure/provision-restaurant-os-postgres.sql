\connect postgres

DO $$
DECLARE
  role_name text;
BEGIN
  FOREACH role_name IN ARRAY ARRAY[
    'restaurant_migrator',
    'restaurant_admin_platform',
    'restaurant_admin_bff',
    'restaurant_public_backend',
    'restaurant_public_bff'
  ]
  LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = role_name) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', role_name);
    END IF;
    EXECUTE format('ALTER ROLE %I LOGIN', role_name);
  END LOOP;
END;
$$;

SELECT 'CREATE DATABASE restaurant_os OWNER restaurant_migrator'
WHERE NOT EXISTS (
  SELECT FROM pg_database WHERE datname = 'restaurant_os'
)\gexec

\connect restaurant_os

ALTER DATABASE restaurant_os OWNER TO restaurant_migrator;
REVOKE ALL ON DATABASE restaurant_os FROM public;
GRANT CONNECT ON DATABASE restaurant_os TO
  restaurant_admin_platform,
  restaurant_admin_bff,
  restaurant_public_backend,
  restaurant_public_bff;

REVOKE ALL ON SCHEMA public FROM public;
GRANT USAGE ON SCHEMA public TO
  restaurant_admin_platform,
  restaurant_admin_bff,
  restaurant_public_backend,
  restaurant_public_bff;
GRANT ALL PRIVILEGES ON SCHEMA public TO restaurant_migrator;

ALTER ROLE restaurant_migrator SET search_path TO public;
ALTER ROLE restaurant_admin_platform SET search_path TO public;
ALTER ROLE restaurant_admin_bff SET search_path TO public;
ALTER ROLE restaurant_public_backend SET search_path TO public;
ALTER ROLE restaurant_public_bff SET search_path TO public;
