-- Grain: one row per order, with item totals.
-- Aggregate first, then join: brings order items to the order grain so marts can join without fan out.
-- Materialized as a view (breaks the ephemeral folder default) so it can be queried while debugging.
{{ config(materialized='view') }}

select
    order_id,
    count(*)                        as item_lines,
    sum(quantity)                   as item_quantity,
    sum(item_subtotal)              as item_subtotal_total,
    count(distinct item_category)   as distinct_categories
from {{ ref('stg_order_items') }}
group by order_id
