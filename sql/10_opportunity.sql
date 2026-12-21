-- Size of the prize: if late orders were reviewed like on-time orders in the same state,
-- how many low reviews would disappear? An association, so treat it as an upper estimate.
WITH by_state AS (
    SELECT customer_state,
           COUNT(*)             FILTER (WHERE is_late)     AS late_reviewed,
           SUM(low_review::INT) FILTER (WHERE is_late)     AS late_low,
           AVG(low_review::INT) FILTER (WHERE NOT is_late) AS on_time_low_rate,
           SUM(low_review::INT)                            AS all_low
    FROM order_facts
    WHERE review_score IS NOT NULL
    GROUP BY 1
)
SELECT SUM(all_low)                                              AS low_reviews,
       SUM(late_low)                                             AS low_reviews_on_late_orders,
       SUM(late_low - late_reviewed * on_time_low_rate)          AS avoidable_low_reviews,
       avoidable_low_reviews / SUM(all_low)                      AS avoidable_share
FROM by_state;
