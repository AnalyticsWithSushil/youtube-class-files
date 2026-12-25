# Day 7: intermediate models, dimensions and facts

Video: link added after upload.

## Files

- [day07_queries.sql](day07_queries.sql): every query from the class, in order, with the results we saw
- [models/](models/), [tests/](tests/), [macros/](macros/): the Day 7 dbt files (intermediate model, dimensions, facts, reconciliation tests, the post-hook macro), as they sit in the project

Copy these folders into the same folders of [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt), then run `dbt build --select +fct_orders +fct_order_items`.
The marts post-hook and the on-run-start lines from the class go into `dbt_project.yml`; see the macro file for what they call.

## Homework

1. Write the grain sentence for every model you built today, and for three existing marts in your own project. If one takes you more than a minute, you've found something worth fixing.
2. Build dim_promotions. From stg_promotions, five thousand promotions. Add the unknown member row: a null promo ID, the name "No promotion", and the key from the same macro. Then add a relationships test from fct_orders. If the test passes, all forty thousand orders without a promo found their row.
3. Write a reconciliation test for payments. Raw payments against staging payments, per day, count and amount. Then break it on purpose, and watch it fail.

## Pause questions: answers

**Grain of dim_customers?**
- One row per customer (the current version).
- Unique test: customer_key (and customer_id).
- Not null on both.

**Payments per order, total still correct?**
- 1. payments to one row per order (count, sum) in a CTE or model.
- 2. test order_id unique there.
- 3. then join it to the orders.

**Project: view. Block: table. YAML: ephemeral?**
- A table.
- The config block in the SQL is the most specific.
- It beats the YAML and the project file.

**Phone cleaning: ephemeral, view or table?**
- A table (a view only if it's cheap).
- The audit macro rules out ephemeral (question 2).
- 4 marts: compute the regex once (question 3).

**Surrogate key of a payments fact?**
- payment_id, if the source gives one per attempt.
- Otherwise order_id + payment attempt time (or status).
- order_id alone repeats: test unique to prove it.

**Three orders, all cancelled?**
- Total delivered orders: 0 (we know: none).
- First delivered order date: null (it never happened).
- Not 0, not a fake date.

**Last year's revenue by area?**
- It shows the NEW area: the dimension holds only today's row.
- Finance usually wants the area at the time of the order.
- That needs history (type 2) or the area stored on the fact.

**New city, no orders: in the filter?**
- Yes, when the city dimension is built from stg_cities, the master list.
- A city list built from orders would miss it until the first order.
- The reference table makes it true.

**Delivery fee 40, items 100 and 300**
- Item value total: 100 + 300 = 400.
- Item 1: 40 x 100 / 400 = 10 rupees.
- Item 2: 40 x 300 / 400 = 30 rupees. 10 + 30 = 40.

**City A: 20 and 40 min. City B: 90 min.**
- True average: (20 + 40 + 90) / 3 = 50 minutes.
- Average of city averages: (30 + 90) / 2 = 60 minutes.
- Store the minutes, average in the report.

**Commission 22% to 18% on 1 March.**
- commission_rate_at_order: the rate valid on the order date (from the snapshot).
- From the dimension: every February order recomputed at 18%,
- so February payouts change in every report.

**Two orders swap days with the same amount.**
- Not caught: each day keeps the same count and sum.
- Level three catches it: compare per key (order ID with its date).
- Run it when level two can't explain a problem.

**dim_customers private, customers group.**
- No. Private means only models in the same group may ref it.
- The finance model is in the finance group, so dbt refuses the ref.
- Protected or public lets any model in the project use it.
