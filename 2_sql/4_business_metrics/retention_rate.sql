SELECT 
ROUND(
SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) 
/ COUNT(*) * 100,2) AS retention_rate
FROM (
SELECT 
c.customer_unique_id,
COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
) t;