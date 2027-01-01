SELECT VERSION();
SHOW DATABASES;
SELECT
    USER() AS connected_user,
    DATABASE() AS selected_database,
    @@hostname AS server_hostname,
    @@port AS server_port,
    VERSION() AS mysql_version;
    
/* PROJECT STARTS */

CREATE DATABASE IF NOT EXISTS olist_ecommerce
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_ai_ci;

show databases;

USE olist_ecommerce;

SELECT DATABASE();

SHOW TABLES;

USE olist_ecommerce;

CREATE TABLE stg_customers (
    customer_id VARCHAR(64),
    customer_unique_id VARCHAR(64),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

desc table stg_customers;

USE olist_ecommerce;

SELECT COUNT(*) AS imported_rows
FROM stg_customers;

USE olist_ecommerce;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM stg_customers;

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = ON;

SHOW VARIABLES LIKE 'local_infile';

USE olist_ecommerce;

CREATE TABLE stg_customers_recovery
LIKE stg_customers;

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_customers_dataset.csv'
INTO TABLE stg_customers_recovery
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);

SELECT COUNT(*) AS recovery_rows
FROM stg_customers_recovery;

SELECT COUNT(*) AS missing_customers
FROM stg_customers_recovery r
LEFT JOIN stg_customers s
    ON r.customer_id = s.customer_id
WHERE s.customer_id IS NULL;

INSERT INTO stg_customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    r.customer_id,
    r.customer_unique_id,
    r.customer_zip_code_prefix,
    r.customer_city,
    r.customer_state
FROM stg_customers_recovery r
LEFT JOIN stg_customers s
    ON r.customer_id = s.customer_id
WHERE s.customer_id IS NULL;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM stg_customers;


-- 2nd TABLE IMPORTING  ( ITS 2ND METHOD ROF IMPORTING USING LOCAL_INFILE)

CREATE TABLE stg_geolocation (                           -- CREATE TABLE
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat VARCHAR(30),
    geolocation_lng VARCHAR(30),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE                          -- LOAD INTO THE TABLE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_geolocation_dataset.csv'
INTO TABLE stg_geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
);

SELECT COUNT(*) AS total_geolocation_records          -- VERIFY 
FROM stg_geolocation;

SELECT *                                              -- INSPECT SAMPLE RECORD
FROM stg_geolocation
LIMIT 10;

-- 3RD TABLE

USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS stg_orders (                           -- CREATE TABLE
    order_id VARCHAR(64),
    customer_id VARCHAR(64),
    order_status VARCHAR(30),
    order_purchase_timestamp VARCHAR(30),
    order_approved_at VARCHAR(30),
    order_delivered_carrier_date VARCHAR(30),
    order_delivered_customer_date VARCHAR(30),
    order_estimated_delivery_date VARCHAR(30)
);

LOAD DATA LOCAL INFILE                                             -- LOAD TABLE USING LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_orders_dataset.csv'
INTO TABLE stg_orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
);

SELECT COUNT(*) AS total_orders                 -- VERIFY COUNT
FROM stg_orders;

SELECT *                                         -- INSPECT RECORD
FROM stg_orders
LIMIT 10;

SELECT                                        -- different order statuses:
    order_status,
    COUNT(*) AS order_count
FROM stg_orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 4TH TABLE

USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS stg_order_items (
    order_id VARCHAR(64),
    order_item_id VARCHAR(20),
    product_id VARCHAR(64),
    seller_id VARCHAR(64),
    shipping_limit_date VARCHAR(30),
    price VARCHAR(30),
    freight_value VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_order_items_dataset.csv'
INTO TABLE stg_order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);

SELECT COUNT(*) AS total_order_items          -- VERIFY COUNT
FROM stg_order_items;

SELECT *                        -- Inspect records
FROM stg_order_items
LIMIT 10;

SELECT                          -- calculate preliminary totals
    COUNT(*) AS total_items,
    COUNT(DISTINCT order_id) AS distinct_orders,
    ROUND(SUM(CAST(price AS DECIMAL(12,2))), 2) AS total_item_price,
    ROUND(SUM(CAST(freight_value AS DECIMAL(12,2))), 2) AS total_freight
FROM stg_order_items;

-- 5TH TABLE

USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS stg_order_payments (
    order_id VARCHAR(64),
    payment_sequential VARCHAR(20),
    payment_type VARCHAR(50),
    payment_installments VARCHAR(20),
    payment_value VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_order_payments_dataset.csv'
INTO TABLE stg_order_payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);

SELECT COUNT(*) AS total_payment_records
FROM stg_order_payments;

SELECT                                     -- INSPECT PAYMENT RECORD
    payment_type,
    COUNT(*) AS payment_records,
    ROUND(SUM(CAST(payment_value AS DECIMAL(12,2))), 2) AS total_payment_value
FROM stg_order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

SELECT *
FROM stg_order_payments
LIMIT 10;



USE olist_ecommerce;                    -- FEW WARNINGS IN WHILE IMPORTING SO WE CHANGED TABLE AGIN LATER FOR THIS PARTICULAR TABLE 

