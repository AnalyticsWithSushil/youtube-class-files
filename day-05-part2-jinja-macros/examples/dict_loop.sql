{% set column_map = {'order_id': 'order_id', 'tax_amount': 'gst_amount', 'total_amount': 'order_total'} %}
select
{%- for old_name, new_name in column_map.items() %}
    {{ old_name }} as {{ new_name }}{% if not loop.last %},{% endif %}
{%- endfor %}
from {{ ref('stg_orders') }}
