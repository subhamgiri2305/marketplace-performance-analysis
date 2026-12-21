-- Low reviews by product category, for ON-TIME orders only.
-- This shows product problems that faster delivery would not fix.
SELECT REPLACE(n.product_category_name_english, '_', ' ') AS category,
       COUNT(DISTINCT f.order_id)                         AS orders,
       AVG(f.low_review::INT)                             AS low_review_rate
FROM (SELECT DISTINCT order_id, product_id FROM items) i
JOIN order_facts f USING (order_id)
JOIN products p USING (product_id)
JOIN category_names n USING (product_category_name)
WHERE NOT f.is_late
GROUP BY 1
HAVING COUNT(DISTINCT f.order_id) >= 1000
ORDER BY low_review_rate DESC
LIMIT 10;
