/*SELECT COUNT(*) AS total_orders
FROM orders;
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT COUNT(*) AS total_items
FROM order_items;*/
SELECT ROUND(SUM(payment_value),2) AS total_revenue
FROM order_payments;