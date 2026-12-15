-- Class 3: what lands in RAW, and how fresh is it? (read only, safe to rerun)

-- 1. RAW schemas and table counts for QuickBite
select table_schema, count(*) as tables
from RAW.INFORMATION_SCHEMA.TABLES
where table_schema like 'QUICKBITE_%'
group by table_schema
order by table_schema;

-- 2. When did orders last arrive? Fivetran writes _FIVETRAN_SYNCED on every row it loads.
select
    max(_fivetran_synced)                                          as last_loaded,
    datediff('hour', max(_fivetran_synced), current_timestamp())  as hours_old
from RAW.QUICKBITE_TRANSACTIONAL.ORDERS;

-- If hours_old is bigger than the error_after you set in _sources.yml,
-- dbt source freshness fails before any dashboard shows stale numbers.
