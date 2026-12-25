-- The blog pivot macro, called with count. Compare the three numbers.
select
    {{ blog_pivot('order_status', ['accepted'], agg='count') }},
    count(case when order_status = 'accepted' then 1 end) as accepted_count_no_else,
    sum(case when order_status = 'accepted' then 1 else 0 end) as accepted_sum
from {{ ref('stg_orders') }}
