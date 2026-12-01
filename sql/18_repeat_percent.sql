WITH ranked AS (
    SELECT c.customer_unique_id,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS rn,
        COUNT(*) OVER (PARTITION BY c.customer_unique_id) AS total_orders
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 'late' ELSE 'on_time' END AS first_order_delivery,
            COUNT(*) AS customers,
            ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_pct
FROM ranked
WHERE rn = 1
AND order_purchase_timestamp < '2018-01-01'
GROUP BY first_order_delivery