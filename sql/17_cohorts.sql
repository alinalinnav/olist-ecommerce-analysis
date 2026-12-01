WITH delivered AS (
    SELECT c.customer_unique_id,
           strftime('%Y-%m', o.order_purchase_timestamp) AS month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
cohorts AS (
    SELECT customer_unique_id,
           month,
           MIN(month) OVER (
               PARTITION BY customer_unique_id
           ) AS cohort
    FROM delivered
)
SELECT cohort,
       (CAST(substr(month, 1, 4) AS INTEGER) -
        CAST(substr(cohort, 1, 4) AS INTEGER)) * 12
       + CAST(substr(month, 6, 2) AS INTEGER)
       - CAST(substr(cohort, 6, 2) AS INTEGER) AS month_offset,
       COUNT(DISTINCT customer_unique_id) AS customers
FROM cohorts
GROUP BY cohort, month_offset
ORDER BY cohort, month_offset;