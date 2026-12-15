# Class 3: dbt real time project, project structure and sources

Video: https://youtu.be/q_9pZBydwXc

Your first week as an analytics engineer on a real dbt project. One business request at QuickBite goes from the stakeholder's question to a Jira ticket, the data model, the repo and the sources file, line by line.

## What this class covers

1. What an analytics engineer does, and who the stakeholders are
2. Data team roles: product owner, business analyst, data modeler, scrum master
3. Requirements, Scrum sprints and a Jira ticket (QB-142) with acceptance criteria
4. Star schema, grain, and planning models from right to left
5. Tour of [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt) and the dbt project structure
6. dbt sources: why `source()` beats a table name, freshness, meta, tags, audit columns
7. Source to staging mapping, materializations, persist_docs, grants, contracts and query tags

## Files to open in quickbite-dbt

- Sources file, line by line: [dbt/models/staging/orders/_sources.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/models/staging/orders/_sources.yml)
- First staging model: [dbt/models/staging/orders/stg_orders.sql](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/models/staging/orders/stg_orders.sql)
- Project config (query tag, materializations): [dbt/dbt_project.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/dbt_project.yml)
- Project variables (`bi_role`, `delivery_sla_minutes`): [dbt/vars.yml](https://github.com/AnalyticsWithSushil/quickbite-dbt/blob/main/dbt/vars.yml)

## SQL in this folder

- [raw-sources-and-freshness.sql](raw-sources-and-freshness.sql): list the RAW schemas and tables, and check how old the latest orders load is (read only).
- [bi-role.sql](bi-role.sql): create `QUICKBITE_BI_ROLE`, the role dbt grants SELECT to on mart tables.

## Try it yourself

```
dbt source freshness
dbt build --select source:quickbite_transactional+
```

## Quick quiz

1. In a dbt project, which layer should call `source()`? A) Staging B) Intermediate C) Marts
2. Why use `source()` instead of typing `RAW.QUICKBITE_TRANSACTIONAL.ORDERS`? A) Faster queries B) One place to change, plus lineage, tests and freshness C) It copies the raw table into dbt
3. What is the grain of `fct_revenue`? A) One row per customer B) One row per day C) One row per order
4. Which column should source freshness use for a Fivetran table? A) `_FIVETRAN_SYNCED` B) `UPDATED_AT` C) `ORDER_DATE`
5. Who decides what the data team works on next? A) The scrum master B) The product owner C) The analytics engineer

<details><summary>Answers</summary>

1. A. Raw data enters through one door. Every other layer uses `ref()`.
2. B. If a schema moves, you edit one YAML line.
3. C. Get the grain wrong and every total is wrong.
4. A. Freshness asks when data last arrived, and the loader's synced column records exactly that.
5. B. The product owner orders the backlog. The scrum master runs the process.

</details>

## Interview question

How does dbt give a BI role SELECT on new tables automatically? Put `+grants` with `select: ["{{ var('bi_role') }}"]` on the marts folder in dbt_project.yml. Every time dbt builds a mart table, it applies the grant, so new tables are readable without a ticket to the admin.

Next: [Day 4, part 1, why dbt + every config file](../day-04-part1).
