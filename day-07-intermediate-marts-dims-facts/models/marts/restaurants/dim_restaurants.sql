-- Restaurant dimension sourced from SCD Type 2 snapshot.
-- Current-state restaurant attributes only: what the restaurant IS.
-- Activity over time (last 30 days) lives in restaurant_activity, not here.

with

    snapshot as (
        select * from {{ ref('snp_restaurants') }}
        where dbt_valid_to = to_timestamp_ntz('9999-12-31 23:59:59')
    ),

    cities as (
        select city_id, city_name, state, city_tier
        from {{ ref('stg_cities') }}
    ),
    areas as (
        select area_id, area_name
        from {{ ref('stg_areas') }}
    )

select
    -- surrogate key
    {{ generate_surrogate_key(['s.restaurant_id']) }}     as restaurant_key,

    -- natural key
    s.restaurant_id,
    s.restaurant_name,

    -- classification
    s.cuisine_type,
    s.restaurant_tier,
    s.is_active,
    s.is_verified,
    s.is_purely_vegetarian,

    -- geography
    -- city of the restaurant, from the restaurant record, not from its delivery area
    s.city_id,
    ci.city_name,
    ci.state,
    ci.city_tier,
    s.area_id,
    ar.area_name,

    -- operational attributes
    s.average_prep_time_minutes,
    s.minimum_order_amount,
    s.average_cost_for_two,
    s.commission_rate,

    -- onboarding date
    s.created_at,

    -- SCD2 metadata
    s.dbt_scd_id,
    s.dbt_updated_at,

    -- audit
    {{ add_audit_columns(hash_columns=['s.restaurant_id']) }}

from snapshot as s
left join cities as ci
    on s.city_id = ci.city_id
left join areas as ar
    on s.area_id = ar.area_id

