SELECT 
customer_type,
COUNT(*) AS customer_count
FROM
(
    SELECT 
    c.customer_unique_id,
    CASE 
        WHEN COUNT(o.order_id) = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type
    FROM customers c
    JOIN orders o
    ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) t
GROUP BY customer_type;