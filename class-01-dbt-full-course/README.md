# Class 1: dbt full course in 50 minutes (theory)

Video: https://youtu.be/R8TsuRzuvpc

You join QuickBite, a food delivery app, as its first analytics engineer. Four business questions take us from data modeling to dbt. The hands-on Snowflake build starts in Class 2.

## What this class covers

1. Data engineer vs analytics engineer vs data analyst
2. ETL to ELT, and why "SQL at scale" breaks without a tool
3. Data modeling: conceptual, logical and physical models
4. 3NF vs dimensional modeling vs Data Vault vs One Big Table
5. Facts, dimensions, grain and the star schema
6. The bus matrix: from business questions to marts
7. Slowly changing dimensions (Type 1 vs Type 2)
8. What dbt is (and is not): models, `ref()`, tests, docs, Git
9. dbt capabilities real teams use: packages, unit tests, contracts, snapshots, Mesh, jobs, exposures, Catalog, semantic layer

## The four business questions

| Question | Mart it leads to |
|---|---|
| Which restaurants sell the most? | Revenue by restaurant |
| Do late deliveries hurt ratings? | Delivery performance |
| Where do refunds come from? | Refunds and payments |
| Which cities grow fastest? | Growth by city |

See how these became real models in [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt).

## Star schema in one picture

```
            dim_customers
                  |
dim_restaurants - fct_orders - dim_cities
                  |
              dim_date
```

Facts hold events and numbers (one row per order). Dimensions hold the who, what, where and when.

## Quick quiz

1. Who builds a late deliveries table: data engineer, analytics engineer or analyst?
2. "A customer places orders": conceptual, logical or physical model?
3. Restaurant name: measure, key or dimension attribute?
4. You need the history of a customer's city. SCD Type 1 or Type 2?
5. Can dbt pull data from an ads platform?

<details><summary>Answers</summary>

1. The analytics engineer: it turns raw data into a clean, tested table.
2. Conceptual: only things and how they relate, no columns yet.
3. Dimension attribute.
4. Type 2: a new row per change, with valid from / valid to dates.
5. No. dbt only transforms data that is already in the warehouse. A loader (Fivetran, Airbyte, a script) brings it in.

</details>

## Interview questions

- **ETL vs ELT?** ETL transforms on a separate server before loading. ELT loads raw data first and transforms inside the warehouse.
- **What is the grain of a fact table?** What one row means, for example one row per order. Decide it first.
- **Fact vs dimension?** Facts are events with numbers you add up. Dimensions describe them.
- **SCD Type 1 vs Type 2?** Type 1 overwrites the old value. Type 2 keeps every version as a new row.
- **What does `ref()` do?** Points to another model, builds the dependency graph, and picks the right schema for each environment.

Next: [Class 2, connect dbt to Snowflake](../class-02-setup).
