# Data Dictionary – Olist E-commerce Analytics

## 1. Purpose

This document describes the nine cleaned MySQL tables used in the Olist E-commerce Sales & Customer Retention Analytics project. It explains each table's grain, important columns, keys and relationships so that the SQL and Power BI analysis can be understood and maintained.

The row counts below are the validated clean-table counts from the project workflow. The clean tables retained the same number of rows as their corresponding staging tables.

## 2. Clean Table Summary

| Clean table | Rows | What one row represents | Primary key |
|---|---:|---|---|
| `clean_orders` | 99,441 | One order | `order_id` |
| `clean_order_items` | 112,650 | One item line within an order | (`order_id`, `order_item_id`) |
| `clean_order_payments` | 103,886 | One payment record within an order | (`order_id`, `payment_sequential`) |
| `clean_products` | 32,951 | One product | `product_id` |
| `clean_customers` | 99,441 | One customer/order-level customer record | `customer_id` |
| `clean_sellers` | 3,095 | One seller | `seller_id` |
| `clean_order_reviews` | 99,224 | One review record as retained in the source import | `review_row_id` |
| `clean_geolocation` | 1,000,163 | One source geolocation record | `geolocation_row_id` |
| `clean_category_translation` | 71 | One original category-name translation | `product_category_name` |

**Important grain distinction:** orders, order items, payments and reviews are not at the same level of detail. One order can contain multiple item lines, payment records and review records. Calculations must respect the grain of the table being analysed.

## 3. Table-by-Table Dictionary

### 3.1 `clean_orders`

**Purpose:** Stores the order-level record, its customer link, status and important purchase/delivery timestamps.

**Grain:** One row per `order_id`.

| Column | Type / key | Description |
|---|---|---|
| `order_id` | `VARCHAR(64)`; PK | Unique order identifier. |
| `customer_id` | `VARCHAR(64)`; FK, indexed | Customer record associated with the order. |
| `order_status` | `VARCHAR(30)` | Order lifecycle status, such as delivered, shipped or canceled. |
| `order_purchase_timestamp` | `DATETIME`; indexed | Timestamp when the order was placed. |
| `order_approved_at` | `DATETIME` | Timestamp when the order was approved. |
| `order_delivered_carrier_date` | `DATETIME` | Timestamp when the order was handed to the carrier. |
| `order_delivered_customer_date` | `DATETIME` | Actual customer delivery timestamp. |
| `order_estimated_delivery_date` | `DATETIME` | Estimated customer delivery timestamp. |
| `approval_before_purchase_flag` | `INT` | Flags an approval timestamp earlier than the purchase timestamp. |
| `carrier_before_approval_flag` | `INT` | Flags a carrier hand-off timestamp earlier than approval. |
| `delivery_before_carrier_flag` | `INT` | Flags customer delivery earlier than carrier hand-off. |

**Common analytical use:** order counts, order-status analysis, monthly sales grouping through the purchase timestamp, delivery-time calculations and late-delivery classification.

### 3.2 `clean_order_items`

**Purpose:** Stores the products included in each order, the seller, item price and freight charge.

**Grain:** One row per order item line.

| Column | Type / key | Description |
|---|---|---|
| `order_id` | `VARCHAR(64)`; PK component, FK | Parent order identifier. |
| `order_item_id` | `BIGINT UNSIGNED`; PK component | Item sequence number within an order. |
| `product_id` | `VARCHAR(64)`; FK, indexed | Product associated with the item line. |
| `seller_id` | `VARCHAR(64)`; FK, indexed | Seller associated with the item line. |
| `shipping_limit_date` | `DATETIME` | Shipping deadline recorded for the item. |
| `price` | `DECIMAL(10,2)` | Item/product price in Brazilian Real (R$). |
| `freight_value` | `DECIMAL(10,2)` | Freight charge associated with the item, in R$. |
| `order_item_id_missing_flag` | `INT` | Indicates a missing item sequence value in the source. |
| `order_item_id_invalid_flag` | `INT` | Indicates a non-integer item sequence value in the source. |
| `price_missing_flag` | `INT` | Indicates a missing source price. |
| `price_invalid_flag` | `INT` | Indicates a source price that failed numeric validation. |
| `freight_missing_flag` | `INT` | Indicates a missing source freight value. |
| `freight_invalid_flag` | `INT` | Indicates a source freight value that failed numeric validation. |

