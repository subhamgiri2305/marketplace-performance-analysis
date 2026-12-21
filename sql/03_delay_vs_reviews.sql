-- How do reviews change as an order gets later?
SELECT CASE WHEN days_late <= 0 THEN 'On time'
            WHEN days_late <= 3 THEN '1–3 days late'
            WHEN days_late <= 7 THEN '4–7 days late'
            ELSE '8+ days late' END AS delay,
       MIN(days_late)               AS sort_key,
       COUNT(*)                     AS orders,
       AVG(review_score)            AS avg_review,
       AVG(low_review::INT)         AS low_review_rate
FROM order_facts
WHERE review_score IS NOT NULL
GROUP BY 1
ORDER BY sort_key;
