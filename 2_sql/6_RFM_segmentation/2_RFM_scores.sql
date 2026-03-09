WITH rfm_base AS (
SELECT 
c.customer_unique_id,

DATEDIFF(
(SELECT MAX(order_purchase_timestamp) FROM orders),
MAX(o.order_purchase_timestamp)
) AS recency,

COUNT(o.order_id) AS frequency,
SUM(p.payment_value) AS monetary

FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_payments p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
)

SELECT *,
NTILE(4) OVER (ORDER BY recency DESC) AS r_score,
NTILE(4) OVER (ORDER BY frequency) AS f_score,
NTILE(4) OVER (ORDER BY monetary) AS m_score
FROM rfm_base
LIMIT 10;