-- Staging model for menu items: one row per menu item.
-- Source: RAW.QUICKBITE_RESTAURANTS.MENU_ITEMS (loaded by Fivetran)
-- Rules: rename, cast, clean. No joins, no business logic.

{{ config(materialized='view') }}

with

source as (
    {% if var('use_seed_data', false) %}
        select * from {{ ref('raw_menu_items') }}
    {% else %}
        select * from {{ source('quickbite_restaurants', 'menu_items') }}
    {% endif %}
),

renamed as (
    select
        -- primary key
        cast(menu_item_id as varchar)           as menu_item_id,

        -- foreign keys
        cast(restaurant_id as varchar)          as restaurant_id,

        -- item details
        trim(item_name)                         as item_name,
        lower(trim(item_category))              as item_category,

        -- price in rupees
        cast(base_price as number(10, 2))       as base_price,

        -- flags
        is_vegetarian,
        is_available,

        -- source metadata
        _fivetran_synced                        as _loaded_at

    from source
)

select
    menu_item_id,
    restaurant_id,
    item_name,
    item_category,
    base_price,
    is_vegetarian,
    is_available,
    _loaded_at,
    {{ add_audit_columns(
        record_source='FIVETRAN',
        src_filename='RAW.QUICKBITE_RESTAURANTS.MENU_ITEMS',
        src_load_dts='_loaded_at',
        hash_columns=['menu_item_id', 'base_price', 'is_available']
    ) }}
from renamed
