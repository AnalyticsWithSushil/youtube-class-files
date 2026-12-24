{% set cols = ['order_id', 'order_status'] %}
select concat_ws('|',
{%- for c in cols %}
    {{ c }}{% if not loop.last %}{% endif %},
{%- endfor %}
) as glued
from {{ ref('stg_orders') }}
limit 1
