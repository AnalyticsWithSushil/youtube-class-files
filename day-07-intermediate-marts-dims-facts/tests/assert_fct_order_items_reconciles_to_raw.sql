-- Raw order items vs fct_order_items: row count and sum of quantity * unit price (raw has no subtotal column).
with raw_items as (
    select count(*) as row_count, sum(quantity * unit_price) as amount
    from {{ source('quickbite_transactional', 'order_items') }}
),

mart_items as (
    select count(*) as row_count, sum(item_subtotal) as amount
    from {{ ref('fct_order_items') }}
)

select r.row_count as raw_rows, m.row_count as mart_rows, r.amount as raw_amount, m.amount as mart_amount
from raw_items as r
cross join mart_items as m
where r.row_count <> m.row_count or r.amount <> m.amount
