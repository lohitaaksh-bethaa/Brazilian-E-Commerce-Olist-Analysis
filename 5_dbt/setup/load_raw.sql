-- Run once in Snowflake as plain SQL. Reads the CSV files from this public GitHub repo.
use role accountadmin;
use warehouse learn_wh;
create database if not exists olist_db;
create schema if not exists olist_db.raw;

create or replace api integration olist_github
  api_provider = git_https_api
  api_allowed_prefixes = ('https://github.com/lohitaaksh-bethaa')
  enabled = true;
create or replace git repository olist_db.raw.olist_repo
  api_integration = olist_github
  origin = 'https://github.com/lohitaaksh-bethaa/Brazilian-E-Commerce-Olist-Analysis.git';

create or replace file format olist_db.raw.csv_text
  type = csv skip_header = 1 field_optionally_enclosed_by = '"' encoding = 'UTF8';
create or replace stage olist_db.raw.csv_files file_format = olist_db.raw.csv_text;
copy files into @olist_db.raw.csv_files
  from @olist_db.raw.olist_repo/branches/main/1_Data/
  pattern = '.*[.]csv';

-- Everything loads as text. Cleaning happens in the dbt staging models.
create or replace table olist_db.raw.orders (order_id varchar, customer_id varchar, order_status varchar, order_purchase_timestamp varchar, order_approved_at varchar, order_delivered_carrier_date varchar, order_delivered_customer_date varchar, order_estimated_delivery_date varchar);
create or replace table olist_db.raw.order_items (order_id varchar, order_item_id varchar, product_id varchar, seller_id varchar, shipping_limit_date varchar, price varchar, freight_value varchar);
create or replace table olist_db.raw.order_payments (order_id varchar, payment_sequential varchar, payment_type varchar, payment_installments varchar, payment_value varchar);
create or replace table olist_db.raw.order_reviews (review_id varchar, order_id varchar, review_score varchar, review_comment_title varchar, review_comment_message varchar, review_creation_date varchar, review_answer_timestamp varchar);
create or replace table olist_db.raw.customers (customer_id varchar, customer_unique_id varchar, customer_zip_code_prefix varchar, customer_city varchar, customer_state varchar);
create or replace table olist_db.raw.products (product_id varchar, product_category_name varchar, product_name_lenght varchar, product_description_lenght varchar, product_photos_qty varchar, product_weight_g varchar, product_length_cm varchar, product_height_cm varchar, product_width_cm varchar);
create or replace table olist_db.raw.sellers (seller_id varchar, seller_zip_code_prefix varchar, seller_city varchar, seller_state varchar);
create or replace table olist_db.raw.category_translation (product_category_name varchar, product_category_name_english varchar);

copy into olist_db.raw.orders from @olist_db.raw.csv_files pattern = '.*olist_orders_dataset[.]csv';
copy into olist_db.raw.order_items from @olist_db.raw.csv_files pattern = '.*olist_order_items_dataset[.]csv';
copy into olist_db.raw.order_payments from @olist_db.raw.csv_files pattern = '.*olist_order_payments_dataset[.]csv';
copy into olist_db.raw.order_reviews from @olist_db.raw.csv_files pattern = '.*olist_order_reviews_dataset[.]csv';
copy into olist_db.raw.customers from @olist_db.raw.csv_files pattern = '.*olist_customers_dataset[.]csv';
copy into olist_db.raw.products from @olist_db.raw.csv_files pattern = '.*olist_products_dataset[.]csv';
copy into olist_db.raw.sellers from @olist_db.raw.csv_files pattern = '.*olist_sellers_dataset[.]csv';
copy into olist_db.raw.category_translation from @olist_db.raw.csv_files pattern = '.*product_category_name_translation[.]csv';

-- Expected: 99441, 112650, 103886, 99224, 99441, 32951, 3095, 71
select 'orders' as table_name, count(*) as row_count from olist_db.raw.orders
union all select 'order_items', count(*) from olist_db.raw.order_items
union all select 'order_payments', count(*) from olist_db.raw.order_payments
union all select 'order_reviews', count(*) from olist_db.raw.order_reviews
union all select 'customers', count(*) from olist_db.raw.customers
union all select 'products', count(*) from olist_db.raw.products
union all select 'sellers', count(*) from olist_db.raw.sellers
union all select 'category_translation', count(*) from olist_db.raw.category_translation;
