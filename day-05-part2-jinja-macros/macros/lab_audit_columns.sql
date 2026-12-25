{% macro lab_audit_columns() -%}
    {%- if config.get('materialized') == 'view' -%}
    cast('{{ run_started_at }}' as timestamp) as built_at,
    {%- else -%}
    current_timestamp as built_at,
    {%- endif %}
    '{{ invocation_id }}' as run_id,
    '{{ this.schema }}' as schema_name
{%- endmacro %}
