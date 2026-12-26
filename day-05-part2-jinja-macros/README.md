# Day 5, part 2: Jinja and macros

Video: https://youtu.be/pwn91tfow4M

Copy these files into the [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt) project, under `dbt/`:

| Folder here | Copy to | What it is |
|---|---|---|
| `macros/` | `dbt/macros/day05_part2/` | Macros built in the class |
| `examples/` | `dbt/analyses/day05_part2/` | One small file per idea: brackets, filters, loops, built in variables, pivots |
| `labs/lab_audit_view.sql`, `labs/lab_audit_table.sql` | `dbt/models/day05_part2/` | The two models of lab 3 |
| other files in `labs/` | `dbt/analyses/day05_part2/` | Labs 1, 2 and 4 |

Copy the macros first: the examples and labs call them. `dynamic_pivot` is already in quickbite-dbt.

## The bug from the first minute

```sql
count(case when order_status = 'accepted' then 1 else 0 end)  -- 50,000: counts every row, because 0 is not null
count(case when order_status = 'accepted' then 1 end)         -- 25,126
sum(case when order_status = 'accepted' then 1 else 0 end)    -- 25,126
```

Run it yourself with `examples/hook_pivot_bug.sql`.

## The 4 labs

1. `lab_status_pivot.sql`: one column per order status, from a list
2. `lab_customers_env.sql`: real emails in prod, hashed everywhere else
3. `lab_audit_columns.sql` (macro) with `lab_audit_view.sql` and `lab_audit_table.sql`: a fixed time for views, the real build time for tables
4. `lab_comma_broken.sql`, `lab_comma_fixed.sql`, `lab_comma_in_function.sql`: the comma bug from an interview

Snowflake accepts the extra comma in `lab_comma_broken.sql`. It rejects the same comma inside a function: `lab_comma_in_function.sql` fails on purpose. Delete that file when you have seen the error, so no broken file stays in your project.

## See the compiled SQL

```
dbt compile --select hook_pivot_bug
```

In dbt Studio, open the file and look at the Compiled code tab.

## Homework

1. Redo the 4 labs on your own copy of QuickBite without the video, with every twist.
2. Write a YAML file that documents `add_audit_columns`, `mask_pii` and `generate_surrogate_key`, with a description for every argument.
3. Find one macro that calls `run_query` in any project you have, and check that it sits inside `if execute`.
