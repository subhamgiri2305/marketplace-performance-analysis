-- How much of sales value comes from the largest sellers?
WITH seller_sales AS (
    SELECT i.seller_id, SUM(i.price) AS sales
    FROM items i
    JOIN order_facts USING (order_id)
    GROUP BY 1
),
ranked AS (
    SELECT sales,
           ROW_NUMBER() OVER (ORDER BY sales DESC, seller_id) AS seller_rank,
           COUNT(*)     OVER ()                               AS sellers,
           SUM(sales)   OVER ()                               AS total_sales
    FROM seller_sales
)
SELECT ANY_VALUE(sellers)                                                        AS sellers,
       SUM(sales) FILTER (WHERE seller_rank <= 0.10 * sellers) / ANY_VALUE(total_sales) AS top_10pct_share,
       SUM(sales) FILTER (WHERE seller_rank <= 0.20 * sellers) / ANY_VALUE(total_sales) AS top_20pct_share
FROM ranked;
