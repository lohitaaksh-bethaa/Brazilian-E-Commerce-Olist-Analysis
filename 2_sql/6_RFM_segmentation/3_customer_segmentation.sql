WITH payments_per_order AS (
-- One row per order first, so split payments don't count an order twice.
SELECT order_id, SUM(payment_value) AS payment_value
FROM order_payments
GROUP BY order_id
),

rfm_base AS (
SELECT 
c.customer_unique_id,
DATEDIFF(
(SELECT MAX(order_purchase_timestamp) FROM orders),
MAX(o.order_purchase_timestamp)
) AS recency,
COUNT(o.order_id) AS frequency,
COALESCE(SUM(p.payment_value),0) AS monetary
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments_per_order p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
),

rfm AS (
SELECT *,
NTILE(4) OVER (ORDER BY recency DESC) AS r_score,
-- 97% of customers ordered once, so quartiles would split them at random.
CASE WHEN frequency >= 3 THEN 4 WHEN frequency = 2 THEN 3 ELSE 1 END AS f_score,
NTILE(4) OVER (ORDER BY monetary) AS m_score
FROM rfm_base
)

SELECT *,
CASE
	WHEN r_score = 4 AND f_score = 4 THEN 'Champions'
	WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
	WHEN r_score >= 3 THEN 'Recent One-Time'
	WHEN f_score >= 3 THEN 'Lapsed Repeat'
	ELSE 'Lapsed One-Time'
END AS customer_segment
FROM rfm
LIMIT 5;
