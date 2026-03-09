SELECT 
c.customer_unique_id,
MAX(o.order_purchase_timestamp) AS last_purchase,
DATEDIFF(
(SELECT MAX(order_purchase_timestamp) FROM orders),
MAX(o.order_purchase_timestamp)
) AS recency,
COUNT(o.order_id) AS frequency,
ROUND(SUM(p.payment_value),2) AS monetary
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_payments p
ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
LIMIT 20;