**Common analytical use:** product sales, freight revenue, item quantity, category performance through `product_id`, and seller/product analysis.

**Important:** A row is an item line, not necessarily a unique product. Count rows or item sequence records when measuring item-line quantity; use distinct `product_id` when measuring distinct products.

### 3.3 `clean_order_payments`

**Purpose:** Stores payment records associated with orders.

**Grain:** One row per payment sequence within an order.

| Column | Type / key | Description |
|---|---|---|
| `order_id` | `VARCHAR(64)`; PK component, FK | Parent order identifier. |
| `payment_sequential` | `BIGINT UNSIGNED`; PK component | Sequence number of the payment record within an order. |
| `payment_type` | `VARCHAR(50)`; indexed | Payment method/type, such as credit card, boleto, voucher or debit card. |
| `payment_installments` | `BIGINT UNSIGNED` | Number of instalments recorded for the payment. |
| `payment_value` | `DECIMAL(10,2)` | Payment record value in Brazilian Real (R$). |
| `payment_sequential_missing_flag` | `INT` | Indicates a missing payment sequence. |
| `payment_sequential_invalid_flag` | `INT` | Indicates a non-integer payment sequence. |
| `installments_missing_flag` | `INT` | Indicates missing instalment information. |
| `installments_invalid_flag` | `INT` | Indicates invalid instalment information. |
| `payment_value_missing_flag` | `INT` | Indicates a missing payment value. |
| `payment_value_invalid_flag` | `INT` | Indicates a payment value that failed numeric validation. |

**Common analytical use:** payment value by method, payment-method share, instalment analysis and payment totals for delivered orders.

**Important:** Payment rows are not necessarily one-to-one with orders. Do not join this table directly to order items and sum both fact values in the multiplied result.

### 3.4 `clean_products`

**Purpose:** Stores product category and descriptive/dimensional attributes.

**Grain:** One row per product.

| Column | Type / key | Description |
|---|---|---|
| `product_id` | `VARCHAR(64)`; PK | Unique product identifier. |
| `product_category_name` | `VARCHAR(150)`; indexed, NOT NULL | Resolved category label: English translation when available, otherwise original category, otherwise `Uncategorized`. |
| `product_name_length` | `BIGINT UNSIGNED` | Product-name length from the source. |
| `product_description_length` | `BIGINT UNSIGNED` | Product-description length from the source. |
| `product_photos_qty` | `BIGINT UNSIGNED` | Number of product photos recorded. |
| `product_weight_g` | `DECIMAL(10,2)` | Product weight in grams. |
| `product_length_cm` | `DECIMAL(10,2)` | Product length in centimetres. |
| `product_height_cm` | `DECIMAL(10,2)` | Product height in centimetres. |
| `product_width_cm` | `DECIMAL(10,2)` | Product width in centimetres. |
| `category_missing_flag` | `INT` | Indicates that the original product category was missing. |
| `name_length_missing_flag` | `INT` | Indicates missing product-name length. |
| `description_length_missing_flag` | `INT` | Indicates missing description length. |
| `photos_missing_flag` | `INT` | Indicates missing photo quantity. |
| `weight_invalid_flag` | `INT` | Indicates a non-numeric source weight. |
| `zero_weight_flag` | `INT` | Indicates a source weight equal to zero. |

**Common analytical use:** product-category revenue and quantity analysis through the product relationship, and examination of product-attribute completeness.

### 3.5 `clean_customers`

**Purpose:** Stores customer record identifiers and customer location attributes.

**Grain:** One customer record associated with an order in the source model. Multiple `customer_id` records can map to the same real-world customer identifier.

