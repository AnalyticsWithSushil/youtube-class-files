-- Known gap (sample data): item subtotals do not add up to the order subtotal.
-- Warn, do not fail, so the number stays visible on every run. Tolerance of one rupee for rounding.
{{ config(severity='warn') }}

with items as (
    select order_id, sum(item_subtotal) as item_subtotal_total
    from {{ ref('fct_order_items') }}
    group by order_id
)

select
    o.order_id,
    o.subtotal_amount,
    i.item_subtotal_total,
    i.item_subtotal_total - o.subtotal_amount as difference
from {{ ref('fct_orders') }} as o
inner join items as i
    on o.order_id = i.order_id
where abs(i.item_subtotal_total - o.subtotal_amount) > 1
