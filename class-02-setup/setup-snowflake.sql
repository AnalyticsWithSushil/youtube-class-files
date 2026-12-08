-- =====================================================================
-- Class 2 setup: Snowflake for dbt (QuickBite)
-- Run once in a Snowsight worksheet as an admin user.
-- Safe to re-run (IF NOT EXISTS everywhere).
-- Real-team pattern: SYSADMIN owns objects, USERADMIN owns users/roles,
-- SECURITYADMIN hands out grants. dbt never runs as ACCOUNTADMIN.
-- =====================================================================

-- 1. Compute and storage (SYSADMIN)
USE ROLE SYSADMIN;
CREATE WAREHOUSE IF NOT EXISTS DBT_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60              -- stop after 60 s idle, saves credits
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;
CREATE DATABASE IF NOT EXISTS RAW;        -- landing zone (EL tools write here)
CREATE DATABASE IF NOT EXISTS QUICKBITE;  -- dbt builds here

-- 2. Role and service user for dbt (USERADMIN)
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS QUICKBITE_DBT_ROLE;
CREATE USER IF NOT EXISTS DBT_USER
  TYPE = SERVICE                 -- machine user: no password, key pair only
  DEFAULT_ROLE = QUICKBITE_DBT_ROLE
  DEFAULT_WAREHOUSE = DBT_WH
  COMMENT = 'dbt platform connection for QuickBite';

-- 3. Grants (SECURITYADMIN)
USE ROLE SECURITYADMIN;
GRANT ROLE QUICKBITE_DBT_ROLE TO USER DBT_USER;
GRANT ROLE QUICKBITE_DBT_ROLE TO ROLE SYSADMIN;   -- admins can see what dbt builds
GRANT USAGE ON WAREHOUSE DBT_WH TO ROLE QUICKBITE_DBT_ROLE;

-- dbt READS raw data
GRANT USAGE ON DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT USAGE ON ALL SCHEMAS IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT USAGE ON FUTURE SCHEMAS IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT SELECT ON ALL TABLES IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT SELECT ON FUTURE TABLES IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT SELECT ON ALL VIEWS IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;
GRANT SELECT ON FUTURE VIEWS IN DATABASE RAW TO ROLE QUICKBITE_DBT_ROLE;

-- dbt BUILDS in QUICKBITE (it creates its own schemas and owns them)
GRANT USAGE, CREATE SCHEMA ON DATABASE QUICKBITE TO ROLE QUICKBITE_DBT_ROLE;

-- 4. Key pair: paste your PUBLIC key (rsa_key.pub), only the lines
--    between -----BEGIN PUBLIC KEY----- and -----END PUBLIC KEY-----.
--    The PRIVATE key (rsa_key.p8) goes only into dbt. Never show it on screen.
ALTER USER DBT_USER SET RSA_PUBLIC_KEY = '<paste public key here>';

-- 5. Check: RSA_PUBLIC_KEY_FP should now show a fingerprint
DESC USER DBT_USER;

-- dbt platform connection settings after this script:
--   Account:   <your account identifier>   Database: QUICKBITE   Warehouse: DBT_WH
--   Role:      QUICKBITE_DBT_ROLE          Auth: Key pair, Username: DBT_USER
-- Note (Sushil's own account): schemas built earlier as ACCOUNTADMIN
-- (DEV_PRACTICE_*) stay owned by ACCOUNTADMIN. Use a new dev schema name in
-- your dbt credentials, then drop the old DEV_PRACTICE_* schemas.
