-- Change once with find and replace:
--   DEV_YOURNAME   your own dbt target schema prefix

-- Day 7: every number used in the scripts, with the result as measured in the class (Snowflake, QUICKBITE.dev_yourname_*).

-- p7a1, p7a11: two net revenues (delivered orders)
select sum(net_revenue) from QUICKBITE.dev_yourname_MARTS_FINANCE.FCT_REVENUE where order_status = 'delivered';        -- 25,087,452.02
select sum(restaurant_net_revenue), sum(gross_revenue), sum(total_orders)
from QUICKBITE.dev_yourname_MARTS_RESTAURANTS.FCT_RESTAURANT_REVENUE;                                                     -- 20,470,543.16 / 25,976,783.79 / 24,874
select sum(o.total_amount), sum(o.total_amount - o.promo_discount_amount), sum(o.promo_discount_amount),
       sum(e.platform_commission), sum(o.total_amount) - sum(e.platform_commission)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join QUICKBITE.dev_yourname_INTERMEDIATE.INT_ORDERS_ENRICHED e using (order_id)
where o.order_status = 'delivered';   -- 25,976,783.79 / 25,087,452.02 / 889,331.77 / 5,506,240.63 / 20,470,543.16

-- p7a11: is the discount already in total_amount? (all orders)
select count(*), count_if(abs(total_amount - (subtotal_amount + delivery_fee + platform_fee + gst_amount - promo_discount_amount)) < 0.01),
       count_if(abs(total_amount - (subtotal_amount + delivery_fee + platform_fee + gst_amount)) < 0.01), count_if(promo_discount_amount > 0)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS;   -- 50,000 / 40,521 / 40,138 / 9,862  => 383 of 9,862 promo orders match "after discount"

-- p7a11: commission base and float rate
select sum(o.subtotal_amount * r.commission_rate), sum(o.total_amount * r.commission_rate), min(r.commission_rate), max(r.commission_rate)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join QUICKBITE.dev_yourname_STAGING.STG_RESTAURANTS r using (restaurant_id)
where o.order_status = 'delivered';   -- 5,356,688.43 / 5,506,240.63 / 0.17999999999999999 / 0.25 (column type FLOAT)

-- p7a3: aggregate first, then join; sum distinct
with s as (select order_id, count(*) item_lines from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS group by 1)
select (select count(*) from s), count(*), sum(o.total_amount)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o left join s using (order_id) where o.order_status = 'delivered';   -- 50,000 / 24,874 / 25,976,783.79
select count(*), sum(o.total_amount), sum(distinct o.total_amount)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS i using (order_id)
where o.order_status = 'delivered';   -- 74,622 / 77,930,351.37 / 6,123,763.34
select count(*) - count(distinct total_amount) from QUICKBITE.dev_yourname_STAGING.STG_ORDERS where order_status = 'delivered';   -- 18,551 (6,323 distinct totals)

-- p7a3: chasm trap, items x delivery events
select count(*), sum(o.total_amount)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o
join QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS i using (order_id)
join QUICKBITE.dev_yourname_MARTS_OPERATIONS.FCT_DELIVERY_EVENT_LOG e using (order_id)
where o.order_status = 'delivered';   -- 373,110 / 389,651,756.85 (events: 124,370 = 5 per delivered order)

-- p7a4: which intermediate models exist in Snowflake
select table_name, table_type, row_count from QUICKBITE.information_schema.tables where table_schema = 'dev_yourname_INTERMEDIATE';   -- INT_ORDERS_ENRICHED, BASE TABLE, 50,000 only

-- p7a5: surrogate key details
select concat_ws('|', 'C1042', null), sha2(concat('12','3')) = sha2(concat('1','23')), sha2(concat_ws('|','12','3')) = sha2(concat_ws('|','1','23')),
       length(sha2('x')), length(md5('x'));   -- NULL / true / false / 64 / 32
select customer_id, customer_key,
       to_varchar(sha2(concat_ws('|', coalesce(cast(customer_id as varchar), '_dbt_utils_surrogate_key_null_')))) = customer_key
