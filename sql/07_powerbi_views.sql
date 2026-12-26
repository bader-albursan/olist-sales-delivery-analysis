USE OlistDB;
GO
CREATE OR ALTER VIEW vw_fact_orders AS
SELECT v.order_id,
       o.customer_id,
       CAST(v.order_purchase_timestamp AS DATE) AS order_date,
       v.delay_days,
       CASE WHEN v.delay_days > 0 THEN 'Late' ELSE 'On time' END AS delivery_status,
       CASE WHEN v.delay_days <= 0  THEN '0) On time'
            WHEN v.delay_days <= 3  THEN '1) 1-3 days'
            WHEN v.delay_days <= 7  THEN '2) 4-7 days'
            WHEN v.delay_days <= 14 THEN '3) 8-14 days'
            ELSE '4) 15+ days' END AS delay_bucket,
       v.review_score,
       DATEDIFF(HOUR, o.order_approved_at, o.order_delivered_carrier_date) / 24.0 AS seller_days,
       DATEDIFF(HOUR, o.order_delivered_carrier_date, o.order_delivered_customer_date) / 24.0 AS carrier_days
FROM vw_delivery_reviews AS v
JOIN orders AS o ON o.order_id = v.order_id;
GO
CREATE OR ALTER VIEW vw_fact_items AS
SELECT i.order_id, i.order_item_id, i.product_id, i.seller_id, o.customer_id,
       CAST(o.order_purchase_timestamp AS DATE) AS order_date,
       i.price, i.freight_value
FROM order_items AS i
JOIN orders AS o ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';
GO
CREATE OR ALTER VIEW vw_dim_customer AS
SELECT customer_id, customer_unique_id, customer_city, customer_state
FROM customers;
GO
CREATE OR ALTER VIEW vw_dim_product AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english, N'unknown') AS category
FROM products AS p
LEFT JOIN category_translation AS t
       ON t.product_category_name = p.product_category_name;
GO
CREATE OR ALTER VIEW vw_dim_seller AS
SELECT seller_id, seller_city, seller_state
FROM sellers;
GO
SELECT 'fact_orders' AS view_name, COUNT(*) AS row_count FROM vw_fact_orders
UNION ALL SELECT 'fact_items', COUNT(*) FROM vw_fact_items
UNION ALL SELECT 'dim_customer', COUNT(*) FROM vw_dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM vw_dim_product
UNION ALL SELECT 'dim_seller', COUNT(*) FROM vw_dim_seller;