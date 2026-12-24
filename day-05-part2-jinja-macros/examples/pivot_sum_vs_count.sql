select
    {{ blog_pivot('order_status', ['accepted', 'delivered'], agg='sum') }},
    {{ blog_pivot('order_status', ['accepted', 'delivered'], agg='count') }}
from {{ ref('stg_orders') }}
