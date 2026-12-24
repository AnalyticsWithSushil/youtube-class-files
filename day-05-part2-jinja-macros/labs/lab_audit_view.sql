{{ config(materialized='view', enabled=(target.name != 'prod')) }}
select 1 as order_id,
    {{ lab_audit_columns() }}
