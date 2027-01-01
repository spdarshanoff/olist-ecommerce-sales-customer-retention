-- STAGE - 2


SELECT                                          -- CUSTOMERS WITH ORDERS
    COUNT(*) AS unmatched_orders
FROM stg_orders o
LEFT JOIN stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


SELECT
    o.order_id,
    o.customer_id,
    o.order_status
FROM stg_orders o
LEFT JOIN stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
LIMIT 20;


SELECT                                           -- ORDER ITEMS WITH ORDERS
    COUNT(*) AS unmatched_order_items
FROM stg_order_items oi
LEFT JOIN stg_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price
FROM stg_order_items oi
LEFT JOIN stg_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL
LIMIT 20;


SELECT                                 -- ORDER ITEMS WITH PRODUCTS
    COUNT(*) AS unmatched_products
FROM stg_order_items oi
LEFT JOIN stg_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price
FROM stg_order_items oi
LEFT JOIN stg_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL
LIMIT 20;

 
SELECT                                 -- ORDER ITEMS WITH SELLERS
    COUNT(*) AS unmatched_sellers
FROM stg_order_items oi
LEFT JOIN stg_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price
FROM stg_order_items oi
LEFT JOIN stg_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL
LIMIT 20;


SELECT                                -- ORDER PAYMENTS WITH ORDERS
    COUNT(*) AS unmatched_payments
FROM stg_order_payments p
LEFT JOIN stg_orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT
    p.order_id,
    p.payment_sequential,
    p.payment_type,
    p.payment_installments,
    p.payment_value
FROM stg_order_payments p
LEFT JOIN stg_orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL
LIMIT 20;


SELECT                                   -- ORDER REVIEWS WITH ORDERS
    COUNT(*) AS unmatched_reviews
FROM stg_order_reviews_fixed r
LEFT JOIN stg_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT
    r.review_id,
    r.order_id,
    r.review_score,
    r.review_comment_title,
    r.review_creation_date
FROM stg_order_reviews_fixed r
LEFT JOIN stg_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL
LIMIT 20;


SELECT                                        -- PRODUCT VS CATEGORY TRANSLATION
    COUNT(*) AS products_without_translation
FROM stg_products p
LEFT JOIN stg_category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND TRIM(p.product_category_name) <> ''
  AND ct.product_category_name IS NULL;
  
  SELECT DISTINCT
    p.product_category_name
FROM stg_products p
LEFT JOIN stg_category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND TRIM(p.product_category_name) <> ''
  AND ct.product_category_name IS NULL;
  
SELECT
    product_category_name,
    COUNT(*) AS total_products
FROM stg_products
WHERE product_category_name IN (
    'pc_gamer',
    'portateis_cozinha_e_preparadores_de_alimentos'
)
GROUP BY product_category_name
ORDER BY total_products DESC;


SELECT                     -- TO CHECK PRODUCT WITH MISSING CATEGORY
    COUNT(*) AS products_with_missing_category
FROM stg_products
WHERE product_category_name IS NULL
   OR TRIM(product_category_name) = '';
   
SELECT                           -- DISPLAY AFFECTED PRODUCT
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM stg_products
WHERE product_category_name IS NULL
   OR TRIM(product_category_name) = ''
LIMIT 20;


SELECT                                   -- SEPERATE NULL VALUES WITH BLANK VALUES
    COUNT(*) AS total_missing_categories,

    SUM(
        product_category_name IS NULL
    ) AS null_categories,

    SUM(
        product_category_name IS NOT NULL
        AND TRIM(product_category_name) = ''
    ) AS blank_categories

FROM stg_products
WHERE product_category_name IS NULL
   OR TRIM(product_category_name) = '';


SELECT                              -- CHECKING IF 610 APPEARS IN ORDERS
    COUNT(DISTINCT p.product_id) AS products_with_missing_category,
    COUNT(DISTINCT oi.product_id) AS missing_category_products_sold,
    COUNT(*) AS total_order_item_records
FROM stg_products p
LEFT JOIN stg_order_items oi
    ON p.product_id = oi.product_id
WHERE p.product_category_name IS NULL
   OR TRIM(p.product_category_name) = '';
   


SELECT                                     -- Calculate the sales contribution of these products
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        SUM(CAST(price AS DECIMAL(12,2))),
        2
    ) AS total_product_revenue
FROM stg_order_items
WHERE product_id IN (
    SELECT product_id
    FROM stg_products
    WHERE product_category_name IS NULL
       OR TRIM(product_category_name) = ''
);



SELECT                    -- Check duplicate product IDs
    product_id,
    COUNT(*) AS duplicate_count
