-- Grain: one row per order, every status.
-- Revenue for the company comes from this table. Money columns say what was taken from what;
-- the word "net" alone is not used. Keys are hashed with the same macro as the dimensions, so no lookups.
with

orders as (
    select * from {{ ref('stg_orders') }}
),

items as (
    select * from {{ ref('int_order_items_summary') }}
),

-- one payment per order today, but a payments system can send a failed and a successful attempt:
-- pick one row per order (successful first, then latest) so the grain can never fan out
payments as (
    select order_id, payment_method, payment_status
    from {{ ref('stg_payments') }}
    qualify row_number() over (
        partition by order_id
        order by iff(payment_status = 'success', 0, 1), paid_at desc
    ) = 1
),

restaurants as (
    select restaurant_id, commission_rate::number(10, 4) as commission_rate
    from {{ ref('stg_restaurants') }}
)

select
    -- keys
    {{ generate_surrogate_key(['o.order_id']) }}          as order_key,
    {{ generate_surrogate_key(['o.customer_id']) }}       as customer_key,
    {{ generate_surrogate_key(['o.restaurant_id']) }}     as restaurant_key,
    {{ generate_surrogate_key(['p.payment_method']) }}    as payment_method_key,
    {{ generate_surrogate_key(['o.promo_id']) }}          as promo_key,   -- null promo -> one "No promotion" key
    o.ordered_at::date                                    as order_date,

    -- degenerate dimension
    o.order_id,

    -- flags
    o.order_status,
    p.payment_status,
    o.promo_id is not null                                as is_promo_order,

    -- money (fixed decimals, never float)
    o.subtotal_amount::number(38, 2)                      as subtotal_amount,
    o.delivery_fee::number(38, 2)                         as delivery_fee,
    o.platform_fee::number(38, 2)                         as platform_fee,
    o.gst_amount::number(38, 2)                           as gst_amount,
    o.promo_discount_amount::number(38, 2)                as promo_discount_amount,
    o.total_amount::number(38, 2)                         as gross_order_value,
    (o.total_amount - o.promo_discount_amount)::number(38, 2)
                                                          as gross_minus_promo_discount,
    r.commission_rate                                     as commission_rate_at_order,
    (o.total_amount * r.commission_rate)::number(38, 2)   as platform_commission_amount,
    (o.total_amount - o.total_amount * r.commission_rate)::number(38, 2)
                                                          as restaurant_payout_amount,

    -- counts
    i.item_lines,
    i.item_quantity,

    -- times
    o.ordered_at,
    o.delivered_at,
    datediff('minute', o.ordered_at, o.delivered_at)      as delivery_minutes

from orders as o
left join items as i
    on o.order_id = i.order_id
left join payments as p
    on o.order_id = p.order_id
left join restaurants as r
    on o.restaurant_id = r.restaurant_id
