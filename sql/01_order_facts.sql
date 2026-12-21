-- One row per delivered order, with everything later queries need.
-- Items and reviews are grouped to order level first, so joins cannot duplicate orders.
CREATE OR REPLACE TABLE order_facts AS
WITH order_items AS (
    SELECT order_id,
           SUM(price)                AS item_value,
           SUM(freight_value)        AS freight,
           COUNT(DISTINCT seller_id) AS seller_count,
           MIN(seller_id)            AS seller_id,
           MIN(shipping_limit_date)  AS handover_deadline
    FROM items
    GROUP BY order_id
),
order_reviews AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
)
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       o.order_purchase_timestamp                             AS purchased_at,
       DATE_TRUNC('month', o.order_purchase_timestamp)        AS purchase_month,
       i.item_value,
       i.freight,
       i.seller_count,
       i.seller_id,
       r.review_score,
       r.review_score <= 2                                    AS low_review,
       DATE_DIFF('day', o.order_purchase_timestamp::DATE, o.order_delivered_customer_date::DATE)      AS delivery_days,
       DATE_DIFF('day', o.order_estimated_delivery_date::DATE, o.order_delivered_customer_date::DATE) AS days_late,
       o.order_delivered_customer_date::DATE > o.order_estimated_delivery_date::DATE                  AS is_late,
       o.order_delivered_carrier_date > i.handover_deadline   AS seller_handover_late
FROM orders o
JOIN order_items i USING (order_id)
JOIN customers c USING (customer_id)
LEFT JOIN order_reviews r USING (order_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
