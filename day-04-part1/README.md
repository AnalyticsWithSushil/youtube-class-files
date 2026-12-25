# Day 4, part 1: why dbt, and every config file line by line

Video: https://youtu.be/B-aFKoh_ows

## What this class covers

1. Why dbt exists: ETL, then ELT in the cloud, and the pain of stored procedures
2. What dbt is, what it is not, and what it gives a data team
3. The mental model (dbt writes the SQL, Snowflake runs it) and your first ticket
4. Two ways to run dbt: dbt Core and the dbt platform
5. YAML for beginners: [yaml-cheatsheet.yml](yaml-cheatsheet.yml)
6. Every config file in [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt):
   - [dbt/dbt_project.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/dbt_project.yml)
   - [dbt/packages.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/packages.yml) and [dbt/package-lock.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/package-lock.yml)
   - [dbt/vars.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/vars.yml)
   - [dbt/profiles.yml.example](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/profiles.yml.example)
7. The models block: the plus sign, schema, tags, materializations
8. Environments: target, and [dbt/macros/generate_schema_name.sql](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/macros/generate_schema_name.sql)

## Try it yourself

In dbt Studio or with dbt Core, inside the quickbite-dbt project:

```
dbt deps
dbt show --inline "select '{{ target.name }}' as target_name, '{{ target.schema }}' as target_schema"
dbt build --select tag:staging
```

The first `dbt show` tells you which target you are on and your schema. `tag:staging` builds every staging model and runs its tests.

## Where one model lands (generate_schema_name)

| Target | Model `stg_menu_items` (custom schema `staging`) lands in |
|---|---|
| dev (you) | `DEV_<YOUR_NAME>_STAGING` |
| stage (pull request CI) | `CI_<run id>_STAGING` |
| preprod | `PREPROD_STAGING` |
| prod | `STAGING` |

Same SQL file, four places. Never type a schema name inside a model: use `ref()` and `source()`.

## Quick quiz

1. What is the one big difference between ETL and ELT?
2. When you run dbt on Snowflake, where does the SQL actually run?
3. A nightly job runs twice by mistake and revenue is not doubled. Which word is that?
4. Why does dbt_project.yml write `+materialized` with a plus?
5. With the QuickBite macro, where does `stg_menu_items` land in prod?

<details><summary>Answers</summary>

1. Where the transformation happens: on a separate server (ETL) or inside the warehouse (ELT).
2. In Snowflake. dbt writes and sends the SQL.
3. Idempotency.
4. The plus says it is a config, not a folder name.
5. `STAGING`.

</details>

## Interview question

How do you make sure a developer can never overwrite production data? Three layers: roles (the dev role has no rights on prod), the schema macro (anything that is not prod goes to a DEV schema), and process (only scheduled jobs build prod).

Next: [Day 4, part 2](../day-04-part2-sources-first-model), your first source, its freshness, and your first staging model.
