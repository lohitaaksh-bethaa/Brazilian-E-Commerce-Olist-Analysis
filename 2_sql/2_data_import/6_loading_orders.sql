/*LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS; */

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
@order_id,
@customer_id,
@order_status,
@purchase,
@approved,
@carrier,
@delivered,
@estimated
)
SET
order_id = TRIM(@order_id),
customer_id = TRIM(@customer_id),
order_status = TRIM(@order_status),
order_purchase_timestamp = STR_TO_DATE(NULLIF(TRIM(@purchase),''),'%d-%m-%Y %H:%i'),
order_approved_at = STR_TO_DATE(NULLIF(TRIM(@approved),''),'%d-%m-%Y %H:%i'),
order_delivered_carrier_date = STR_TO_DATE(NULLIF(TRIM(@carrier),''),'%d-%m-%Y %H:%i'),
order_delivered_customer_date = STR_TO_DATE(NULLIF(TRIM(@delivered),''),'%d-%m-%Y %H:%i'),
order_estimated_delivery_date = STR_TO_DATE(NULLIF(TRIM(@estimated),''),'%d-%m-%Y %H:%i');