FROM stg_products
GROUP BY product_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


SELECT                              -- CHECK MISSING PRODUCT ID
    COUNT(*) AS total_products,
    SUM(product_id IS NULL) AS null_product_ids,
    SUM(
        product_id IS NOT NULL
        AND TRIM(product_id) = ''
    ) AS blank_product_ids
FROM stg_products;


SELECT                              -- DUPLICATE SELLER ID
    seller_id,
    COUNT(*) AS duplicate_count
FROM stg_sellers
GROUP BY seller_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

SELECT                          -- MISSING SELLER ID
    COUNT(*) AS total_sellers,
    SUM(seller_id IS NULL) AS null_seller_ids,
    SUM(
        seller_id IS NOT NULL
        AND TRIM(seller_id) = ''
    ) AS blank_seller_ids
FROM stg_sellers;


SELECT                   -- DUPLICATE CUSTOMER ID
    customer_id,
    COUNT(*) AS duplicate_count
FROM stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

SELECT                       -- MISSING CUSTOMER ID
    COUNT(*) AS total_customers,
    SUM(customer_id IS NULL) AS null_customer_ids,
    SUM(
        customer_id IS NOT NULL
        AND TRIM(customer_id) = ''
    ) AS blank_customer_ids
FROM stg_customers;

SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(*) - COUNT(DISTINCT customer_unique_id) AS repeated_customer_records
FROM stg_customers;


SELECT
    customer_unique_id,
    COUNT(*) AS customer_records
FROM stg_customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY customer_records DESC
LIMIT 10;



SELECT                                   -- Count one-time and repeat customer records
    CASE
        WHEN customer_count = 1 THEN 'One-time customer'
        ELSE 'Repeat customer'
    END AS customer_type,
    COUNT(*) AS number_of_customers
FROM (
    SELECT
        customer_unique_id,
        COUNT(*) AS customer_count
    FROM stg_customers
    GROUP BY customer_unique_id
) AS customer_summary
GROUP BY customer_type;


