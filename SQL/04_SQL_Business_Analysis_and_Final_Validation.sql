-- STAGE 4




-- SQL BUSINESS ANALYSIS



-- Understand order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM clean_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Calculate total product sales from delivered orders
SELECT
    COUNT(DISTINCT oi.order_id) AS total_delivered_orders,
    COUNT(*) AS total_order_items,
    SUM(oi.price) AS total_product_sales
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- Calculate total freight for delivered orders
SELECT
    COUNT(DISTINCT oi.order_id) AS total_delivered_orders,
    SUM(oi.freight_value) AS total_freight
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- Calculate payment amount for delivered orders
SELECT
    COUNT(DISTINCT p.order_id) AS total_delivered_orders,
    COUNT(*) AS total_payment_records,
    SUM(p.payment_value) AS total_payment_amount
FROM clean_order_payments p
INNER JOIN clean_orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered';



-- Product sales by order status
-- This helps us compare product sales across delivered, canceled, shipped, and other order statuses.
SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_product_sales
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY total_product_sales DESC;


-- Average order value (AOV) for delivered orders
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(order_total) AS total_sales,
    AVG(order_total) AS average_order_value
FROM (
    SELECT
        o.order_id,
        SUM(oi.price) AS order_total
    FROM clean_orders o
    INNER JOIN clean_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
) AS order_sales;



-- Average freight per delivered order
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(order_freight) AS total_freight,
    AVG(order_freight) AS average_freight_per_order
FROM (
    SELECT
        o.order_id,
        SUM(oi.freight_value) AS order_freight
    FROM clean_orders o
    INNER JOIN clean_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
) AS freight_sales;


-- Monthly delivered product sales (preliminary)
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS monthly_product_sales
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;



-- Yearly sales performance
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS yearly_product_sales,
    AVG(oi.price) AS average_item_price
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;


-- Quarterly sales performance
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    QUARTER(o.order_purchase_timestamp) AS sales_quarter,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS quarterly_product_sales
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    YEAR(o.order_purchase_timestamp),
    QUARTER(o.order_purchase_timestamp)
ORDER BY sales_year, sales_quarter;



-- MONTH OVER MONTH SALES GROWTH

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS total_sales
    FROM clean_orders o
    INNER JOIN clean_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
sales_comparison AS (
    SELECT
        sales_month,
        total_sales,
        LAG(total_sales) OVER (ORDER BY sales_month) AS previous_month_sales
    FROM monthly_sales
)
SELECT
    sales_month,
    total_sales,
    previous_month_sales,
    ROUND(
        (total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0) * 100,
        2
    ) AS growth_percentage
FROM sales_comparison
ORDER BY sales_month;


-- Top 5 months by product sales
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_product_sales
FROM clean_orders o
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY total_product_sales DESC
LIMIT 5;


-- Overall category performance
SELECT
    p.product_category_name,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.price) AS total_product_sales,
    AVG(oi.price) AS average_item_price
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
INNER JOIN clean_products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_product_sales DESC;



-- Top 10 product categories by sales
SELECT
    p.product_category_name,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_product_sales
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
INNER JOIN clean_products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_product_sales DESC
LIMIT 10;


-- Top 10 products by sales
SELECT
    oi.product_id,
    p.product_category_name,
    COUNT(*) AS units_sold,
    SUM(oi.price) AS total_product_sales,
    AVG(oi.price) AS average_item_price
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
INNER JOIN clean_products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY
    oi.product_id,
    p.product_category_name
ORDER BY total_product_sales DESC
LIMIT 10;


-- Freight cost by product category
SELECT
    p.product_category_name,
    COUNT(*) AS total_items_sold,
    SUM(oi.price) AS total_product_sales,
    SUM(oi.freight_value) AS total_freight,
    AVG(oi.freight_value) AS average_freight_per_item
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id
INNER JOIN clean_products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_freight DESC
LIMIT 10;


-- Overall delivered customer overview
SELECT
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(
        COUNT(DISTINCT o.order_id) /
        COUNT(DISTINCT c.customer_unique_id),
        2
    ) AS orders_per_customer
FROM clean_orders o
INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';


-- Delivered orders and sales by customer state
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_product_sales
FROM clean_orders o
INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_product_sales DESC;


-- Top 10 customers by product sales
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_product_sales
FROM clean_orders o
INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id
INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_product_sales DESC
LIMIT 10;



-- CUSTOMER PURCHASE FREQUENCY DISTRIBUTION

WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN total_orders = 1 THEN '1 order'
        WHEN total_orders = 2 THEN '2 orders'
        ELSE '3+ orders'
    END AS purchase_frequency,
    COUNT(*) AS total_customers
FROM customer_order_counts
GROUP BY
    CASE
        WHEN total_orders = 1 THEN '1 order'
        WHEN total_orders = 2 THEN '2 orders'
        ELSE '3+ orders'
    END
ORDER BY MIN(total_orders);



-- Overall repeat customer rate
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders = 1 THEN 1 ELSE 0 END) AS one_time_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS repeat_customer_percentage
FROM customer_orders;


-- REPEAT PURCHASE SALE CONTRIBUTION

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_sales AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_sales
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    INNER JOIN clean_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN co.total_orders = 1 THEN 'One-time customers'
        ELSE 'Repeat customers'
    END AS customer_type,
    COUNT(*) AS total_customers,
    SUM(cs.total_sales) AS total_product_sales,
    ROUND(AVG(cs.total_sales), 2) AS average_sales_per_customer
FROM customer_orders co
INNER JOIN customer_sales cs
    ON co.customer_unique_id = cs.customer_unique_id
GROUP BY
    CASE
        WHEN co.total_orders = 1 THEN 'One-time customers'
        ELSE 'Repeat customers'
    END;
    
    

-- DAYS BTWN CONSECUTIVE PURCHASE

WITH customer_purchase_dates AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        DATE(o.order_purchase_timestamp) AS purchase_date
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
purchase_gaps AS (
    SELECT
        customer_unique_id,
        purchase_date,
        LAG(purchase_date) OVER (
            PARTITION BY customer_unique_id
            ORDER BY purchase_date
        ) AS previous_purchase_date
    FROM customer_purchase_dates
)
SELECT
    COUNT(*) AS repeat_purchase_intervals,
    ROUND(AVG(DATEDIFF(
        purchase_date,
        previous_purchase_date
    )), 2) AS average_days_between_purchases,
    MIN(DATEDIFF(
        purchase_date,
        previous_purchase_date
    )) AS minimum_days,
    MAX(DATEDIFF(
        purchase_date,
        previous_purchase_date
    )) AS maximum_days
FROM purchase_gaps
WHERE previous_purchase_date IS NOT NULL;


-- MONTHLY FIRST TIME CUSTOMERS

WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    DATE_FORMAT(first_purchase_date, '%Y-%m') AS first_purchase_month,
    COUNT(*) AS new_customers
FROM customer_first_purchase
GROUP BY DATE_FORMAT(first_purchase_date, '%Y-%m')
ORDER BY first_purchase_month;



-- Payment method distribution
SELECT
    p.payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT p.order_id) AS total_orders,
    SUM(p.payment_value) AS total_payment_amount
FROM clean_order_payments p
INNER JOIN clean_orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment_amount DESC;


-- Payment method percentage contribution
SELECT
    payment_type,
    SUM(payment_value) AS total_payment_amount,
    ROUND(
        SUM(payment_value) * 100 /
        SUM(SUM(payment_value)) OVER (),
        2
    ) AS payment_percentage
FROM clean_order_payments p
INNER JOIN clean_orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY payment_type
ORDER BY total_payment_amount DESC;


-- Group installment payments
-- Instead of looking at every installment number separately, let's group them into meaningful categories.
SELECT
    CASE
        WHEN payment_installments = 1 THEN '1 installment'
        WHEN payment_installments BETWEEN 2 AND 3 THEN '2-3 installments'
        WHEN payment_installments BETWEEN 4 AND 6 THEN '4-6 installments'
        WHEN payment_installments BETWEEN 7 AND 12 THEN '7-12 installments'
        ELSE 'More than 12 installments'
    END AS installment_group,
    COUNT(*) AS total_payment_records,
    SUM(payment_value) AS total_payment_amount
FROM clean_order_payments p
INNER JOIN clean_orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY installment_group
ORDER BY MIN(payment_installments);


-- Average payment value by payment method
SELECT
    payment_type,
    COUNT(*) AS total_payment_records,
    ROUND(AVG(payment_value), 2) AS average_payment_value,
    ROUND(MIN(payment_value), 2) AS minimum_payment_value,
    ROUND(MAX(payment_value), 2) AS maximum_payment_value
FROM clean_order_payments p
INNER JOIN clean_orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY payment_type
ORDER BY average_payment_value DESC;



-- OVERALL DELIVERY PERFORMANCE

SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN order_delivered_customer_date IS NOT NULL
            THEN 1 ELSE 0
        END
    ) AS orders_with_delivery_date,

    SUM(
        CASE
            WHEN order_delivered_customer_date IS NULL
            THEN 1 ELSE 0
        END
    ) AS orders_missing_delivery_date,

    SUM(
        CASE
            WHEN order_delivered_carrier_date IS NULL
            THEN 1 ELSE 0
        END
    ) AS orders_missing_carrier_date,

    SUM(
        CASE
            WHEN order_approved_at IS NULL
            THEN 1 ELSE 0
        END
    ) AS orders_missing_approval_date

FROM clean_orders
WHERE order_status = 'delivered';


-- AVERAGE DELIVERY TIME 

SELECT
    COUNT(*) AS total_orders,

    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days,

    MIN(
        DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )
    ) AS minimum_delivery_days,

    MAX(
        DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )
    ) AS maximum_delivery_days

FROM clean_orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date >= order_purchase_timestamp;
  
  
-- ON TIME VS LATE DELIVERY

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On time or early'

        WHEN order_delivered_customer_date
             > order_estimated_delivery_date
        THEN 'Late delivery'
    END AS delivery_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage

FROM clean_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_delivered_customer_date >= order_purchase_timestamp

GROUP BY delivery_status;


-- AVG DELAY BY MONTH

SELECT
    DATE_FORMAT(
        order_purchase_timestamp,
        '%Y-%m'
    ) AS purchase_month,

    COUNT(*) AS late_orders,

    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_estimated_delivery_date
            )
        ), 2
    ) AS average_delay_days,

    MAX(
        DATEDIFF(
            order_delivered_customer_date,
            order_estimated_delivery_date
        )
    ) AS maximum_delay_days

FROM clean_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_delivered_customer_date > order_estimated_delivery_date
  AND order_delivered_customer_date >= order_purchase_timestamp

GROUP BY purchase_month
ORDER BY purchase_month;


-- DELIVERY PERFORMACE BY CUSTOMER STATE

