select
    '{{ this }}' as this_full,
    '{{ this.database }}' as this_database,
    '{{ this.schema }}' as this_schema,
    '{{ this.name }}' as this_name,
    '{{ target.name }}' as target_name,
    '{{ target.database }}' as target_database,
    '{{ target.schema }}' as target_schema,
    '{{ target.warehouse }}' as target_warehouse,
    '{{ invocation_id }}' as invocation_id,
    '{{ run_started_at }}' as run_started_at,
    {{ var('delivery_sla_minutes', 45) }} as delivery_sla_minutes
