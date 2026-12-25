{% set expression = 'status' %}
{% for step in ['trim', 'lower'] %}
    {% set expression = step ~ '(' ~ expression ~ ')' %}
{% endfor %}

{% set ns = namespace(expression='status') %}
{% for step in ['trim', 'lower'] %}
    {% set ns.expression = step ~ '(' ~ ns.expression ~ ')' %}
{% endfor %}

select
    '{{ expression }}' as plain_set,
    '{{ ns.expression }}' as namespace_set