CREATE TABLE IF NOT EXISTS stg_order_reviews (
    review_id VARCHAR(64),
    order_id VARCHAR(64),
    review_score VARCHAR(10),
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date VARCHAR(30),
    review_answer_timestamp VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_order_reviews_dataset.csv'
INTO TABLE stg_order_reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);

SELECT COUNT(*) AS total_reviews
FROM stg_order_reviews;

SELECT *
FROM stg_order_reviews
WHERE review_creation_date NOT REGEXP
'^[0-9]{4}-[0-9]{2}-[0-9]{2}'
   OR review_creation_date IS NULL;
   
SELECT *
FROM stg_order_reviews
WHERE review_id IS NULL
   OR review_id = ''
   OR order_id IS NULL
   OR order_id = '';
   
   
-- REDOING THIS TABLE

CREATE TABLE stg_order_reviews_fixed (
    review_id VARCHAR(64),
    order_id VARCHAR(64),
    review_score VARCHAR(10),
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date VARCHAR(30),
    review_answer_timestamp VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_order_reviews_dataset.csv'
INTO TABLE stg_order_reviews_fixed
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);

SELECT COUNT(*) AS total_reviews
FROM stg_order_reviews_fixed;

SHOW WARNINGS;

SELECT *
FROM stg_order_reviews_fixed
WHERE review_id = '636b237e87574ba29654deaba9eb9797';

SELECT
    (SELECT COUNT(*) FROM stg_order_reviews) AS old_rows,
    (SELECT COUNT(*) FROM stg_order_reviews_fixed) AS new_rows;
    
SELECT COUNT(*) AS total_reviews
FROM stg_order_reviews_fixed;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids
FROM stg_order_reviews_fixed;

SELECT *
FROM stg_order_reviews_fixed
WHERE review_score IS NULL
   OR TRIM(review_score) = ''
   OR review_score NOT IN ('1', '2', '3', '4', '5');
   
SELECT *
FROM stg_order_reviews_fixed
WHERE review_id = '636b237e87574ba29654deaba9eb9797';



USE olist_ecommerce;

CREATE TABLE IF NOT EXISTS stg_products (
    product_id VARCHAR(64),
    product_category_name VARCHAR(150),
    product_name_lenght VARCHAR(20),
    product_description_lenght VARCHAR(20),
    product_photos_qty VARCHAR(20),
    product_weight_g VARCHAR(30),
    product_length_cm VARCHAR(30),
    product_height_cm VARCHAR(30),
    product_width_cm VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_products_dataset.csv'
INTO TABLE stg_products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);

SELECT COUNT(*) AS total_products
FROM stg_products;

SELECT *
FROM stg_products
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_product_ids
FROM stg_products;




CREATE TABLE IF NOT EXISTS stg_sellers (
    seller_id VARCHAR(64),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/olist_sellers_dataset.csv'
INTO TABLE stg_sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);

SELECT COUNT(*) AS total_sellers
FROM stg_sellers;

SELECT *
FROM stg_sellers
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS unique_seller_ids,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids
FROM stg_sellers;



CREATE TABLE IF NOT EXISTS stg_category_translation (
    product_category_name VARCHAR(150),
    product_category_name_english VARCHAR(150)
);

LOAD DATA LOCAL INFILE
'C:/PATH_TO_PROJECT/Ecommerce_Sales_Analytics/data/raw/product_category_name_translation.csv'
INTO TABLE stg_category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    product_category_name,
    product_category_name_english
);

SELECT COUNT(*) AS total_categories
FROM stg_category_translation;

SELECT *
FROM stg_category_translation
LIMIT 15;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_category_name) AS unique_categories,
    SUM(
        product_category_name IS NULL
        OR TRIM(product_category_name) = ''
    ) AS missing_category_names
FROM stg_category_translation;



-- VERIFY ALL 9 TABLE RECORDS COUNT

SELECT 'Customers' AS dataset, COUNT(*) AS total_rows
FROM stg_customers

UNION ALL

SELECT 'Geolocation', COUNT(*)
FROM stg_geolocation

UNION ALL

SELECT 'Orders', COUNT(*)
FROM stg_orders

UNION ALL

SELECT 'Order Items', COUNT(*)
FROM stg_order_items

UNION ALL

SELECT 'Payments', COUNT(*)
FROM stg_order_payments

UNION ALL

SELECT 'Reviews', COUNT(*)
FROM stg_order_reviews_fixed

UNION ALL

SELECT 'Products', COUNT(*)
FROM stg_products

UNION ALL

SELECT 'Sellers', COUNT(*)
FROM stg_sellers

UNION ALL

SELECT 'Category Translation', COUNT(*)
FROM stg_category_translation;

-- CHECK PRIMARY IDENTIFIER QUALITY 

-- CUSTOMER CHECK
SELECT                                      
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_ids,
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_ids
FROM stg_customers;

-- ORDER CHECK
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_ids,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_ids
FROM stg_orders;

-- PRODUCTS CHECK
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_ids,
    SUM(product_id IS NULL OR TRIM(product_id) = '') AS missing_ids
FROM stg_products;

-- Sellers
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS unique_ids,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_ids
FROM stg_sellers;

-- Step 3: Check order statuses
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM stg_orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Step 4: Check review scores
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM stg_order_reviews_fixed
GROUP BY review_score
ORDER BY review_score;




