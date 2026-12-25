{% set statuses = ['accepted', 'delivered'] %}
select
{% for s in statuses %}
    '{{ s }}' as no_dash_{{ s }}{% if not loop.last %},{% endif %}
{% endfor %}
, 'tidy' as divider
{%- for s in statuses %}
    , '{{ s }}' as with_dash_{{ s }}
{%- endfor %}