SELECT
    c.customer_state,

    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date
                 <= o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date
                 > o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS late_orders,

    ROUND(
        SUM(
            CASE
                WHEN o.order_delivered_customer_date
                     > o.order_estimated_delivery_date
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage

FROM clean_orders o
INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp

GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;


-- Overall review score distribution
SELECT
    review_score,
    COUNT(*) AS total_reviews,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS review_percentage

FROM clean_order_reviews

WHERE review_score IS NOT NULL

GROUP BY review_score
ORDER BY review_score;


-- OVERALL CUSTOMER SATISFACTION KPI

SELECT
    COUNT(*) AS total_reviews,

    ROUND(
        AVG(review_score), 2
    ) AS average_review_score,

    SUM(
        CASE
            WHEN review_score >= 4 THEN 1
            ELSE 0
        END
    ) AS positive_reviews,

    SUM(
        CASE
            WHEN review_score = 3 THEN 1
            ELSE 0
        END
    ) AS neutral_reviews,

    SUM(
        CASE
            WHEN review_score <= 2 THEN 1
            ELSE 0
        END
    ) AS negative_reviews

FROM clean_order_reviews
WHERE review_score IS NOT NULL;


-- Review scores by order status
SELECT
    o.order_status,

    COUNT(r.review_row_id) AS total_reviews,

    ROUND(
        AVG(r.review_score), 2
    ) AS average_review_score

FROM clean_orders o

INNER JOIN clean_order_reviews r
    ON o.order_id = r.order_id

WHERE r.review_score IS NOT NULL

GROUP BY o.order_status
ORDER BY average_review_score;


-- AVG REVIEW SCORE BY DELIVERY PERFORMANCE

SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On time or early'

        WHEN o.order_delivered_customer_date
             > o.order_estimated_delivery_date
        THEN 'Late delivery'
    END AS delivery_status,

    COUNT(r.review_row_id) AS total_reviews,

    ROUND(
        AVG(r.review_score), 2
    ) AS average_review_score,

    SUM(
        CASE
            WHEN r.review_score <= 2 THEN 1
            ELSE 0
        END
    ) AS negative_reviews

FROM clean_orders o

INNER JOIN clean_order_reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp
  AND r.review_score IS NOT NULL

GROUP BY delivery_status;


-- REVIEW SCORE BY CUSTOMER STATE

SELECT
    c.customer_state,

    COUNT(r.review_row_id) AS total_reviews,

    ROUND(
        AVG(r.review_score), 2
    ) AS average_review_score,

    SUM(
        CASE
            WHEN r.review_score <= 2 THEN 1
            ELSE 0
        END
    ) AS negative_reviews,

    ROUND(
        SUM(
            CASE
                WHEN r.review_score <= 2 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(r.review_row_id),
        2
    ) AS negative_review_percentage

FROM clean_orders o

INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

INNER JOIN clean_order_reviews r
    ON o.order_id = r.order_id

WHERE r.review_score IS NOT NULL

GROUP BY c.customer_state
ORDER BY negative_review_percentage DESC;



-- OVERALL BUSINESS KPI SUMMARY

SELECT
    COUNT(DISTINCT o.order_id) AS total_delivered_orders,

    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

    ROUND(
        SUM(oi.price), 2
    ) AS total_product_sales,

    ROUND(
        SUM(oi.freight_value), 2
    ) AS total_freight,

    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value

FROM clean_orders o

INNER JOIN clean_order_items oi
    ON o.order_id = oi.order_id

INNER JOIN clean_customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered';



-- CUSTOMER RETENTION SUMMARY

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM clean_orders o
    INNER JOIN clean_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    SUM(
        CASE WHEN order_count = 1 THEN 1 ELSE 0 END
    ) AS one_time_customers,

    SUM(
        CASE WHEN order_count > 1 THEN 1 ELSE 0 END
    ) AS repeat_customers,

    ROUND(
        SUM(
            CASE WHEN order_count > 1 THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage

FROM customer_orders;



-- PRODUCT CATEGORY PERFORMANCE SUMMARY

SELECT
    p.product_category_name_english AS product_category,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(
        SUM(oi.price), 2
    ) AS total_product_sales,
    ROUND(
        SUM(oi.freight_value), 2
    ) AS total_freight
    
FROM clean_order_items oi
INNER JOIN clean_orders o
    ON oi.order_id = o.order_id

INNER JOIN clean_products p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'delivered'

GROUP BY p.product_category_name_english
ORDER BY total_product_sales DESC
LIMIT 10;


-- delivery and review kpi summary

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders_with_valid_delivery,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date
                 <= o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date
                 > o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS late_orders,

    ROUND(
        AVG(r.review_score), 2
    ) AS average_review_score

FROM clean_orders o

INNER JOIN clean_order_reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp
  AND r.review_score IS NOT NULL;
  
  
-- FINAL DATA INTEGRITY VALIDATION

SELECT
    'clean_orders' AS table_name,
    COUNT(*) AS total_rows
FROM clean_orders

UNION ALL

SELECT
    'clean_order_items',
    COUNT(*)
FROM clean_order_items

UNION ALL

SELECT
    'clean_order_payments',
    COUNT(*)
FROM clean_order_payments

UNION ALL

SELECT
    'clean_products',
    COUNT(*)
FROM clean_products

UNION ALL

SELECT
    'clean_customers',
    COUNT(*)
FROM clean_customers

UNION ALL

SELECT
    'clean_sellers',
    COUNT(*)
FROM clean_sellers

UNION ALL

SELECT
    'clean_order_reviews',
    COUNT(*)
FROM clean_order_reviews

UNION ALL

SELECT
    'clean_geolocation',
    COUNT(*)
FROM clean_geolocation

UNION ALL

SELECT
    'clean_category_translation',
    COUNT(*)
FROM clean_category_translation;


-- PRODUCT CATEGORY PERFORMACE

SELECT
    p.product_category_name AS product_category,

    COUNT(*) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(
        SUM(oi.price), 2
    ) AS total_product_sales,

    ROUND(
        SUM(oi.freight_value), 2
    ) AS total_freight

FROM clean_order_items oi

INNER JOIN clean_orders o
    ON oi.order_id = o.order_id

INNER JOIN clean_products p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'delivered'

GROUP BY p.product_category_name
ORDER BY total_product_sales DESC
LIMIT 10;



-- CORECTED CODE

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date
                 <= o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS on_time_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date
                 > o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_orders,

    COUNT(r.review_row_id) AS total_review_records,

    ROUND(
        AVG(r.review_score), 2
    ) AS average_review_score

FROM clean_orders o

INNER JOIN clean_order_reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp
  AND r.review_score IS NOT NULL;
  
  
  
  
  
  
  -- PAUSE 
  
  



DESCRIBE clean_orders;

DESCRIBE clean_order_items;

DESCRIBE clean_order_payments;

DESCRIBE clean_products;


DESCRIBE clean_customers;

DESCRIBE clean_sellers;

DESCRIBE clean_order_reviews;

DESCRIBE clean_geolocation;

DESCRIBE clean_category_translation;


  