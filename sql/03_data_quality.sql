USE OlistDB;
GO

-- 1) Order status distribution
SELECT order_status, COUNT(*) AS orders_count
FROM orders
GROUP BY order_status
ORDER BY orders_count DESC;

-- 2) Delivered orders with no delivery date
SELECT COUNT(*) AS delivered_without_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 3) Orders with more than one review
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS t;

-- 4) Delivered orders with no review
SELECT COUNT(*) AS delivered_without_review
FROM orders AS o
WHERE o.order_status = 'delivered'
  AND NOT EXISTS (SELECT 1 FROM order_reviews AS r WHERE r.order_id = o.order_id);

-- 5) Orders per month
SELECT FORMAT(order_purchase_timestamp, 'yyyy-MM') AS order_month,
       COUNT(*) AS orders_count
FROM orders
GROUP BY FORMAT(order_purchase_timestamp, 'yyyy-MM')
ORDER BY order_month;