from QUICKBITE.dev_yourname_MARTS_CUSTOMERS.DIM_CUSTOMERS order by customer_id limit 1;   -- C0000000001 / e924c4997b5e... / true

-- p7a6: dim_customers problems
select min(days_since_last_order), count_if(is_active_30d), listagg(distinct churn_risk_tier, ','), count_if(total_orders is null)
from QUICKBITE.dev_yourname_MARTS_CUSTOMERS.DIM_CUSTOMERS;   -- 1,090 / 0 / high / 849
select max(ordered_at) from QUICKBITE.dev_yourname_STAGING.STG_ORDERS;   -- 2023-12-30 22:29:17
with h as (select customer_id, max(ordered_at) last_o from QUICKBITE.dev_yourname_STAGING.STG_ORDERS where order_status in ('delivered','refunded') group by 1),
m as (select max(ordered_at) mx from QUICKBITE.dev_yourname_STAGING.STG_ORDERS)
select count_if(datediff('day', last_o, mx) >= 45), count_if(datediff('day', last_o, mx) between 21 and 44),
       count_if(datediff('day', last_o, mx) < 21), count_if(datediff('day', last_o, mx) <= 30) from h, m;   -- 8,432 / 369 / 350 / 501
select count_if(dbt_valid_to is null), count_if(dbt_valid_to = to_timestamp_ntz('9999-12-31 23:59:59'))
from QUICKBITE.dev_yourname_SNAPSHOTS.SNP_CUSTOMERS;   -- 0 / 10,000

-- p7a7: dim_restaurants
select count_if(orders_last_30d is null) from QUICKBITE.dev_yourname_MARTS_RESTAURANTS.DIM_RESTAURANTS;   -- 5,000 of 5,000
select count_if(r.city_id <> a.city_id), count(distinct c.state)
from QUICKBITE.dev_yourname_STAGING.STG_RESTAURANTS r join QUICKBITE.dev_yourname_STAGING.STG_AREAS a using (area_id)
join QUICKBITE.dev_yourname_STAGING.STG_CITIES c on c.city_id = r.city_id;   -- 4,767 / 16
select count(*) from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join QUICKBITE.dev_yourname_STAGING.STG_RESTAURANTS r using (restaurant_id)
where o.city_id <> r.city_id;   -- 47,544

-- p7a8: payment methods and menu items
select count(*) from QUICKBITE.dev_yourname_STAGING.STG_PAYMENT_METHODS;   -- 10 (incl. emi)
select count(*) from QUICKBITE.dev_yourname_MARTS_FINANCE.DIM_PAYMENT_METHODS;   -- 9 (no emi)
select count(*) from QUICKBITE.dev_yourname_STAGING.STG_PAYMENTS
where payment_method not in (select payment_method_name from QUICKBITE.dev_yourname_STAGING.STG_PAYMENT_METHODS);   -- 0
select count(*), count(distinct menu_item_id) from QUICKBITE.dev_yourname_STAGING.STG_MENU_ITEMS;   -- 25,000 / 25,000
with oi as (select menu_item_id, count(distinct item_name) names from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS group by 1)
select count(*), count_if(names > 1), max(names),
       (select count(*) from QUICKBITE.dev_yourname_STAGING.STG_MENU_ITEMS m where m.menu_item_id not in (select menu_item_id from oi)) from oi;   -- 24,935 / 24,566 / 17 / 65
select count_if(oi.restaurant_id = m.restaurant_id), count_if(oi.item_name = m.item_name), count_if(oi.unit_price = m.base_price)
from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS oi join QUICKBITE.dev_yourname_STAGING.STG_MENU_ITEMS m using (menu_item_id);   -- 20 / 10 / 200 of 150,000
-- worst dish MI0000023364: 17 sold names, menu name Item_0000023364
-- latest sold by ORDER time (stg_order_items.created_at is the load time, the same on every row: a tie, never order by it)
select oi.item_name from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS oi join QUICKBITE.dev_yourname_STAGING.STG_ORDERS o using (order_id)
where oi.menu_item_id = 'MI0000023364' qualify row_number() over (partition by oi.menu_item_id order by o.ordered_at desc) = 1;   -- Item_0000009555

