{# Print, do, hide. This comment never reaches Snowflake. #}
-- This SQL comment does reach Snowflake.
{% set lookback_days = 90 %}
select
    order_id,
    total_amount * {{ 1 - 0.1 }} as discounted_amount
from {{ ref('stg_orders') }}
where ordered_at >= dateadd(day, -{{ lookback_days }}, current_date)
