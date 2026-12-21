-- For late orders: did the seller miss the handover deadline, or did the delay start later?
-- Single-seller orders only, because a delay cannot be assigned to one seller otherwise.
SELECT CASE WHEN seller_handover_late THEN 'Seller handed over late'
            ELSE 'Seller handed over on time' END           AS source,
       COUNT(*)                                             AS late_orders,
       COUNT(*) / SUM(COUNT(*)) OVER ()                     AS share,
       AVG(low_review::INT)                                 AS low_review_rate
FROM order_facts
WHERE is_late AND seller_count = 1 AND seller_handover_late IS NOT NULL
GROUP BY 1
ORDER BY late_orders DESC;
