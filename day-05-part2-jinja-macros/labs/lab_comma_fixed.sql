{% set cols = ['order_id', 'order_status', 'total_amount'] %}
select
{%- for c in cols %}
    {{ c }}{% if not loop.last %},{% endif %}
{%- endfor %}
from {{ ref('stg_orders') }}
limit 1