SELECT                                 -- Calculate the repeat customer percentage
    COUNT(*) AS total_unique_customers,
    SUM(customer_count > 1) AS repeat_customers,
    ROUND(
        SUM(customer_count > 1) * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM (
    SELECT
        customer_unique_id,
        COUNT(*) AS customer_count
    FROM stg_customers
    GROUP BY customer_unique_id
) AS customer_summary;



SELECT                               -- Check duplicate order IDs
    order_id,
    COUNT(*) AS duplicate_count
FROM stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


SELECT                              -- Check missing order IDs
    COUNT(*) AS total_orders,
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(
        order_id IS NOT NULL
        AND TRIM(order_id) = ''
    ) AS blank_order_ids
FROM stg_orders;



SELECT                        -- Check duplicate combinations
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM stg_order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


SELECT                                  -- Check missing order IDs and item IDs
    COUNT(*) AS total_order_items,
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(order_item_id IS NULL) AS null_item_ids,
    SUM(
        order_id IS NOT NULL
        AND TRIM(order_id) = ''
    ) AS blank_order_ids,
    SUM(
        order_item_id IS NOT NULL
        AND TRIM(order_item_id) = ''
    ) AS blank_item_ids
FROM stg_order_items;



SELECT                          -- Check duplicate payment combinations
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM stg_order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


SELECT                                   -- Check missing payment identifiers
    COUNT(*) AS total_payment_records,
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(payment_sequential IS NULL) AS null_payment_sequences,
    SUM(
        order_id IS NOT NULL
        AND TRIM(order_id) = ''
    ) AS blank_order_ids,
    SUM(
        payment_sequential IS NOT NULL
        AND TRIM(payment_sequential) = ''
    ) AS blank_payment_sequences
FROM stg_order_payments;


SELECT                             -- Check payment types
    payment_type,
    COUNT(*) AS total_records
FROM stg_order_payments
GROUP BY payment_type
ORDER BY total_records DESC;



SELECT                             -- Check duplicate review IDs
    review_id,
    COUNT(*) AS duplicate_count
FROM stg_order_reviews_fixed
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;



SELECT                               -- Check missing review identifiers
    COUNT(*) AS total_reviews,
    SUM(review_id IS NULL) AS null_review_ids,
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(
        review_id IS NOT NULL
        AND TRIM(review_id) = ''
    ) AS blank_review_ids,
    SUM(
        order_id IS NOT NULL
        AND TRIM(order_id) = ''
    ) AS blank_order_ids
FROM stg_order_reviews_fixed;


SELECT                          -- Understand review score distribution
    review_score,
    COUNT(*) AS total_reviews
FROM stg_order_reviews_fixed
GROUP BY review_score
ORDER BY review_score;




-- PAUSE





SELECT
    review_id,
    COUNT(*) AS records_for_review,
    COUNT(DISTINCT order_id) AS distinct_orders,
    GROUP_CONCAT(
        DISTINCT order_id
        ORDER BY order_id
        SEPARATOR ', '
    ) AS order_ids
FROM stg_order_reviews_fixed
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY records_for_review DESC
LIMIT 20;


SELECT
    COUNT(*) AS duplicated_review_ids,
    SUM(records_for_review) AS rows_in_duplicate_groups,
    SUM(CASE WHEN distinct_orders > 1 THEN 1 ELSE 0 END)
        AS ids_linked_to_multiple_orders,
    SUM(CASE WHEN distinct_orders = 1 THEN 1 ELSE 0 END)
        AS ids_linked_to_same_order_only
FROM (
    SELECT
        review_id,
        COUNT(*) AS records_for_review,
        COUNT(DISTINCT order_id) AS distinct_orders
    FROM stg_order_reviews_fixed
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicate_summary;


SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM stg_order_reviews_fixed
WHERE review_id = '08528f70f579f0c830189efc523d2182'
ORDER BY order_id;


SELECT
    order_id,
    COUNT(*) AS review_records,
    COUNT(DISTINCT review_id) AS distinct_review_ids
FROM stg_order_reviews_fixed
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY review_records DESC
LIMIT 20;


SELECT
    review_id,
    COUNT(*) AS records,
    COUNT(DISTINCT review_score) AS different_scores,
    COUNT(DISTINCT review_comment_title) AS different_titles,
    COUNT(DISTINCT review_comment_message) AS different_messages,
    COUNT(DISTINCT review_creation_date) AS different_creation_dates,
    COUNT(DISTINCT review_answer_timestamp) AS different_answer_dates
FROM stg_order_reviews_fixed
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY records DESC
LIMIT 20;



SELECT *
FROM stg_order_reviews_fixed
WHERE order_id = '03c939fd7fd3b38f8485a0f95798f1f6'
ORDER BY review_id;


SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,
    COUNT(*) AS identical_record_count
FROM stg_order_reviews_fixed
GROUP BY
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
HAVING COUNT(*) > 1
ORDER BY identical_record_count DESC
LIMIT 20;


SELECT
    COUNT(*) AS total_item_records,
    SUM(CASE WHEN s.seller_id IS NULL THEN 1 ELSE 0 END)
        AS unmatched_seller_records
FROM stg_order_items oi
LEFT JOIN stg_sellers s
    ON oi.seller_id = s.seller_id;
    
    
SELECT
    COUNT(*) AS total_payment_records,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END)
        AS unmatched_payment_records
FROM stg_order_payments p
LEFT JOIN stg_orders o
    ON p.order_id = o.order_id;
    

SELECT
    COUNT(*) AS total_review_records,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END)
        AS unmatched_review_records
FROM stg_order_reviews_fixed r
LEFT JOIN stg_orders o
    ON r.order_id = o.order_id;
    
    
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM stg_orders
GROUP BY order_status
ORDER BY total_orders DESC;


SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END)
        AS null_statuses,
    SUM(CASE WHEN TRIM(order_status) = '' THEN 1 ELSE 0 END)
        AS blank_statuses
FROM stg_orders;


SELECT
    order_status,
    COUNT(*) AS total_orders
FROM stg_orders
WHERE LOWER(TRIM(order_status)) NOT IN (
    'created',
    'approved',
    'invoiced',
    'processing',
    'shipped',
    'delivered',
    'canceled',
    'unavailable'
)
OR order_status IS NULL
OR TRIM(order_status) = ''
GROUP BY order_status;


SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END)
        AS null_purchase_dates,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END)
        AS null_approval_dates,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END)
        AS null_carrier_dates,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END)
        AS null_customer_delivery_dates,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END)
        AS null_estimated_dates
FROM stg_orders;


SELECT
    SUM(CASE WHEN TRIM(order_purchase_timestamp) = '' THEN 1 ELSE 0 END)
        AS blank_purchase_dates,
    SUM(CASE WHEN TRIM(order_approved_at) = '' THEN 1 ELSE 0 END)
        AS blank_approval_dates,
    SUM(CASE WHEN TRIM(order_delivered_carrier_date) = '' THEN 1 ELSE 0 END)
        AS blank_carrier_dates,
    SUM(CASE WHEN TRIM(order_delivered_customer_date) = '' THEN 1 ELSE 0 END)
        AS blank_customer_delivery_dates,
    SUM(CASE WHEN TRIM(order_estimated_delivery_date) = '' THEN 1 ELSE 0 END)
        AS blank_estimated_dates
