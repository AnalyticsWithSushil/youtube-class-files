-- Not one rupee added or lost: raw orders vs fct_orders, per day, count and total amount.
-- Full outer join + coalesce so a day missing on either side is reported.
with raw_days as (
    select ordered_at::date as order_date, count(*) as row_count, sum(total_amount) as amount
    from {{ source('quickbite_transactional', 'orders') }}
    group by 1
),

mart_days as (
    select order_date, count(*) as row_count, sum(gross_order_value) as amount
    from {{ ref('fct_orders') }}
    group by 1
)

select
    coalesce(r.order_date, m.order_date) as order_date,
    coalesce(r.row_count, 0)             as raw_rows,
    coalesce(m.row_count, 0)             as mart_rows,
    coalesce(r.amount, 0)                as raw_amount,
    coalesce(m.amount, 0)                as mart_amount
from raw_days as r
full outer join mart_days as m
    on r.order_date = m.order_date
where coalesce(r.row_count, 0) <> coalesce(m.row_count, 0)
   or coalesce(r.amount, 0) <> coalesce(m.amount, 0)
