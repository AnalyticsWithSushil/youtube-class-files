{% macro paise_to_rupees_safe(column_name=none, scale=2) -%}
    {%- if column_name is none -%}
        {{ exceptions.raise_compiler_error("paise_to_rupees_safe: column_name is required, for example paise_to_rupees_safe('amount_paise')") }}
    {%- endif -%}
    round({{ column_name }} / 100.0, {{ scale }})
{%- endmacro %}
