-- STAGE 3



DESCRIBE stg_orders;

DESCRIBE stg_order_items;

DESCRIBE stg_order_payments;

DESCRIBE stg_products;


CREATE TABLE clean_orders AS                   -- Create the clean orders table
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(order_status), '') AS order_status,

    STR_TO_DATE(
        NULLIF(TRIM(order_purchase_timestamp), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS order_purchase_timestamp,

    STR_TO_DATE(
        NULLIF(TRIM(order_approved_at), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS order_approved_at,

    STR_TO_DATE(
        NULLIF(TRIM(order_delivered_carrier_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS order_delivered_carrier_date,

    STR_TO_DATE(
        NULLIF(TRIM(order_delivered_customer_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS order_delivered_customer_date,

    STR_TO_DATE(
        NULLIF(TRIM(order_estimated_delivery_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS order_estimated_delivery_date,

    CASE
        WHEN STR_TO_DATE(NULLIF(TRIM(order_approved_at), ''), '%Y-%m-%d %H:%i:%s')
             < STR_TO_DATE(NULLIF(TRIM(order_purchase_timestamp), ''), '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END AS approval_before_purchase_flag,

    CASE
        WHEN STR_TO_DATE(NULLIF(TRIM(order_delivered_carrier_date), ''), '%Y-%m-%d %H:%i:%s')
             < STR_TO_DATE(NULLIF(TRIM(order_approved_at), ''), '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END AS carrier_before_approval_flag,

    CASE
        WHEN STR_TO_DATE(NULLIF(TRIM(order_delivered_customer_date), ''), '%Y-%m-%d %H:%i:%s')
             < STR_TO_DATE(NULLIF(TRIM(order_delivered_carrier_date), ''), '%Y-%m-%d %H:%i:%s')
        THEN 1 ELSE 0
    END AS delivery_before_carrier_flag

FROM stg_orders;


-- Check whether the clean table has retained all records
SELECT
    (SELECT COUNT(*) FROM stg_orders) AS staging_rows,
    (SELECT COUNT(*) FROM clean_orders) AS clean_rows;
    
    
-- Check the converted timestamps and flags
SELECT
    COUNT(*) AS total_orders,
    SUM(approval_before_purchase_flag) AS approval_anomalies,
    SUM(carrier_before_approval_flag) AS carrier_anomalies,
    SUM(delivery_before_carrier_flag) AS delivery_anomalies
FROM clean_orders;


-- CREATE CLEAN_ORDER_ITEMS
CREATE TABLE clean_order_items AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,

    CASE
        WHEN TRIM(order_item_id) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(order_item_id) AS UNSIGNED)
        ELSE NULL
    END AS order_item_id,

    NULLIF(TRIM(product_id), '') AS product_id,
    NULLIF(TRIM(seller_id), '') AS seller_id,

    STR_TO_DATE(
        NULLIF(TRIM(shipping_limit_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS shipping_limit_date,

    CASE
        WHEN TRIM(price) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(price) AS DECIMAL(10,2))
        ELSE NULL
    END AS price,

    CASE
        WHEN TRIM(freight_value) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(freight_value) AS DECIMAL(10,2))
        ELSE NULL
    END AS freight_value,

    CASE
        WHEN NULLIF(TRIM(order_item_id), '') IS NULL THEN 1
        ELSE 0
    END AS order_item_id_missing_flag,

    CASE
        WHEN NULLIF(TRIM(order_item_id), '') IS NOT NULL
             AND TRIM(order_item_id) NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END AS order_item_id_invalid_flag,

    CASE
        WHEN NULLIF(TRIM(price), '') IS NULL THEN 1
        ELSE 0
    END AS price_missing_flag,

    CASE
        WHEN NULLIF(TRIM(price), '') IS NOT NULL
             AND TRIM(price) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS price_invalid_flag,

    CASE
        WHEN NULLIF(TRIM(freight_value), '') IS NULL THEN 1
        ELSE 0
    END AS freight_missing_flag,

    CASE
        WHEN NULLIF(TRIM(freight_value), '') IS NOT NULL
             AND TRIM(freight_value) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS freight_invalid_flag

FROM stg_order_items;


-- Compare staging and clean row counts
SELECT
    (SELECT COUNT(*) FROM stg_order_items) AS staging_rows,
    (SELECT COUNT(*) FROM clean_order_items) AS clean_rows;
    
    
-- Check missing and invalid values
SELECT
    COUNT(*) AS total_rows,
    SUM(order_item_id_missing_flag) AS missing_item_ids,
    SUM(order_item_id_invalid_flag) AS invalid_item_ids,
    SUM(price_missing_flag) AS missing_prices,
    SUM(price_invalid_flag) AS invalid_prices,
    SUM(freight_missing_flag) AS missing_freight,
    SUM(freight_invalid_flag) AS invalid_freight
FROM clean_order_items;


-- Inspect the converted values
SELECT *
FROM clean_order_items
LIMIT 10;



-- CLEAN_ORDER_PAYMENTS_ TABLE
CREATE TABLE clean_order_payments AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,

    CASE
        WHEN TRIM(payment_sequential) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(payment_sequential) AS UNSIGNED)
        ELSE NULL
    END AS payment_sequential,

    NULLIF(TRIM(payment_type), '') AS payment_type,

    CASE
        WHEN TRIM(payment_installments) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(payment_installments) AS UNSIGNED)
        ELSE NULL
    END AS payment_installments,

    CASE
        WHEN TRIM(payment_value) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(payment_value) AS DECIMAL(10,2))
        ELSE NULL
    END AS payment_value,

    CASE
        WHEN NULLIF(TRIM(payment_sequential), '') IS NULL THEN 1
        ELSE 0
    END AS payment_sequential_missing_flag,

    CASE
        WHEN NULLIF(TRIM(payment_sequential), '') IS NOT NULL
             AND TRIM(payment_sequential) NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END AS payment_sequential_invalid_flag,

    CASE
        WHEN NULLIF(TRIM(payment_installments), '') IS NULL THEN 1
        ELSE 0
    END AS installments_missing_flag,

    CASE
        WHEN NULLIF(TRIM(payment_installments), '') IS NOT NULL
             AND TRIM(payment_installments) NOT REGEXP '^[0-9]+$'
        THEN 1 ELSE 0
    END AS installments_invalid_flag,

    CASE
        WHEN NULLIF(TRIM(payment_value), '') IS NULL THEN 1
        ELSE 0
    END AS payment_value_missing_flag,

    CASE
        WHEN NULLIF(TRIM(payment_value), '') IS NOT NULL
             AND TRIM(payment_value) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS payment_value_invalid_flag

FROM stg_order_payments;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_order_payments) AS staging_rows,
    (SELECT COUNT(*) FROM clean_order_payments) AS clean_rows;
    
    
-- Validate missing and invalid values
SELECT
    COUNT(*) AS total_rows,
    SUM(payment_sequential_missing_flag) AS missing_sequences,
    SUM(payment_sequential_invalid_flag) AS invalid_sequences,
    SUM(installments_missing_flag) AS missing_installments,
    SUM(installments_invalid_flag) AS invalid_installments,
    SUM(payment_value_missing_flag) AS missing_payment_values,
    SUM(payment_value_invalid_flag) AS invalid_payment_values
FROM clean_order_payments;

SELECT
    payment_type,
    COUNT(*) AS payment_records,
    SUM(payment_value) AS total_payment_value
FROM clean_order_payments
GROUP BY payment_type
ORDER BY payment_records DESC;


SELECT *
FROM clean_order_payments
LIMIT 10;


-- CLEAN_PRODUCTS TABLE

CREATE TABLE clean_products AS
SELECT
    NULLIF(TRIM(p.product_id), '') AS product_id,

    COALESCE(
        NULLIF(TRIM(ct.product_category_name_english), ''),
        NULLIF(TRIM(p.product_category_name), ''),
        'Uncategorized'
    ) AS product_category_name,

    CASE
        WHEN TRIM(p.product_name_lenght) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(p.product_name_lenght) AS UNSIGNED)
        ELSE NULL
    END AS product_name_length,

    CASE
        WHEN TRIM(p.product_description_lenght) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(p.product_description_lenght) AS UNSIGNED)
        ELSE NULL
    END AS product_description_length,

    CASE
        WHEN TRIM(p.product_photos_qty) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(p.product_photos_qty) AS UNSIGNED)
        ELSE NULL
    END AS product_photos_qty,

    CASE
        WHEN TRIM(p.product_weight_g) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(p.product_weight_g) AS DECIMAL(10,2))
        ELSE NULL
    END AS product_weight_g,

    CASE
        WHEN TRIM(p.product_length_cm) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(p.product_length_cm) AS DECIMAL(10,2))
        ELSE NULL
    END AS product_length_cm,

    CASE
        WHEN TRIM(p.product_height_cm) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(p.product_height_cm) AS DECIMAL(10,2))
        ELSE NULL
    END AS product_height_cm,

    CASE
        WHEN TRIM(p.product_width_cm) REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(p.product_width_cm) AS DECIMAL(10,2))
        ELSE NULL
    END AS product_width_cm,

    CASE
        WHEN NULLIF(TRIM(p.product_category_name), '') IS NULL
        THEN 1 ELSE 0
    END AS category_missing_flag,

    CASE
        WHEN NULLIF(TRIM(p.product_name_lenght), '') IS NULL
        THEN 1 ELSE 0
    END AS name_length_missing_flag,

    CASE
        WHEN NULLIF(TRIM(p.product_description_lenght), '') IS NULL
        THEN 1 ELSE 0
    END AS description_length_missing_flag,

    CASE
        WHEN NULLIF(TRIM(p.product_photos_qty), '') IS NULL
        THEN 1 ELSE 0
    END AS photos_missing_flag,

    CASE
        WHEN NULLIF(TRIM(p.product_weight_g), '') IS NOT NULL
             AND TRIM(p.product_weight_g) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS weight_invalid_flag,

    CASE
        WHEN TRIM(p.product_weight_g) REGEXP '^[0-9]+([.][0-9]+)?$'
             AND CAST(TRIM(p.product_weight_g) AS DECIMAL(10,2)) = 0
        THEN 1 ELSE 0
    END AS zero_weight_flag

FROM stg_products p
LEFT JOIN stg_category_translation ct
    ON TRIM(p.product_category_name) =
       TRIM(ct.product_category_name);
       
       
-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_products) AS staging_rows,
    (SELECT COUNT(*) FROM clean_products) AS clean_rows;
    
-- Query 3 — Check missing and invalid attributes
SELECT
    COUNT(*) AS total_products,
    SUM(category_missing_flag) AS missing_categories,
    SUM(name_length_missing_flag) AS missing_name_lengths,
    SUM(description_length_missing_flag) AS missing_descriptions,
    SUM(photos_missing_flag) AS missing_photo_quantities,
    SUM(weight_invalid_flag) AS invalid_weights,
    SUM(zero_weight_flag) AS zero_weights
FROM clean_products;


-- Check category distribution
SELECT
    product_category_name,
    COUNT(*) AS product_count
FROM clean_products
GROUP BY product_category_name
ORDER BY product_count DESC;



-- Inspect the converted product records
SELECT *
FROM clean_products
LIMIT 10;


-- CREATE CLEAN CUSTOMER TABLE

CREATE TABLE clean_customers AS
SELECT
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,

    NULLIF(TRIM(customer_zip_code_prefix), '') AS customer_zip_code_prefix,
    NULLIF(TRIM(customer_city), '') AS customer_city,
    UPPER(NULLIF(TRIM(customer_state), '')) AS customer_state,

    CASE
        WHEN NULLIF(TRIM(customer_id), '') IS NULL THEN 1
        ELSE 0
    END AS customer_id_missing_flag,

    CASE
        WHEN NULLIF(TRIM(customer_unique_id), '') IS NULL THEN 1
        ELSE 0
    END AS customer_unique_id_missing_flag,

    CASE
        WHEN NULLIF(TRIM(customer_zip_code_prefix), '') IS NULL THEN 1
        ELSE 0
    END AS zip_missing_flag,

    CASE
        WHEN NULLIF(TRIM(customer_city), '') IS NULL THEN 1
        ELSE 0
    END AS city_missing_flag,

    CASE
        WHEN NULLIF(TRIM(customer_state), '') IS NULL THEN 1
        ELSE 0
    END AS state_missing_flag

FROM stg_customers;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_customers) AS staging_rows,
    (SELECT COUNT(*) FROM clean_customers) AS clean_rows;
    
    
-- Check missing values
SELECT
    COUNT(*) AS total_customers,
    SUM(customer_id_missing_flag) AS missing_customer_ids,
    SUM(customer_unique_id_missing_flag) AS missing_unique_ids,
    SUM(zip_missing_flag) AS missing_zip_codes,
    SUM(city_missing_flag) AS missing_cities,
    SUM(state_missing_flag) AS missing_states
FROM clean_customers;


-- Check repeat customers
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(*) - COUNT(DISTINCT customer_unique_id) AS additional_records
FROM clean_customers;


-- Check state distribution
SELECT
    customer_state,
    COUNT(*) AS customer_records
FROM clean_customers
GROUP BY customer_state
ORDER BY customer_records DESC;


-- Inspect clean records
SELECT *
FROM clean_customers
LIMIT 10;



-- CLEAN_SELLER _TABLE

CREATE TABLE clean_sellers AS
SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,
    NULLIF(TRIM(seller_zip_code_prefix), '') AS seller_zip_code_prefix,
    NULLIF(TRIM(seller_city), '') AS seller_city,
    UPPER(NULLIF(TRIM(seller_state), '')) AS seller_state,

    CASE
        WHEN NULLIF(TRIM(seller_id), '') IS NULL THEN 1
        ELSE 0
    END AS seller_id_missing_flag,

    CASE
        WHEN NULLIF(TRIM(seller_zip_code_prefix), '') IS NULL THEN 1
        ELSE 0
    END AS zip_missing_flag,

    CASE
        WHEN NULLIF(TRIM(seller_city), '') IS NULL THEN 1
        ELSE 0
    END AS city_missing_flag,

    CASE
        WHEN NULLIF(TRIM(seller_state), '') IS NULL THEN 1
        ELSE 0
    END AS state_missing_flag

FROM stg_sellers;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_sellers) AS staging_rows,
    (SELECT COUNT(*) FROM clean_sellers) AS clean_rows;
    
    
-- Check missing values
SELECT
    COUNT(*) AS total_sellers,
    SUM(seller_id_missing_flag) AS missing_seller_ids,
    SUM(zip_missing_flag) AS missing_zip_codes,
    SUM(city_missing_flag) AS missing_cities,
    SUM(state_missing_flag) AS missing_states
FROM clean_sellers;


-- Check seller states
SELECT
    seller_state,
    COUNT(*) AS seller_records
FROM clean_sellers
GROUP BY seller_state
ORDER BY seller_records DESC;


-- Inspect sample records
SELECT *
FROM clean_sellers
LIMIT 10;


--  Inspect the review table schema
DESCRIBE stg_order_reviews_fixed;


-- Check the total records
SELECT COUNT(*) AS total_review_records
FROM stg_order_reviews_fixed;


--  Inspect sample records
SELECT *
FROM stg_order_reviews_fixed
LIMIT 10;


-- Check repeated review IDs
SELECT
    review_id,
    COUNT(*) AS occurrences
FROM stg_order_reviews_fixed
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;


-- CLEAN_ORDER_REVIEW_TABLE

CREATE TABLE clean_order_reviews AS
SELECT
    NULLIF(TRIM(review_id), '') AS review_id,
    NULLIF(TRIM(order_id), '') AS order_id,

    CASE
        WHEN TRIM(review_score) REGEXP '^[1-5]$'
        THEN CAST(TRIM(review_score) AS UNSIGNED)
        ELSE NULL
    END AS review_score,

    NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,

    STR_TO_DATE(
        NULLIF(TRIM(review_creation_date), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS review_creation_date,

    STR_TO_DATE(
        NULLIF(TRIM(review_answer_timestamp), ''),
        '%Y-%m-%d %H:%i:%s'
    ) AS review_answer_timestamp,

    CASE
        WHEN NULLIF(TRIM(review_score), '') IS NULL
          OR TRIM(review_score) NOT REGEXP '^[1-5]$'
        THEN 1 ELSE 0
    END AS invalid_score_flag

FROM stg_order_reviews_fixed;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_order_reviews_fixed) AS staging_rows,
    (SELECT COUNT(*) FROM clean_order_reviews) AS clean_rows;
    
-- Check missing and invalid values
SELECT
    COUNT(*) AS total_reviews,
    SUM(review_id IS NULL) AS missing_review_ids,
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(invalid_score_flag) AS invalid_scores,
    SUM(review_creation_date IS NULL) AS missing_creation_dates,
    SUM(review_answer_timestamp IS NULL) AS missing_answer_dates,
    SUM(review_comment_title IS NULL) AS missing_titles,
    SUM(review_comment_message IS NULL) AS missing_messages
FROM clean_order_reviews;


-- Check review score distribution
SELECT
    review_score,
    COUNT(*) AS review_count
FROM clean_order_reviews
GROUP BY review_score
ORDER BY review_score;


-- Inspect cleaned records
SELECT *
FROM clean_order_reviews
LIMIT 10;



-- Inspect the table structure
DESCRIBE stg_geolocation;


-- Inspect sample records
SELECT *
FROM stg_geolocation
LIMIT 10;





-- Check total records
SELECT COUNT(*) AS total_geolocation_records
FROM stg_geolocation;


-- Check repeated ZIP prefixes
SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS occurrences
FROM stg_geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;



-- CLEAN_GEOLOCATION

CREATE TABLE clean_geolocation AS
SELECT
    NULLIF(TRIM(geolocation_zip_code_prefix), '') AS geolocation_zip_code_prefix,

    CASE
        WHEN TRIM(geolocation_lat) REGEXP '^-?[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(geolocation_lat) AS DECIMAL(12,8))
        ELSE NULL
    END AS geolocation_lat,

    CASE
        WHEN TRIM(geolocation_lng) REGEXP '^-?[0-9]+([.][0-9]+)?$'
        THEN CAST(TRIM(geolocation_lng) AS DECIMAL(12,8))
        ELSE NULL
    END AS geolocation_lng,

    LOWER(NULLIF(TRIM(geolocation_city), '')) AS geolocation_city,
    UPPER(NULLIF(TRIM(geolocation_state), '')) AS geolocation_state,

    CASE
        WHEN NULLIF(TRIM(geolocation_zip_code_prefix), '') IS NULL
        THEN 1 ELSE 0
    END AS zip_missing_flag,

    CASE
        WHEN NULLIF(TRIM(geolocation_lat), '') IS NULL
        THEN 1 ELSE 0
    END AS latitude_missing_flag,

    CASE
        WHEN NULLIF(TRIM(geolocation_lng), '') IS NULL
        THEN 1 ELSE 0
    END AS longitude_missing_flag,

    CASE
        WHEN TRIM(geolocation_lat) NOT REGEXP '^-?[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS latitude_invalid_flag,

    CASE
        WHEN TRIM(geolocation_lng) NOT REGEXP '^-?[0-9]+([.][0-9]+)?$'
        THEN 1 ELSE 0
    END AS longitude_invalid_flag,

    CASE
        WHEN
            TRIM(geolocation_lat) REGEXP '^-?[0-9]+([.][0-9]+)?$'
            AND TRIM(geolocation_lng) REGEXP '^-?[0-9]+([.][0-9]+)?$'
            AND (
                CAST(TRIM(geolocation_lat) AS DECIMAL(12,8)) NOT BETWEEN -35 AND 6
                OR
                CAST(TRIM(geolocation_lng) AS DECIMAL(12,8)) NOT BETWEEN -75 AND -30
            )
        THEN 1 ELSE 0
    END AS outside_brazil_approx_flag

FROM stg_geolocation;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_geolocation) AS staging_rows,
    (SELECT COUNT(*) FROM clean_geolocation) AS clean_rows;
    
    
-- Check missing and invalid values
SELECT
    COUNT(*) AS total_records,
    SUM(zip_missing_flag) AS missing_zip,
    SUM(latitude_missing_flag) AS missing_latitude,
    SUM(longitude_missing_flag) AS missing_longitude,
    SUM(latitude_invalid_flag) AS invalid_latitude,
    SUM(longitude_invalid_flag) AS invalid_longitude,
    SUM(outside_brazil_approx_flag) AS outside_brazil_approx
FROM clean_geolocation;


-- Inspect cleaned records
SELECT *
FROM clean_geolocation
LIMIT 10;


-- Verify ZIP prefixes are preserved
SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS occurrences
FROM clean_geolocation
GROUP BY geolocation_zip_code_prefix
ORDER BY occurrences DESC
LIMIT 10;



-- Inspect the schema
DESCRIBE stg_category_translation;


-- Inspect sample records
SELECT *
FROM stg_category_translation
LIMIT 10;


-- Check total records
SELECT COUNT(*) AS total_translation_records
FROM stg_category_translation;


-- Check duplicate original category names
SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM stg_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;


-- Check missing translations
SELECT
    SUM(product_category_name IS NULL) AS missing_original_categories,
    SUM(product_category_name_english IS NULL) AS missing_english_categories
FROM stg_category_translation;



-- Create the clean table
CREATE TABLE clean_category_translation AS
SELECT
    NULLIF(TRIM(product_category_name), '') AS product_category_name,
    NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english
FROM stg_category_translation;


-- Compare row counts
SELECT
    (SELECT COUNT(*) FROM stg_category_translation) AS staging_rows,
    (SELECT COUNT(*) FROM clean_category_translation) AS clean_rows;
    
    
-- Check missing values
SELECT
    COUNT(*) AS total_records,
    SUM(product_category_name IS NULL) AS missing_original_categories,
    SUM(product_category_name_english IS NULL) AS missing_english_categories
FROM clean_category_translation;


-- Inspect the cleaned translations
SELECT *
FROM clean_category_translation
ORDER BY product_category_name
LIMIT 15;


-- Verify uniqueness
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_original_categories
FROM clean_category_translation;




-- PAUSE 





-- Stage 3.10 — Final validation of all clean tables

-- Query 1 — Compare staging and clean table row counts

SELECT 'orders' AS table_name,
       (SELECT COUNT(*) FROM stg_orders) AS staging_rows,
       (SELECT COUNT(*) FROM clean_orders) AS clean_rows

UNION ALL

SELECT 'order_items',
       (SELECT COUNT(*) FROM stg_order_items),
       (SELECT COUNT(*) FROM clean_order_items)

UNION ALL

SELECT 'order_payments',
       (SELECT COUNT(*) FROM stg_order_payments),
       (SELECT COUNT(*) FROM clean_order_payments)

UNION ALL

SELECT 'products',
       (SELECT COUNT(*) FROM stg_products),
       (SELECT COUNT(*) FROM clean_products)

UNION ALL

SELECT 'customers',
       (SELECT COUNT(*) FROM stg_customers),
       (SELECT COUNT(*) FROM clean_customers)

UNION ALL

SELECT 'sellers',
       (SELECT COUNT(*) FROM stg_sellers),
       (SELECT COUNT(*) FROM clean_sellers)

UNION ALL

SELECT 'order_reviews',
       (SELECT COUNT(*) FROM stg_order_reviews_fixed),
       (SELECT COUNT(*) FROM clean_order_reviews)

UNION ALL

SELECT 'geolocation',
       (SELECT COUNT(*) FROM stg_geolocation),
       (SELECT COUNT(*) FROM clean_geolocation)

UNION ALL

SELECT 'category_translation',
       (SELECT COUNT(*) FROM stg_category_translation),
       (SELECT COUNT(*) FROM clean_category_translation);
       
       
-- validate candidate unique key

SELECT 'orders.order_id' AS key_name, COUNT(*) AS duplicate_groups
FROM (
    SELECT order_id
    FROM clean_orders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'order_items.order_id + order_item_id', COUNT(*)
FROM (
    SELECT order_id, order_item_id
    FROM clean_order_items
    GROUP BY order_id, order_item_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'payments.order_id + payment_sequential', COUNT(*)
FROM (
    SELECT order_id, payment_sequential
    FROM clean_order_payments
    GROUP BY order_id, payment_sequential
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'products.product_id', COUNT(*)
FROM (
    SELECT product_id
    FROM clean_products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'customers.customer_id', COUNT(*)
FROM (
    SELECT customer_id
    FROM clean_customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'sellers.seller_id', COUNT(*)
FROM (
    SELECT seller_id
    FROM clean_sellers
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) AS d

UNION ALL

SELECT 'category_translation.product_category_name', COUNT(*)
FROM (
    SELECT product_category_name
    FROM clean_category_translation
    GROUP BY product_category_name
    HAVING COUNT(*) > 1
) AS d;


-- VALIDATE TABLE RELATIONSHIP

SELECT
    'orders to customers' AS relationship_name,
    COUNT(*) AS unmatched_records
FROM clean_orders o
LEFT JOIN clean_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'order items to orders',
    COUNT(*)
FROM clean_order_items oi
LEFT JOIN clean_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'order items to products',
    COUNT(*)
FROM clean_order_items oi
LEFT JOIN clean_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'order items to sellers',
    COUNT(*)
FROM clean_order_items oi
LEFT JOIN clean_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'payments to orders',
    COUNT(*)
FROM clean_order_payments op
LEFT JOIN clean_orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'reviews to orders',
    COUNT(*)
FROM clean_order_reviews r
LEFT JOIN clean_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Inspect orders
DESCRIBE clean_orders;

-- Inspect order items
DESCRIBE clean_order_items;

-- Inspect payments
DESCRIBE clean_order_payments;


-- Inspect products
DESCRIBE clean_products;



-- Inspect geolocation
DESCRIBE clean_geolocation;

-- Customers
DESCRIBE clean_customers;

-- Sellers
DESCRIBE clean_sellers;


-- Order reviews
DESCRIBE clean_order_reviews;


-- Category translation
DESCRIBE clean_category_translation;


-- CHECK ALL CANDIDATE PRIMARY KEY

SELECT
    'clean_orders' AS table_name,
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) AS null_key_rows
FROM clean_orders

UNION ALL

SELECT
    'clean_order_items',
    COUNT(*),
    SUM(order_id IS NULL OR order_item_id IS NULL)
FROM clean_order_items

UNION ALL

SELECT
    'clean_order_payments',
    COUNT(*),
    SUM(order_id IS NULL OR payment_sequential IS NULL)
FROM clean_order_payments

UNION ALL

SELECT
    'clean_products',
    COUNT(*),
    SUM(product_id IS NULL)
FROM clean_products

UNION ALL

SELECT
    'clean_customers',
    COUNT(*),
    SUM(customer_id IS NULL)
FROM clean_customers

UNION ALL

SELECT
    'clean_sellers',
    COUNT(*),
    SUM(seller_id IS NULL)
FROM clean_sellers

UNION ALL

SELECT
    'clean_category_translation',
    COUNT(*),
    SUM(product_category_name IS NULL)
FROM clean_category_translation;


-- ADD PRIMARY KEY

ALTER TABLE clean_orders
ADD PRIMARY KEY (order_id);

ALTER TABLE clean_order_items
ADD PRIMARY KEY (order_id, order_item_id);

ALTER TABLE clean_order_payments
ADD PRIMARY KEY (order_id, payment_sequential);

ALTER TABLE clean_products
ADD PRIMARY KEY (product_id);

ALTER TABLE clean_customers
ADD PRIMARY KEY (customer_id);

ALTER TABLE clean_sellers
ADD PRIMARY KEY (seller_id);

ALTER TABLE clean_category_translation
ADD PRIMARY KEY (product_category_name);


-- AUTO INCREMENT  2 COLUMNS

ALTER TABLE clean_order_reviews
ADD COLUMN review_row_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST;

ALTER TABLE clean_geolocation
ADD COLUMN geolocation_row_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST;


DESCRIBE clean_order_reviews;

DESCRIBE clean_geolocation;


-- ADD FOREIGN KEY

ALTER TABLE clean_orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES clean_customers(customer_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES clean_products(product_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES clean_sellers(seller_id);

ALTER TABLE clean_order_payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

ALTER TABLE clean_order_reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);


-- CHECKING FOR ERROS

SHOW CREATE TABLE clean_orders;

SHOW INDEX FROM clean_orders;

-- Check primary-key and unique constraints
SELECT
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'clean_orders';
  
  
  -- Check which foreign keys were successfully created
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL;
  
-- Check primary keys across all nine tables

  SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
      'clean_orders',
      'clean_order_items',
      'clean_order_payments',
      'clean_products',
      'clean_customers',
      'clean_sellers',
      'clean_order_reviews',
      'clean_geolocation',
      'clean_category_translation'
  )
  AND CONSTRAINT_TYPE = 'PRIMARY KEY';
  
  
-- ADD MISSING SIX PRIMARY KEY

ALTER TABLE clean_orders
ADD PRIMARY KEY (order_id);

ALTER TABLE clean_order_items
ADD PRIMARY KEY (order_id, order_item_id);

ALTER TABLE clean_order_payments
ADD PRIMARY KEY (order_id, payment_sequential);

ALTER TABLE clean_products
ADD PRIMARY KEY (product_id);

ALTER TABLE clean_customers
ADD PRIMARY KEY (customer_id);

ALTER TABLE clean_sellers
ADD PRIMARY KEY (seller_id);


-- ADD MISSING FORE KEY

ALTER TABLE clean_orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES clean_customers(customer_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES clean_products(product_id);

ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES clean_sellers(seller_id);

ALTER TABLE clean_order_payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

ALTER TABLE clean_order_reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);


-- Run these three checks together
-- Check the table definition
SHOW CREATE TABLE clean_orders;


-- Check its indexes
SHOW INDEX FROM clean_orders;


-- Check its primary-key status
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'clean_orders';
  
-- ALTER TABLE 

ALTER TABLE clean_orders
MODIFY COLUMN order_id VARCHAR(64) NOT NULL,
ADD PRIMARY KEY (order_id);


SHOW CREATE TABLE clean_orders;

SHOW INDEX FROM clean_orders;


-- CONTINUE AD FOREIGN KEY AFTER CHANGES

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'PRIMARY'
  AND TABLE_NAME IN (
      'clean_orders',
      'clean_order_items',
      'clean_order_payments',
      'clean_products',
      'clean_customers',
      'clean_sellers',
      'clean_order_reviews',
      'clean_geolocation',
      'clean_category_translation'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- ADD PRIMARY KEY


-- 1. Order items: composite primary key
ALTER TABLE clean_order_items
MODIFY COLUMN order_id VARCHAR(64) NOT NULL,
MODIFY COLUMN order_item_id BIGINT UNSIGNED NOT NULL,
ADD PRIMARY KEY (order_id, order_item_id);

-- 2. Payments: composite primary key
ALTER TABLE clean_order_payments
MODIFY COLUMN order_id VARCHAR(64) NOT NULL,
MODIFY COLUMN payment_sequential BIGINT UNSIGNED NOT NULL,
ADD PRIMARY KEY (order_id, payment_sequential);

-- 3. Products: primary key
ALTER TABLE clean_products
MODIFY COLUMN product_id VARCHAR(64) NOT NULL,
ADD PRIMARY KEY (product_id);

-- 4. Customers: primary key
ALTER TABLE clean_customers
MODIFY COLUMN customer_id VARCHAR(64) NOT NULL,
ADD PRIMARY KEY (customer_id);

-- ADD FOREIGN KEY


-- 1. Orders → Customers
ALTER TABLE clean_orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES clean_customers(customer_id);

-- 2. Order items → Orders
ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

-- 3. Order items → Products
ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES clean_products(product_id);

-- 4. Order items → Sellers
ALTER TABLE clean_order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES clean_sellers(seller_id);

-- 5. Payments → Orders
ALTER TABLE clean_order_payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);

-- 6. Reviews → Orders
ALTER TABLE clean_order_reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES clean_orders(order_id);


-- Verify all primary keys
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND CONSTRAINT_NAME = 'PRIMARY'
  AND TABLE_NAME LIKE 'clean_%'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- Verify all foreign keys

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;


-- Inspect existing indexes

SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME LIKE 'clean_%'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;


-- CREATING INDEXES

-- 1. Order-date analysis
CREATE INDEX idx_orders_purchase_date
ON clean_orders(order_purchase_timestamp);

-- 2. Repeat-customer and retention analysis
CREATE INDEX idx_customers_unique_id
ON clean_customers(customer_unique_id);

-- 3. Product-category analysis
CREATE INDEX idx_products_category
ON clean_products(product_category_name);

-- 4. Payment-method analysis
CREATE INDEX idx_payments_type
ON clean_order_payments(payment_type);

-- 5. Customer-review analysis
CREATE INDEX idx_reviews_score
ON clean_order_reviews(review_score);


-- FINAL DATA VALIDATION

SHOW INDEX FROM clean_orders;
SHOW INDEX FROM clean_customers;
SHOW INDEX FROM clean_products;
SHOW INDEX FROM clean_order_payments;
SHOW INDEX FROM clean_order_reviews;


-- SUMARIZE DATA QUALITY FLAGS

SELECT
    'clean_orders' AS table_name,
    SUM(approval_before_purchase_flag) AS issue_count
FROM clean_orders

UNION ALL

SELECT
    'clean_order_items',
    SUM(order_item_id_missing_flag + order_item_id_invalid_flag
        + price_missing_flag + price_invalid_flag
        + freight_missing_flag + freight_invalid_flag)
FROM clean_order_items

UNION ALL

SELECT
    'clean_order_payments',
    SUM(payment_sequential_missing_flag + payment_sequential_invalid_flag
        + installments_missing_flag + installments_invalid_flag
        + payment_value_missing_flag + payment_value_invalid_flag)
FROM clean_order_payments

UNION ALL

SELECT
    'clean_products',
    SUM(category_missing_flag + name_length_missing_flag
        + description_length_missing_flag + photos_missing_flag
        + weight_invalid_flag + zero_weight_flag)
FROM clean_products

UNION ALL

SELECT
    'clean_customers',
    SUM(customer_id_missing_flag + customer_unique_id_missing_flag
        + zip_missing_flag + city_missing_flag + state_missing_flag)
FROM clean_customers

UNION ALL

SELECT
    'clean_sellers',
    SUM(seller_id_missing_flag + zip_missing_flag
        + city_missing_flag + state_missing_flag)
FROM clean_sellers

UNION ALL

SELECT
    'clean_order_reviews',
    SUM(invalid_score_flag)
FROM clean_order_reviews

UNION ALL

SELECT
    'clean_geolocation',
    SUM(zip_missing_flag + latitude_missing_flag
        + longitude_missing_flag + latitude_invalid_flag
        + longitude_invalid_flag + outside_brazil_approx_flag)
FROM clean_geolocation;


-- Check order dates and missing timestamps
SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL) AS missing_approval,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    SUM(carrier_before_approval_flag) AS carrier_date_anomalies,
    SUM(delivery_before_carrier_flag) AS delivery_date_anomalies
FROM clean_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Review product-category and weight limitations
SELECT
    product_category_name,
    COUNT(*) AS product_count,
    SUM(zero_weight_flag) AS zero_weight_products,
    SUM(weight_invalid_flag) AS invalid_weight_products
FROM clean_products
GROUP BY product_category_name
HAVING SUM(zero_weight_flag) > 0
    OR SUM(weight_invalid_flag) > 0
    OR product_category_name = 'Uncategorized'
ORDER BY product_count DESC;