| Column | Type / key | Description |
|---|---|---|
| `customer_id` | `VARCHAR(64)`; PK | Customer record identifier used by orders. |
| `customer_unique_id` | `VARCHAR(64)`; indexed | Identifier used to recognise the same customer across multiple customer records. Use this for repeat-customer analysis. |
| `customer_zip_code_prefix` | `VARCHAR(10)` | Customer ZIP-code prefix. Kept as text to preserve leading zeros. |
| `customer_city` | `VARCHAR(100)` | Customer city, trimmed and retained in the cleaned table. |
| `customer_state` | `VARCHAR(10)` | Customer state code, standardised to uppercase. |
| `customer_id_missing_flag` | `INT` | Indicates missing customer record ID. |
| `customer_unique_id_missing_flag` | `INT` | Indicates missing unique customer identifier. |
| `zip_missing_flag` | `INT` | Indicates missing ZIP prefix. |
| `city_missing_flag` | `INT` | Indicates missing city. |
| `state_missing_flag` | `INT` | Indicates missing state. |

**Common analytical use:** unique customer counts, repeat-customer analysis and buyer geography.

**Important:** `customer_id` and `customer_unique_id` have different meanings. Do not use `customer_id` as the person-level identifier for retention metrics.

### 3.6 `clean_sellers`

**Purpose:** Stores seller identifiers and seller location attributes.

**Grain:** One row per seller.

| Column | Type / key | Description |
|---|---|---|
| `seller_id` | `VARCHAR(64)`; PK | Unique seller identifier. |
| `seller_zip_code_prefix` | `VARCHAR(10)` | Seller ZIP-code prefix, retained as text. |
| `seller_city` | `VARCHAR(100)` | Seller city. |
| `seller_state` | `VARCHAR(10)` | Seller state code, standardised to uppercase. |
| `seller_id_missing_flag` | `INT` | Indicates missing seller identifier. |
| `zip_missing_flag` | `INT` | Indicates missing seller ZIP prefix. |
| `city_missing_flag` | `INT` | Indicates missing seller city. |
| `state_missing_flag` | `INT` | Indicates missing seller state. |

**Common analytical use:** seller geography and item-level seller analysis.

### 3.7 `clean_order_reviews`

**Purpose:** Stores customer review records linked to orders.

**Grain:** One retained review row. The source `review_id` is not guaranteed to be unique in this dataset, so a surrogate row key is used.

| Column | Type / key | Description |
|---|---|---|
| `review_row_id` | `BIGINT UNSIGNED`; auto-increment PK | Surrogate identifier created to uniquely identify each retained review row. |
| `review_id` | `VARCHAR(64)` | Source review identifier. It can repeat and must not be assumed unique. |
| `order_id` | `VARCHAR(64)`; FK, indexed | Order associated with the review record. |
| `review_score` | `BIGINT UNSIGNED` | Validated review score from 1 to 5; invalid source values are converted to `NULL`. |
| `review_comment_title` | `LONGTEXT` | Review title/comment heading. |
| `review_comment_message` | `LONGTEXT` | Review message text. |
| `review_creation_date` | `DATETIME` | Review creation timestamp. |
| `review_answer_timestamp` | `DATETIME` | Review answer timestamp. |
| `invalid_score_flag` | `INT` | Indicates a missing or invalid source score. |

**Common analytical use:** average review score, score distribution, five-star and negative review counts, and review analysis by order/delivery grouping.

**Important:** Count review rows using `review_row_id`/row count when the metric is total review records. Do not use `DISTINCTCOUNT(review_id)` unless the business question specifically asks for distinct source review IDs.

### 3.8 `clean_geolocation`

**Purpose:** Stores ZIP-prefix-level geographic records and validated coordinates.

**Grain:** One retained source geolocation record. ZIP prefixes repeat, so this is not one row per unique ZIP prefix.

