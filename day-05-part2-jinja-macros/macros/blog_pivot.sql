{# A pivot macro in the popular blog style. The else value is the bug when agg is count. #}
{% macro blog_pivot(column, values, agg='sum', measure='1', else_value='0') -%}
    {%- for v in values %}
    {{ agg }}(case when {{ column }} = '{{ v }}' then {{ measure }} else {{ else_value }} end) as {{ v }}_{{ agg }}
    {%- if not loop.last %},{% endif %}
    {%- endfor %}
{%- endmacro %}
