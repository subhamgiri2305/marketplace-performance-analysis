-- Sellers with at least 50 orders who most often miss the handover deadline.
SELECT seller_id,
       COUNT(*)                       AS orders,
       AVG(seller_handover_late::INT) AS missed_handover_rate,
       AVG(is_late::INT)              AS late_rate,
       AVG(low_review::INT)           AS low_review_rate
FROM order_facts
WHERE seller_count = 1 AND seller_handover_late IS NOT NULL
GROUP BY 1
HAVING COUNT(*) >= 50
ORDER BY missed_handover_rate DESC, orders DESC
LIMIT 15;
