-- Headline numbers for delivered orders.
SELECT COUNT(*)                                        AS orders,
       SUM(item_value)                                 AS item_value,
       AVG(item_value)                                 AS avg_order_value,
       AVG(is_late::INT)                               AS late_rate,
       AVG(review_score)                               AS avg_review,
       AVG(low_review::INT)                            AS low_review_rate,
       MIN(purchased_at)::DATE                         AS first_order,
       MAX(purchased_at)::DATE                         AS last_order
FROM order_facts;
