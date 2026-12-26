USE OlistDB;
GO

CREATE OR ALTER VIEW vw_delivery_reviews AS
WITH latest_review AS (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp DESC) AS rn
    FROM order_reviews
)
SELECT o.order_id,
       o.order_purchase_timestamp,
       DATEDIFF(DAY, o.order_estimated_delivery_date,
                     o.order_delivered_customer_date) AS delay_days,
       r.review_score
FROM orders AS o
LEFT JOIN latest_review AS r
       ON r.order_id = o.order_id AND r.rn = 1
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
GO

SELECT CASE WHEN delay_days > 0 THEN 'Late' ELSE 'On time' END AS delivery_status,
       COUNT(*) AS orders_count,
       CAST(AVG(review_score * 1.0) AS DECIMAL(3,2)) AS avg_score
FROM vw_delivery_reviews
GROUP BY CASE WHEN delay_days > 0 THEN 'Late' ELSE 'On time' END;