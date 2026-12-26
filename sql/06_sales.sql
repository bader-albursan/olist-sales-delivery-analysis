USE OlistDB;
GO

-- Q6: Monthly revenue, month-over-month growth, running total
WITH monthly AS (
    SELECT DATEFROMPARTS(YEAR(o.order_purchase_timestamp),
                         MONTH(o.order_purchase_timestamp), 1) AS order_month,
           SUM(i.price) AS revenue
    FROM orders AS o
    JOIN order_items AS i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY DATEFROMPARTS(YEAR(o.order_purchase_timestamp),
                           MONTH(o.order_purchase_timestamp), 1)
)
SELECT order_month, revenue,
       CAST(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
            / LAG(revenue) OVER (ORDER BY order_month) AS DECIMAL(8,1)) AS mom_growth_pct,
       SUM(revenue) OVER (ORDER BY order_month) AS running_total
FROM monthly
ORDER BY order_month;

-- Q7: Top 10 categories by revenue and their share
SELECT TOP (10)
       COALESCE(t.product_category_name_english, N'unknown') AS category,
       SUM(i.price) AS revenue,
       CAST(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER () AS DECIMAL(5,1)) AS revenue_share_pct
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.order_id
JOIN products    AS p ON p.product_id = i.product_id
LEFT JOIN category_translation AS t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(t.product_category_name_english, N'unknown')
ORDER BY revenue DESC;

-- Q8: Sellers with the most late orders
WITH seller_orders AS (
    SELECT DISTINCT order_id, seller_id
    FROM order_items
)
SELECT TOP (10) s.seller_id, s.seller_state,
       COUNT(*) AS orders_count,
       SUM(CASE WHEN v.delay_days > 0 THEN 1 ELSE 0 END) AS late_orders,
       CAST(100.0 * SUM(CASE WHEN v.delay_days > 0 THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,1)) AS late_pct,
       CAST(AVG(v.review_score * 1.0) AS DECIMAL(3,2)) AS avg_score
FROM seller_orders AS so
JOIN vw_delivery_reviews AS v ON v.order_id = so.order_id
JOIN sellers AS s ON s.seller_id = so.seller_id
GROUP BY s.seller_id, s.seller_state
HAVING COUNT(*) >= 50
ORDER BY late_orders DESC;

-- Q9: Payment methods
SELECT p.payment_type,
       COUNT(DISTINCT p.order_id) AS orders_count,
       SUM(p.payment_value) AS total_paid,
       CAST(AVG(p.payment_installments * 1.0) AS DECIMAL(4,1)) AS avg_installments
FROM order_payments AS p
JOIN orders AS o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_paid DESC;

-- Q10: How many customers came back?
WITH customer_orders AS (
    SELECT c.customer_unique_id, COUNT(*) AS orders_count
    FROM orders AS o
    JOIN customers AS c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN orders_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       CAST(100.0 * SUM(CASE WHEN orders_count > 1 THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,1)) AS repeat_pct
FROM customer_orders;