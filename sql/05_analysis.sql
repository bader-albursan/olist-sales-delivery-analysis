USE OlistDB;
GO

-- Q1: Does a longer delay mean a lower score?
SELECT b.delay_bucket,
       COUNT(*) AS orders_count,
       CAST(AVG(v.review_score * 1.0) AS DECIMAL(3,2)) AS avg_score,
       CAST(100.0 * SUM(CASE WHEN v.review_score <= 2 THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,1)) AS low_score_pct
FROM vw_delivery_reviews AS v
CROSS APPLY (VALUES (
    CASE WHEN v.delay_days <= 0  THEN '0) On time'
         WHEN v.delay_days <= 3  THEN '1) 1-3 days'
         WHEN v.delay_days <= 7  THEN '2) 4-7 days'
         WHEN v.delay_days <= 14 THEN '3) 8-14 days'
         ELSE '4) 15+ days'
    END)) AS b(delay_bucket)
WHERE v.review_score IS NOT NULL
GROUP BY b.delay_bucket
ORDER BY b.delay_bucket;

-- Q2: Which states suffer most from late delivery?
SELECT c.customer_state,
       COUNT(*) AS orders_count,
       CAST(100.0 * SUM(CASE WHEN v.delay_days > 0 THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,1)) AS late_pct,
       CAST(AVG(v.review_score * 1.0) AS DECIMAL(3,2)) AS avg_score,
       RANK() OVER (ORDER BY SUM(CASE WHEN v.delay_days > 0 THEN 1.0 ELSE 0 END)
                             / COUNT(*) DESC) AS late_rank
FROM vw_delivery_reviews AS v
JOIN orders    AS o ON o.order_id = v.order_id
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY late_rank;

-- Q3: How did the late rate change month by month?
WITH monthly AS (
    SELECT DATEFROMPARTS(YEAR(order_purchase_timestamp),
                         MONTH(order_purchase_timestamp), 1) AS order_month,
           COUNT(*) AS orders_count,
           CAST(100.0 * SUM(CASE WHEN delay_days > 0 THEN 1 ELSE 0 END)
                / COUNT(*) AS DECIMAL(5,1)) AS late_pct,
           CAST(AVG(review_score * 1.0) AS DECIMAL(3,2)) AS avg_score
    FROM vw_delivery_reviews
    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp <  '2018-09-01'
    GROUP BY DATEFROMPARTS(YEAR(order_purchase_timestamp),
                           MONTH(order_purchase_timestamp), 1)
)
SELECT *,
       late_pct - LAG(late_pct) OVER (ORDER BY order_month) AS late_pct_change
FROM monthly
ORDER BY order_month;

-- Q4: Where is the time lost: seller or carrier?
SELECT CASE WHEN v.delay_days > 0 THEN 'Late' ELSE 'On time' END AS delivery_status,
       CAST(AVG(DATEDIFF(HOUR, o.order_approved_at,
                o.order_delivered_carrier_date) / 24.0) AS DECIMAL(5,1)) AS seller_days,
       CAST(AVG(DATEDIFF(HOUR, o.order_delivered_carrier_date,
                o.order_delivered_customer_date) / 24.0) AS DECIMAL(5,1)) AS carrier_days
FROM vw_delivery_reviews AS v
JOIN orders AS o ON o.order_id = v.order_id
GROUP BY CASE WHEN v.delay_days > 0 THEN 'Late' ELSE 'On time' END;

-- Q5: Which product categories have the most late orders?
WITH order_category AS (
    SELECT DISTINCT i.order_id,
           COALESCE(t.product_category_name_english, N'unknown') AS category
    FROM order_items AS i
    JOIN products AS p ON p.product_id = i.product_id
    LEFT JOIN category_translation AS t
           ON t.product_category_name = p.product_category_name
)
SELECT TOP (10) c.category,
       COUNT(*) AS orders_count,
       CAST(100.0 * SUM(CASE WHEN v.delay_days > 0 THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,1)) AS late_pct,
       CAST(AVG(v.review_score * 1.0) AS DECIMAL(3,2)) AS avg_score
FROM order_category AS c
JOIN vw_delivery_reviews AS v ON v.order_id = c.order_id
GROUP BY c.category
HAVING COUNT(*) >= 1000
ORDER BY late_pct DESC;