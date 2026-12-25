# Day 5, part 1: staging models, views, tables and the result cache

Video: https://youtu.be/2ojRItjmis8

These files go into the [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt) project, under `dbt/`, at the same paths.

| File | What it is |
|---|---|
| `models/staging/*/stg_*.sql` | The 5 staging models built in the class: customer addresses, areas, reviews, ticket comments, payment methods |
| `models/staging/_new_staging_models.yml` | Tests and descriptions for the 5 models |
| `macros/add_audit_columns.sql` | The fixed audit macro. Replace the one in `macros/03_audit_columns/` |

## The bug that was fixed

The old macro put `current_timestamp()` in every staging view. In a view, that runs when you query, so the column showed the query time, not the load time. In our test it also stopped Snowflake from reusing the cached result: the second run of the same query scanned the data again. The fixed macro uses `run_started_at` for views and the real build time for tables.

## Try it yourself

```
dbt build --select tag:staging
```

## Homework

1. Add freshness to every source, with the right column for each loader, and run the freshness command.
2. Build the 5 missing staging models from empty files, then compare with these.
3. Find a view with `current_timestamp` inside. Run the same query twice and check bytes scanned in query history.
