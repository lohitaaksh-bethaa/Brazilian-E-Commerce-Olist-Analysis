WITH payments_per_order AS (
-- One row per order first, so split payments don't count an order twice.
SELECT order_id, SUM(payment_value) AS payment_value
FROM order_payments
GROUP BY order_id
)

SELECT 
c.customer_unique_id,
MAX(o.order_purchase_timestamp) AS last_purchase,
DATEDIFF(
(SELECT MAX(order_purchase_timestamp) FROM orders),
MAX(o.order_purchase_timestamp)
) AS recency,
COUNT(o.order_id) AS frequency,
ROUND(COALESCE(SUM(p.payment_value),0),2) AS monetary
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments_per_order p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
LIMIT 20;
