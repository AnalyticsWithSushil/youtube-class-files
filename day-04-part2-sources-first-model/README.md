# Day 4, part 2: sources, freshness and the first model

Video: https://youtu.be/8Jy7x82auVg

## What this class covers

1. dbt sources: `_sources.yml` line by line, and why `source()` beats a typed table name
2. Source freshness: [freshness-example.yml](freshness-example.yml)
3. 7 real dbt mistakes and how to read each error
4. Your first staging model, `stg_menu_items`, with 3 CTEs and 6 tests
5. What dbt sends to Snowflake when you press run, transient tables and query tags
6. Materializations, and which config wins: the model file, YAML or `dbt_project.yml`
7. Node selection, logs, artifacts and 10 interview questions

## The first staging model

Copy these two files into the [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt) project, under `dbt/`, at the same paths:

| File | What it is |
|---|---|
| [stg_menu_items.sql](models/staging/restaurants/stg_menu_items.sql) | The model: rename, cast, clean. One row per menu item |
| [_menu_items.yml](models/staging/restaurants/_menu_items.yml) | Descriptions and 6 tests |

```
dbt build --select stg_menu_items
```

The YAML file says `materialized: table` and the model says `view`, on purpose. Build it and look in Snowflake: the setting inside the model wins.

## Add freshness to QuickBite

Copy the `config:` block from [freshness-example.yml](freshness-example.yml) into `dbt/models/staging/restaurants/_sources.yml` in the [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt) project, then run the check.

In dbt Studio:

```
dbt freshness --resource-type source
```

In dbt Core:

```
dbt source freshness
```

If your data was loaded more than 48 hours ago, the check reports an error. That is the check doing its job: load the data again, or use a wider limit while you practise.

## The comment trap

A config commented out with `--` still runs, because Jinja runs before SQL comments mean anything:

```sql
-- {{ config(materialized='table') }}    this config is still applied
{# {{ config(materialized='table') }} #}  this one is really off
```

Next: [Day 5, part 1](../day-05-part1-staging-materializations), staging models, views, tables and the result cache.
