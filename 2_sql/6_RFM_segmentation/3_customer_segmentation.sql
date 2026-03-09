WITH rfm AS (
SELECT 
customer_unique_id,
recency,
frequency,
monetary,
NTILE(4) OVER (ORDER BY recency DESC) AS r_score,
NTILE(4) OVER (ORDER BY frequency) AS f_score,
NTILE(4) OVER (ORDER BY monetary) AS m_score
FROM (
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
) t
)

SELECT *,
CASE
	WHEN r_score = 4 AND f_score = 4 THEN 'Champions'
	WHEN r_score >=3 AND f_score >=3 THEN 'Loyal Customers'
	WHEN r_score >=3 AND f_score <=2 THEN 'Potential Loyalists'
	WHEN r_score =1 AND f_score >=3 THEN 'At Risk'
ELSE 'Other'
END AS customer_segment
FROM rfm
LIMIT 5;