-- Monthly results by customer state. Feeds the dashboard filter.
-- Counts and sums, not averages, so months and states can be added up correctly.
SELECT customer_state,
       STRFTIME(purchase_month, '%Y-%m')   AS month,
       COUNT(*)                            AS orders,
       SUM(item_value)                     AS item_value,
       SUM(is_late::INT)                   AS late_orders,
       COUNT(review_score)                 AS reviewed,
       COALESCE(SUM(low_review::INT), 0)   AS low_reviews,
       SUM(delivery_days)                  AS delivery_days
FROM order_facts
WHERE purchase_month >= DATE '2017-01-01'
GROUP BY 1, 2
ORDER BY 1, 2;