| Column | Type / key | Description |
|---|---|---|
| `geolocation_row_id` | `BIGINT UNSIGNED`; auto-increment PK | Surrogate identifier for each geolocation record. |
| `geolocation_zip_code_prefix` | `VARCHAR(10)` | ZIP-code prefix, retained as text. |
| `geolocation_lat` | `DECIMAL(12,8)` | Validated latitude. |
| `geolocation_lng` | `DECIMAL(12,8)` | Validated longitude. |
| `geolocation_city` | `VARCHAR(100)` | City, standardised to lowercase. |
| `geolocation_state` | `VARCHAR(10)` | State code, standardised to uppercase. |
| `zip_missing_flag` | `INT` | Indicates missing ZIP prefix. |
| `latitude_missing_flag` | `INT` | Indicates missing latitude. |
| `longitude_missing_flag` | `INT` | Indicates missing longitude. |
| `latitude_invalid_flag` | `INT` | Indicates a latitude that failed numeric validation. |
| `longitude_invalid_flag` | `INT` | Indicates a longitude that failed numeric validation. |
| `outside_brazil_approx_flag` | `INT` | Flags coordinates outside the approximate Brazil bounding box used in the assessment. |

**Common analytical use:** geographic enrichment after aggregation or creation of an appropriate location lookup. This table was kept disconnected from the initial Power BI model because of its size and repeated ZIP prefixes.

### 3.9 `clean_category_translation`

**Purpose:** Stores the source category name and its English translation.

**Grain:** One row per original category name.

| Column | Type / key | Description |
|---|---|---|
| `product_category_name` | `VARCHAR(150)`; PK | Original category key from the translation source. |
| `product_category_name_english` | `VARCHAR(150)` | English category label. |

**Common analytical use:** category translation reference during product cleaning.

**Important modelling note:** `clean_products.product_category_name` was resolved to the English category where a translation was available, with original category and `Uncategorized` fallbacks. The translation table key remains the original category name. Do not create a relationship between these columns unless the key values are first made compatible.

## 4. Primary Keys and Foreign-Key Relationships

### Primary keys

| Table | Primary key |
|---|---|
| `clean_orders` | `order_id` |
| `clean_order_items` | (`order_id`, `order_item_id`) |
| `clean_order_payments` | (`order_id`, `payment_sequential`) |
| `clean_products` | `product_id` |
| `clean_customers` | `customer_id` |
| `clean_sellers` | `seller_id` |
| `clean_order_reviews` | `review_row_id` |
| `clean_geolocation` | `geolocation_row_id` |
| `clean_category_translation` | `product_category_name` |

### Six foreign-key relationships established in MySQL

| Child table / column | Referenced table / column | Meaning |
|---|---|---|
| `clean_orders.customer_id` | `clean_customers.customer_id` | Each order references its customer record. |
| `clean_order_items.order_id` | `clean_orders.order_id` | Each item line belongs to an order. |
| `clean_order_items.product_id` | `clean_products.product_id` | Each item line references a product. |
| `clean_order_items.seller_id` | `clean_sellers.seller_id` | Each item line references a seller. |
| `clean_order_payments.order_id` | `clean_orders.order_id` | Each payment record belongs to an order. |
| `clean_order_reviews.order_id` | `clean_orders.order_id` | Each review record references an order. |

The category translation table and geolocation table were not part of these six foreign-key constraints.

## 5. Power BI Model Notes

The Power BI model used these six active relationships:

- Order items to orders: many-to-one, single direction.
- Order items to products: many-to-one, single direction.
- Order items to sellers: many-to-one, single direction.
- Payments to orders: many-to-one, single direction.
- Reviews to orders: many-to-one, single direction.
- Orders to customers: one-to-one, both-direction filtering in the user's current model.

The category translation and geolocation tables remained disconnected in the initial report model.

## 6. Metric Grain and Double-Counting Warnings

1. **Order counts:** use distinct `order_id` from the order-level table for order counts.
2. **Item quantities:** use order-item rows or item sequence records, not distinct product IDs unless counting distinct products.
3. **Customer retention:** use distinct `customer_unique_id` for person-level customer counts.
4. **Review totals:** count retained review rows; `review_id` repeats in the source data.
5. **Payment totals:** sum `payment_value` at payment-record grain and apply the appropriate order filter.
6. **Avoid fact-to-fact multiplication:** do not directly combine order-item and payment facts at row level and sum both measures without first aggregating to a common grain.
7. **Currency:** product price, freight and payment value are in Brazilian Real (R$).

---

*This dictionary describes the cleaned schema created in the project SQL scripts. If a column is changed later in MySQL, update this document to match the live schema.*
