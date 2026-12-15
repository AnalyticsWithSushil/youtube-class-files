-- Class 3: the BI role that dbt grants use (safe to rerun)
-- dbt grants SELECT on each mart table to this role via +grants and var('bi_role').
-- Replace YOURNAME with your dev schema name (dev schemas look like DEV_YOURNAME_MARTS_FINANCE).

use role USERADMIN;
create role if not exists QUICKBITE_BI_ROLE comment = 'BI tools: read marts only, select granted by dbt';

use role SECURITYADMIN;
grant role QUICKBITE_BI_ROLE to role SYSADMIN;
grant usage on database QUICKBITE to role QUICKBITE_BI_ROLE;
grant usage on schema QUICKBITE.DEV_YOURNAME_MARTS_FINANCE     to role QUICKBITE_BI_ROLE;
grant usage on schema QUICKBITE.DEV_YOURNAME_MARTS_CUSTOMERS   to role QUICKBITE_BI_ROLE;
grant usage on schema QUICKBITE.DEV_YOURNAME_MARTS_OPERATIONS  to role QUICKBITE_BI_ROLE;
grant usage on schema QUICKBITE.DEV_YOURNAME_MARTS_RESTAURANTS to role QUICKBITE_BI_ROLE;

-- No SELECT here on purpose: dbt adds it on every build.
show grants to role QUICKBITE_BI_ROLE;