FROM stg_orders;


SELECT
    MIN(order_purchase_timestamp) AS first_purchase,
    MAX(order_purchase_timestamp) AS last_purchase,
    MIN(order_approved_at) AS first_approval,
    MAX(order_approved_at) AS last_approval,
    MIN(order_delivered_customer_date) AS first_delivery,
    MAX(order_delivered_customer_date) AS last_delivery
FROM stg_orders;


SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN TRIM(order_approved_at) = '' THEN 1 ELSE 0 END)
        AS missing_approval,
    SUM(CASE WHEN TRIM(order_delivered_carrier_date) = '' THEN 1 ELSE 0 END)
        AS missing_carrier_date,
    SUM(CASE WHEN TRIM(order_delivered_customer_date) = '' THEN 1 ELSE 0 END)
        AS missing_customer_delivery
FROM stg_orders
GROUP BY order_status
ORDER BY total_orders DESC;



SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at
FROM stg_orders
WHERE TRIM(order_approved_at) = ''
LIMIT 20;


SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM stg_orders
WHERE TRIM(order_delivered_customer_date) = ''
LIMIT 20;


SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM stg_orders
WHERE order_status = 'delivered'
AND (
    TRIM(order_approved_at) = ''
    OR TRIM(order_delivered_carrier_date) = ''
    OR TRIM(order_delivered_customer_date) = ''
);


SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM stg_orders
WHERE
    (
        TRIM(order_approved_at) <> ''
        AND STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s')
    )
    OR
    (
        TRIM(order_delivered_carrier_date) <> ''
        AND TRIM(order_approved_at) <> ''
        AND STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
    )
    OR
    (
        TRIM(order_delivered_customer_date) <> ''
        AND TRIM(order_delivered_carrier_date) <> ''
        AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
    );
    
    
 SELECT
    COUNT(*) AS delivered_orders,
    SUM(
        CASE
            WHEN STR_TO_DATE(
                order_delivered_customer_date,
                '%Y-%m-%d %H:%i:%s'
            ) > STR_TO_DATE(
                order_estimated_delivery_date,
                '%Y-%m-%d %H:%i:%s'
            )
            THEN 1 ELSE 0
        END
    ) AS late_deliveries,
    SUM(
        CASE
            WHEN STR_TO_DATE(
                order_delivered_customer_date,
                '%Y-%m-%d %H:%i:%s'
            ) <= STR_TO_DATE(
                order_estimated_delivery_date,
                '%Y-%m-%d %H:%i:%s'
            )
            THEN 1 ELSE 0
        END
    ) AS on_time_or_early_deliveries
FROM stg_orders
WHERE order_status = 'delivered'
AND TRIM(order_delivered_customer_date) <> ''
AND TRIM(order_estimated_delivery_date) <> '';


SELECT
    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN TRIM(order_approved_at) <> ''
        AND STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END) AS approval_before_purchase,

    SUM(CASE
        WHEN TRIM(order_approved_at) <> ''
        AND TRIM(order_delivered_carrier_date) <> ''
        AND STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END) AS carrier_before_approval,

    SUM(CASE
        WHEN TRIM(order_delivered_carrier_date) <> ''
        AND TRIM(order_delivered_customer_date) <> ''
        AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
            < STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END) AS customer_delivery_before_carrier

FROM stg_orders;


SELECT
    order_id,
    order_status,
    order_approved_at,
    order_delivered_carrier_date
FROM stg_orders
WHERE TRIM(order_approved_at) <> ''
AND TRIM(order_delivered_carrier_date) <> ''
AND STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
    < STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
ORDER BY order_id
LIMIT 10;


SELECT
    order_id,
    order_status,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM stg_orders
WHERE TRIM(order_delivered_carrier_date) <> ''
AND TRIM(order_delivered_customer_date) <> ''
AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
    < STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
ORDER BY order_id
LIMIT 10;


SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN TRIM(price) = '' OR price IS NULL
        THEN 1 ELSE 0 END) AS missing_price,

    SUM(CASE WHEN TRIM(price) <> ''
        AND price NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_price,

    SUM(CASE WHEN TRIM(price) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(price AS DECIMAL(10,2)) < 0
        THEN 1 ELSE 0 END) AS negative_price,

    SUM(CASE WHEN TRIM(freight_value) = '' OR freight_value IS NULL
        THEN 1 ELSE 0 END) AS missing_freight,

    SUM(CASE WHEN TRIM(freight_value) <> ''
        AND freight_value NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_freight,

    SUM(CASE WHEN TRIM(freight_value) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(freight_value AS DECIMAL(10,2)) < 0
        THEN 1 ELSE 0 END) AS negative_freight

FROM stg_order_items;


SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN TRIM(payment_value) = '' OR payment_value IS NULL
        THEN 1 ELSE 0 END) AS missing_payment_value,

    SUM(CASE WHEN TRIM(payment_value) <> ''
        AND payment_value NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_payment_value,

    SUM(CASE WHEN TRIM(payment_value) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(payment_value AS DECIMAL(10,2)) < 0
        THEN 1 ELSE 0 END) AS negative_payment_value,

    SUM(CASE WHEN TRIM(payment_installments) = ''
        OR payment_installments IS NULL
        THEN 1 ELSE 0 END) AS missing_installments,

    SUM(CASE WHEN TRIM(payment_installments) <> ''
        AND payment_installments NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0 END) AS invalid_installments,

    SUM(CASE WHEN TRIM(payment_installments) REGEXP '^[0-9]+$'
        AND CAST(payment_installments AS UNSIGNED) < 0
        THEN 1 ELSE 0 END) AS negative_installments

FROM stg_order_payments;


SELECT
    COUNT(*) AS total_products,

    SUM(CASE WHEN product_weight_g IS NULL
        OR TRIM(product_weight_g) = '' THEN 1 ELSE 0 END)
        AS missing_weight,

    SUM(CASE WHEN product_length_cm IS NULL
        OR TRIM(product_length_cm) = '' THEN 1 ELSE 0 END)
        AS missing_length,

    SUM(CASE WHEN product_height_cm IS NULL
        OR TRIM(product_height_cm) = '' THEN 1 ELSE 0 END)
        AS missing_height,

    SUM(CASE WHEN product_width_cm IS NULL
        OR TRIM(product_width_cm) = '' THEN 1 ELSE 0 END)
        AS missing_width,

    SUM(CASE WHEN product_photos_qty IS NULL
        OR TRIM(product_photos_qty) = '' THEN 1 ELSE 0 END)
        AS missing_photos_qty

FROM stg_products;




-- PAUSE





SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM stg_products
WHERE
    product_weight_g IS NULL OR TRIM(product_weight_g) = ''
    OR product_length_cm IS NULL OR TRIM(product_length_cm) = ''
    OR product_height_cm IS NULL OR TRIM(product_height_cm) = ''
    OR product_width_cm IS NULL OR TRIM(product_width_cm) = '';
    
    

SELECT
    SUM(CASE WHEN TRIM(product_weight_g) <> ''
        AND product_weight_g NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_weight,

    SUM(CASE WHEN TRIM(product_length_cm) <> ''
        AND product_length_cm NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_length,

    SUM(CASE WHEN TRIM(product_height_cm) <> ''
        AND product_height_cm NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_height,

    SUM(CASE WHEN TRIM(product_width_cm) <> ''
        AND product_width_cm NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_width

FROM stg_products;


SELECT
    SUM(CASE WHEN TRIM(product_weight_g) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(product_weight_g AS DECIMAL(10,2)) <= 0
        THEN 1 ELSE 0 END) AS nonpositive_weight,

    SUM(CASE WHEN TRIM(product_length_cm) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(product_length_cm AS DECIMAL(10,2)) <= 0
        THEN 1 ELSE 0 END) AS nonpositive_length,

    SUM(CASE WHEN TRIM(product_height_cm) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(product_height_cm AS DECIMAL(10,2)) <= 0
        THEN 1 ELSE 0 END) AS nonpositive_height,

    SUM(CASE WHEN TRIM(product_width_cm) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        AND CAST(product_width_cm AS DECIMAL(10,2)) <= 0
        THEN 1 ELSE 0 END) AS nonpositive_width

FROM stg_products;


SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM stg_products
WHERE
    TRIM(product_weight_g) REGEXP '^[0-9]+(\\.[0-9]+)?$'
    AND CAST(product_weight_g AS DECIMAL(10,2)) <= 0;
    

SELECT
    COUNT(*) AS total_products,

    SUM(CASE WHEN product_photos_qty IS NULL
        OR TRIM(product_photos_qty) = ''
        THEN 1 ELSE 0 END) AS missing_photo_qty,

    SUM(CASE WHEN TRIM(product_photos_qty) <> ''
        AND product_photos_qty NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0 END) AS invalid_photo_qty,

    SUM(CASE WHEN TRIM(product_photos_qty) REGEXP '^[0-9]+$'
        AND CAST(product_photos_qty AS UNSIGNED) <= 0
        THEN 1 ELSE 0 END) AS nonpositive_photo_qty

FROM stg_products;


SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty
FROM stg_products
WHERE product_photos_qty IS NULL
   OR TRIM(product_photos_qty) = ''
LIMIT 15;


SELECT
    COUNT(*) AS total_reviews,

    SUM(CASE WHEN review_score IS NULL
        THEN 1 ELSE 0 END) AS missing_scores,

    SUM(CASE WHEN review_score IS NOT NULL
        AND TRIM(review_score) NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0 END) AS invalid_scores,

    SUM(CASE WHEN TRIM(review_score) REGEXP '^[0-9]+$'
        AND CAST(review_score AS UNSIGNED) NOT BETWEEN 1 AND 5
        THEN 1 ELSE 0 END) AS out_of_range_scores

FROM stg_order_reviews_fixed;


SELECT
    COUNT(*) AS total_reviews,

    SUM(CASE WHEN review_comment_title IS NULL
        OR TRIM(review_comment_title) = ''
        THEN 1 ELSE 0 END) AS missing_titles,

    SUM(CASE WHEN review_comment_message IS NULL
        OR TRIM(review_comment_message) = ''
        THEN 1 ELSE 0 END) AS missing_messages

FROM stg_order_reviews_fixed;



SELECT
    COUNT(*) AS total_reviews,

    SUM(CASE WHEN review_creation_date IS NULL
        OR TRIM(review_creation_date) = ''
        THEN 1 ELSE 0 END) AS missing_creation_date,

    SUM(CASE WHEN review_answer_timestamp IS NULL
        OR TRIM(review_answer_timestamp) = ''
        THEN 1 ELSE 0 END) AS missing_answer_timestamp,

    SUM(CASE
        WHEN TRIM(review_creation_date) <> ''
         AND TRIM(review_answer_timestamp) <> ''
         AND STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
             < STR_TO_DATE(review_creation_date, '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END) AS answer_before_creation

FROM stg_order_reviews_fixed;


SELECT
    COUNT(*) AS total_customers,

    SUM(CASE WHEN customer_city IS NULL
        OR TRIM(customer_city) = '' THEN 1 ELSE 0 END)
        AS missing_city,

    SUM(CASE WHEN customer_state IS NULL
        OR TRIM(customer_state) = '' THEN 1 ELSE 0 END)
        AS missing_state,

    SUM(CASE WHEN customer_zip_code_prefix IS NULL
        OR TRIM(customer_zip_code_prefix) = '' THEN 1 ELSE 0 END)
        AS missing_zip_code

FROM stg_customers;


SELECT
    COUNT(*) AS total_sellers,

    SUM(CASE WHEN seller_city IS NULL
        OR TRIM(seller_city) = '' THEN 1 ELSE 0 END)
        AS missing_city,

    SUM(CASE WHEN seller_state IS NULL
        OR TRIM(seller_state) = '' THEN 1 ELSE 0 END)
        AS missing_state,

    SUM(CASE WHEN seller_zip_code_prefix IS NULL
        OR TRIM(seller_zip_code_prefix) = '' THEN 1 ELSE 0 END)
        AS missing_zip_code

FROM stg_sellers;


SELECT
    'Customer' AS source_table,
    customer_state AS state_code,
    COUNT(*) AS record_count
FROM stg_customers
GROUP BY customer_state

UNION ALL

SELECT
    'Seller' AS source_table,
    seller_state AS state_code,
    COUNT(*) AS record_count
FROM stg_sellers
GROUP BY seller_state

ORDER BY source_table, record_count DESC;


SELECT DISTINCT customer_state
FROM stg_customers
WHERE customer_state IS NULL
   OR TRIM(customer_state) = ''
   OR UPPER(TRIM(customer_state)) NOT IN (
       'AC','AL','AP','AM','BA','CE','DF','ES','GO',
       'MA','MT','MS','MG','PA','PB','PR','PE','PI',
       'RJ','RN','RS','RO','RR','SC','SP','SE','TO'
   );
   
   
SELECT DISTINCT seller_state
FROM stg_sellers
WHERE seller_state IS NULL
   OR TRIM(seller_state) = ''
   OR UPPER(TRIM(seller_state)) NOT IN (
       'AC','AL','AP','AM','BA','CE','DF','ES','GO',
       'MA','MT','MS','MG','PA','PB','PR','PE','PI',
       'RJ','RN','RS','RO','RR','SC','SP','SE','TO'
   );
   
   
SELECT
    'Customer' AS source_table,
    COUNT(DISTINCT UPPER(TRIM(customer_state))) AS distinct_state_codes
FROM stg_customers

UNION ALL

SELECT
    'Seller' AS source_table,
    COUNT(DISTINCT UPPER(TRIM(seller_state))) AS distinct_state_codes
FROM stg_sellers;


SELECT
    COUNT(*) AS total_customers,

    SUM(CASE WHEN customer_zip_code_prefix IS NULL
        OR TRIM(customer_zip_code_prefix) = ''
        THEN 1 ELSE 0 END) AS missing_prefix,

    SUM(CASE WHEN TRIM(customer_zip_code_prefix) <> ''
        AND customer_zip_code_prefix NOT REGEXP '^[0-9]{5}$'
        THEN 1 ELSE 0 END) AS invalid_prefix

FROM stg_customers;


SELECT
    COUNT(*) AS total_sellers,

    SUM(CASE WHEN seller_zip_code_prefix IS NULL
        OR TRIM(seller_zip_code_prefix) = ''
        THEN 1 ELSE 0 END) AS missing_prefix,

    SUM(CASE WHEN TRIM(seller_zip_code_prefix) <> ''
        AND seller_zip_code_prefix NOT REGEXP '^[0-9]{5}$'
        THEN 1 ELSE 0 END) AS invalid_prefix

FROM stg_sellers;


SELECT
    COUNT(*) AS total_records,

    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL
        OR TRIM(geolocation_zip_code_prefix) = ''
        THEN 1 ELSE 0 END) AS missing_prefix,

    SUM(CASE WHEN TRIM(geolocation_zip_code_prefix) <> ''
        AND geolocation_zip_code_prefix NOT REGEXP '^[0-9]{5}$'
        THEN 1 ELSE 0 END) AS invalid_prefix

FROM stg_geolocation;


SELECT
    COUNT(*) AS total_translation_rows,

    SUM(CASE WHEN product_category_name IS NULL
        OR TRIM(product_category_name) = ''
        THEN 1 ELSE 0 END) AS missing_original_category,

    SUM(CASE WHEN product_category_name_english IS NULL
        OR TRIM(product_category_name_english) = ''
        THEN 1 ELSE 0 END) AS missing_english_category

FROM stg_category_translation;


SELECT
    product_category_name,
    COUNT(*) AS duplicate_count
FROM stg_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;


SELECT
    p.product_category_name,
    COUNT(*) AS product_count
FROM stg_products p
LEFT JOIN stg_category_translation ct
    ON TRIM(p.product_category_name) =
       TRIM(ct.product_category_name)
WHERE p.product_category_name IS NOT NULL
  AND TRIM(p.product_category_name) <> ''
  AND (
      ct.product_category_name IS NULL
      OR ct.product_category_name_english IS NULL
      OR TRIM(ct.product_category_name_english) = ''
  )
GROUP BY p.product_category_name
ORDER BY product_count DESC;


SELECT
    COUNT(*) AS total_customers,

    SUM(CASE WHEN customer_city IS NULL
        OR TRIM(customer_city) = '' THEN 1 ELSE 0 END)
        AS missing_city,

    SUM(CASE WHEN customer_state IS NULL
        OR TRIM(customer_state) = '' THEN 1 ELSE 0 END)
        AS missing_state

FROM stg_customers;


SELECT
    COUNT(*) AS total_sellers,

    SUM(CASE WHEN seller_city IS NULL
        OR TRIM(seller_city) = '' THEN 1 ELSE 0 END)
        AS missing_city,

    SUM(CASE WHEN seller_state IS NULL
        OR TRIM(seller_state) = '' THEN 1 ELSE 0 END)
        AS missing_state

FROM stg_sellers;


SELECT
    COUNT(*) AS total_products,

    SUM(CASE WHEN product_category_name IS NULL
        OR TRIM(product_category_name) = '' THEN 1 ELSE 0 END)
        AS missing_category,

    SUM(CASE WHEN product_name_lenght IS NULL
        OR TRIM(product_name_lenght) = '' THEN 1 ELSE 0 END)
        AS missing_name_length,

    SUM(CASE WHEN product_description_lenght IS NULL
        OR TRIM(product_description_lenght) = '' THEN 1 ELSE 0 END)
        AS missing_description_length

FROM stg_products;


SELECT
    COUNT(*) AS total_products,

    SUM(CASE
        WHEN (product_category_name IS NULL OR TRIM(product_category_name) = '')
         AND (product_name_lenght IS NULL OR TRIM(product_name_lenght) = '')
         AND (product_description_lenght IS NULL OR TRIM(product_description_lenght) = '')
        THEN 1 ELSE 0
    END) AS all_three_missing,

    SUM(CASE
        WHEN (product_category_name IS NULL OR TRIM(product_category_name) = '')
         OR (product_name_lenght IS NULL OR TRIM(product_name_lenght) = '')
         OR (product_description_lenght IS NULL OR TRIM(product_description_lenght) = '')
        THEN 1 ELSE 0
    END) AS at_least_one_missing

FROM stg_products;


SELECT
    SUM(CASE
        WHEN TRIM(product_name_lenght) <> ''
         AND product_name_lenght NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END) AS invalid_name_length,

    SUM(CASE
        WHEN TRIM(product_description_lenght) <> ''
         AND product_description_lenght NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END) AS invalid_description_length,

    SUM(CASE
        WHEN TRIM(product_photos_qty) <> ''
         AND product_photos_qty NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END) AS invalid_photo_quantity

FROM stg_products;


SELECT
    SUM(CASE
        WHEN TRIM(product_name_lenght) REGEXP '^[0-9]+$'
         AND CAST(product_name_lenght AS UNSIGNED) <= 0
        THEN 1 ELSE 0
    END) AS nonpositive_name_length,

    SUM(CASE
        WHEN TRIM(product_description_lenght) REGEXP '^[0-9]+$'
         AND CAST(product_description_lenght AS UNSIGNED) <= 0
        THEN 1 ELSE 0
    END) AS nonpositive_description_length,

    SUM(CASE
        WHEN TRIM(product_photos_qty) REGEXP '^[0-9]+$'
         AND CAST(product_photos_qty AS UNSIGNED) <= 0
        THEN 1 ELSE 0
    END) AS nonpositive_photo_quantity

FROM stg_products;


SELECT
    COUNT(*) AS total_records,

    SUM(CASE WHEN geolocation_lat IS NULL
        OR TRIM(geolocation_lat) = ''
        THEN 1 ELSE 0 END) AS missing_latitude,

    SUM(CASE WHEN geolocation_lng IS NULL
        OR TRIM(geolocation_lng) = ''
        THEN 1 ELSE 0 END) AS missing_longitude,

    SUM(CASE WHEN TRIM(geolocation_lat) <> ''
        AND geolocation_lat NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_latitude,

    SUM(CASE WHEN TRIM(geolocation_lng) <> ''
        AND geolocation_lng NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
        THEN 1 ELSE 0 END) AS invalid_longitude

FROM stg_geolocation;


SELECT
    SUM(CASE
        WHEN TRIM(geolocation_lat) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
         AND CAST(geolocation_lat AS DECIMAL(12,8)) NOT BETWEEN -90 AND 90
        THEN 1 ELSE 0
    END) AS out_of_range_latitude,

    SUM(CASE
        WHEN TRIM(geolocation_lng) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
         AND CAST(geolocation_lng AS DECIMAL(12,8)) NOT BETWEEN -180 AND 180
        THEN 1 ELSE 0
    END) AS out_of_range_longitude

FROM stg_geolocation;


SELECT
    MIN(CAST(geolocation_lat AS DECIMAL(12,8))) AS minimum_latitude,
    MAX(CAST(geolocation_lat AS DECIMAL(12,8))) AS maximum_latitude,
    MIN(CAST(geolocation_lng AS DECIMAL(12,8))) AS minimum_longitude,
    MAX(CAST(geolocation_lng AS DECIMAL(12,8))) AS maximum_longitude
FROM stg_geolocation
WHERE geolocation_lat REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
  AND geolocation_lng REGEXP '^-?[0-9]+(\\.[0-9]+)?$';
  
  
SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN CAST(geolocation_lat AS DECIMAL(12,8))
             NOT BETWEEN -35 AND 6
          OR CAST(geolocation_lng AS DECIMAL(12,8))
             NOT BETWEEN -75 AND -30
        THEN 1 ELSE 0
    END) AS outside_brazil_boundary

FROM stg_geolocation;


SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM stg_geolocation
WHERE
    CAST(geolocation_lat AS DECIMAL(12,8)) NOT BETWEEN -35 AND 6
    OR CAST(geolocation_lng AS DECIMAL(12,8)) NOT BETWEEN -75 AND -30
LIMIT 15;


SELECT
    geolocation_state,
    COUNT(*) AS unusual_coordinate_records
FROM stg_geolocation
WHERE
    CAST(geolocation_lat AS DECIMAL(12,8)) NOT BETWEEN -35 AND 6
    OR CAST(geolocation_lng AS DECIMAL(12,8)) NOT BETWEEN -75 AND -30
GROUP BY geolocation_state
ORDER BY unusual_coordinate_records DESC;



-- PAUSE 



