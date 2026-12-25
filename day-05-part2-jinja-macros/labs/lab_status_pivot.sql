{% set statuses = ['accepted', 'delivered'] %}
select
    date_trunc('week', ordered_at) as order_week,
{%- for s in statuses %}
    sum(case when order_status = '{{ s }}' then 1 else 0 end) as {{ s }}_orders{% if not loop.last %},{% endif %}
{%- endfor %}
from {{ ref('stg_orders') }}
group by 1
order by 1
