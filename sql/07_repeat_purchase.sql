-- Do customers come back within 180 days, and does a late first order change that?
-- Only first orders with a full 180 days of data after them are counted.
WITH sequenced AS (
    SELECT customer_unique_id, purchased_at, is_late,
           ROW_NUMBER()       OVER w AS order_number,
           LEAD(purchased_at) OVER w AS next_order_at
    FROM order_facts
    WINDOW w AS (PARTITION BY customer_unique_id ORDER BY purchased_at, order_id)
),
cutoff AS (SELECT MAX(purchased_at) - INTERVAL 180 DAY AS last_full_day FROM order_facts)
SELECT CASE WHEN is_late THEN 'First order late' ELSE 'First order on time' END AS first_order,
       COUNT(*)                                                                 AS customers,
       COUNT(*) FILTER (WHERE next_order_at <= purchased_at + INTERVAL 180 DAY) AS returned,
       returned / customers                                                     AS repeat_rate
FROM sequenced, cutoff
WHERE order_number = 1 AND purchased_at <= last_full_day
GROUP BY 1
ORDER BY 1 DESC;