-- p7a9: order items vs order subtotal
select count(*), count_if(item_subtotal = unit_price * quantity), count_if(customization_price_delta <> 0), count(*) - count(distinct order_item_id)
from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS;   -- 150,000 / 150,000 / 74,739 / 0
with i as (select order_id, sum(item_subtotal) s from QUICKBITE.dev_yourname_STAGING.STG_ORDER_ITEMS group by 1)
select count_if(i.s <> o.subtotal_amount), count_if(abs(i.s - o.subtotal_amount) > 1), sum(i.s), sum(o.subtotal_amount)
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join i using (order_id);   -- 49,995 / 49,989 / 190,688,398 / 51,046,074
select sum(unit_price * quantity), sum((unit_price + customization_price_delta) * quantity) from RAW.QUICKBITE_TRANSACTIONAL.ORDER_ITEMS;   -- 190,688,398 / 203,029,669

-- p7a10: order fact inputs
select count_if(order_status = 'delivered'), count_if(order_status = 'accepted'), count_if(promo_id is null) from QUICKBITE.dev_yourname_STAGING.STG_ORDERS;   -- 24,874 / 25,126 / 40,138
select count(*), count(distinct order_id) from QUICKBITE.dev_yourname_STAGING.STG_PAYMENTS;   -- 50,000 / 50,000
select sum(total_amount) from QUICKBITE.dev_yourname_STAGING.STG_ORDERS o join QUICKBITE.dev_yourname_STAGING.STG_PROMOTIONS p using (promo_id)
where o.order_status = 'delivered';   -- 4,445,897.49
select count(distinct to_varchar(sha2(concat_ws('|', coalesce(cast(promo_id as varchar), '_dbt_utils_surrogate_key_null_')))))
from QUICKBITE.dev_yourname_STAGING.STG_ORDERS where promo_id is null;   -- 1
select min(date_day), max(date_day) from QUICKBITE.dev_yourname_UTILITIES.DIM_DATES;   -- 2020-01-01 / 2030-12-30, 0 order dates missing

-- p7a12: raw reconciliation
select count(*), sum(total_amount) from RAW.QUICKBITE_TRANSACTIONAL.ORDERS;   -- 50,000 / 52,459,638.53
-- per day raw vs staging: 0 of 1,460 days differ; raw vs staging inner joined to promotions: 1,460 of 1,460 days differ

-- Built fct_orders in dbt Studio (2026-12-25, branch claude/project-thread-v5tjs2): 72 nodes, 70 pass, 1 warn
-- (assert_order_items_reconcile_to_order_subtotal, expected), 1 skipped (int_customer_order_history, ephemeral).
-- Fixed decimals (rate number(10,4), amounts number(38,2), commission rounded per order) vs the float marts:
select sum(restaurant_payout_amount)   as payout,      -- 20,470,556.47 (float mart: 20,470,543.16, about 13 rupees apart)
       sum(platform_commission_amount) as commission,  -- 5,506,253.48  (float mart: 5,506,240.63)
       sum(gross_minus_promo_discount) as finance_net, -- 25,087,452.02 (same as fct_revenue)
       sum(gross_order_value)          as gross        -- 25,976,783.79
from QUICKBITE.dev_yourname_MARTS_FINANCE.FCT_ORDERS
where order_status = 'delivered';
-- Post-hook audit table QUICKBITE.dev_yourname_AUDIT.MART_ROW_COUNTS after one build: 8 rows
-- (fct_orders 50,000, fct_order_items 150,000, dim_menu_items 25,000, dim_customers 10,000,
--  dim_restaurants 5,000, dim_restaurant_health_py 5,000, dim_payment_methods 10, restaurant_activity 478).
