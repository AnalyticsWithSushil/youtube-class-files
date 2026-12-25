-- Grain: one row per dish line on an order.
-- Quantity and prices as recorded by the order item source; item_subtotal is quantity * unit_price
-- (computed in staging, without the customization delta). Does NOT reconcile to the order subtotal:
-- see tests/assert_order_items_reconcile_to_order_subtotal.sql. Use fct_orders for revenue.
with

items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select order_id, customer_id, ordered_at, order_status
    from {{ ref('stg_orders') }}
)

-- parent (orders) joined onto children (items): the grain stays at one row per item
select
    {{ generate_surrogate_key(['i.order_item_id']) }}   as order_item_key,
    i.order_item_id,
    i.order_id,
    {{ generate_surrogate_key(['i.menu_item_id']) }}    as menu_item_key,
    {{ generate_surrogate_key(['i.restaurant_id']) }}   as restaurant_key,
    {{ generate_surrogate_key(['o.customer_id']) }}     as customer_key,
    o.ordered_at::date                                  as order_date,
    o.order_status,
    i.item_name                                         as item_name_as_sold,
    i.unit_price::number(38, 2)                         as unit_price_as_sold,
    i.quantity,
    i.item_subtotal::number(38, 2)                      as item_subtotal,
    i.customization_price_delta::number(38, 2)          as customization_price_delta
from items as i
inner join orders as o
    on i.order_id = o.order_id
