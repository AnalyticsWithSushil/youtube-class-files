-- Grain: one row per dish on a restaurant's menu.
-- Built from the master list (stg_menu_items), not from order lines, so dishes that never sold are kept.
select
    {{ generate_surrogate_key(['menu_item_id']) }}   as menu_item_key,
    menu_item_id,
    restaurant_id,
    item_name,
    item_category,
    base_price,
    is_vegetarian,
    is_available
from {{ ref('stg_menu_items') }}
