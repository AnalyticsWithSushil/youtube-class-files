{# Day 7 hook demo: a small audit table with each mart's row count after every build.
   on-run-start creates it (once per command); the marts post-hook inserts one row per model. #}
{% macro mart_row_counts_relation() -%}
    {{ target.database }}.{{ generate_schema_name('audit', none) | trim }}.mart_row_counts
{%- endmacro %}

{% macro create_audit_schema() -%}
    create schema if not exists {{ target.database }}.{{ generate_schema_name('audit', none) | trim }}
{%- endmacro %}

{% macro create_mart_row_counts() -%}
    create table if not exists {{ mart_row_counts_relation() }} (
        model_name  varchar,
        row_count   number,
        counted_at  timestamp_ntz
    )
{%- endmacro %}
