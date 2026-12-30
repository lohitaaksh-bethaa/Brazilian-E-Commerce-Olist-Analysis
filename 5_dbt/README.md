# Olist analytics with dbt and Snowflake

Personal project. Turns the Olist CSV files into tested tables for reporting.

`raw (text)` → `staging (cleaned)` → `intermediate (one row per order)` → `marts (facts and dimensions)`

| Mart | One row per |
|---|---|
| `fct_orders` | order |
| `fct_order_items` | item sold |
| `dim_customers` | person, with RFM segment |
| `dim_products` | product |
| `dim_sellers` | seller |

## Run it
1. Run `setup/load_raw.sql` in Snowflake.
2. Run `dbt build`. It builds 15 models and runs 19 tests.

To run without Snowflake, load the CSV files as text into the `raw` schema of `olist_db.duckdb`, then run `dbt build --target local`.

## Decisions worth knowing
- Payments are summed to one row per order **before** joining. Joining first counts an order once per payment, which showed 5,729 repeat customers instead of the correct 2,997.
- `customer_id` changes with every order, so customers are counted by `customer_unique_id`.
- Frequency is scored by rule, not quartile, because 97% of customers ordered once.
- Revenue is total payments for all orders, including canceled ones. `order_status` lets you exclude them.
- `assert_marts_match_raw` fails the build if mart totals differ from the raw files.
- The geolocation file is not loaded, because no model uses it.
