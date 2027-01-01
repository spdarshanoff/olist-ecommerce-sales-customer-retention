# Data Cleaning and Methodology – Olist E-commerce Analytics

## 1. Purpose

This document explains how the Olist source CSV files were imported, profiled, cleaned, modelled and analysed. It records the decisions made during the project so that the workflow is understandable and reproducible.

The detailed SQL is organised into four scripts:

| SQL file | Main purpose |
|---|---|
| `01_Database_Setup_and_Staging_Import.sql` | Database setup, staging-table creation, CSV imports and import checks. |
| `02_Data_Quality_Assessment.sql` | Completeness, validity, uniqueness, relationship and date-quality checks. |
| `03_Data_Cleaning_and_Data_Modeling.sql` | Clean-table creation, transformations, keys, constraints, indexes and validation. |
| `04_SQL_Business_Analysis_and_Final_Validation.sql` | Business analysis and final analytical checks. |

## 2. Tools and Environment

- MySQL 8.4.8 – relational database engine.
- MySQL Workbench – SQL development and data inspection.
- Power BI Desktop – report development.
- Power Query – imported-table inspection and data-type verification.
- DAX – report measures.

The MySQL database used in the project is `olist_ecommerce`.

## 3. Stage 1 – Raw Data Import

### 3.1 Database and staging layer

A MySQL database named `olist_ecommerce` was created using `utf8mb4` character encoding. Nine staging tables were created to receive the source CSV files.

The staging layer retained source values in import-friendly types, often as text for fields that would later require validation and conversion. This allowed data-quality checks to be performed before the clean tables were created.

### 3.2 Imported datasets and row counts

| Staging table | Source dataset | Imported rows |
|---|---|---:|
| `stg_customers` | Customers | 99,441 |
| `stg_geolocation` | Geolocation | 1,000,163 |
| `stg_orders` | Orders | 99,441 |
| `stg_order_items` | Order items | 112,650 |
| `stg_order_payments` | Order payments | 103,886 |
| `stg_order_reviews_fixed` | Order reviews | 99,224 |
| `stg_products` | Products | 32,951 |
| `stg_sellers` | Sellers | 3,095 |
| `stg_category_translation` | Category translation | 71 |

### 3.3 Import recovery notes

- The customer import was checked and recovered using a separate recovery table before missing customer records were inserted into the main staging table. The final customer staging count was 99,441.
- The first review import produced parsing warnings. A corrected re-import was performed into `stg_order_reviews_fixed`, and the fixed table with 99,224 records was used in the later workflow.
- `LOAD DATA LOCAL INFILE` was used for the CSV imports. File paths in the original working script refer to the project data directory on the development computer; these paths must be updated by another user before reproducing the import.

## 4. Stage 2 – Data Quality Assessment

Before cleaning, the staging tables were examined to understand the data and identify issues that could affect analysis.

### 4.1 Completeness checks

The assessment counted missing and blank values in key identifiers, dates, numeric attributes, location fields, product attributes and review text fields.

Examples included:

- Missing or blank customer, order, product, seller and payment identifiers.
- Missing product category and physical attributes.
- Missing review titles and messages.
- Blank order approval, carrier and customer-delivery timestamps.
- Missing customer and seller ZIP prefixes, cities and state codes.

### 4.2 Uniqueness and candidate-key checks

Candidate keys were tested before constraints were added:

- `order_id` for orders.
- (`order_id`, `order_item_id`) for order items.
- (`order_id`, `payment_sequential`) for payments.
- `product_id` for products.
- `customer_id` for customers.
- `seller_id` for sellers.
- Original category name for category translation.

Review IDs were investigated separately because repeated `review_id` values appeared in the source. They were not automatically treated as invalid duplicate review records.

### 4.3 Relationship checks

Left joins were used to identify unmatched records between:

- Orders and customers.
- Order items and orders.
- Order items and products.
- Order items and sellers.
- Payments and orders.
- Reviews and orders.

The six important relationships used later in the model had zero unmatched records in the final validation.

### 4.4 Order-date quality checks

The assessment checked blank timestamps and whether the sequence of timestamps was plausible:

- Approval before purchase: 0 records.
- Carrier hand-off before approval: 1,359 records.
- Customer delivery before carrier hand-off: 23 records.

The source also contained blank timestamps, including 160 approval timestamps, 1,783 carrier timestamps and 2,965 customer-delivery timestamps. These conditions were preserved as missing values and/or issue flags rather than silently replacing them with invented dates.

### 4.5 Other data-quality findings

- 610 product records had a missing or blank original category value.
- Four products had a zero source weight.
- Review titles and messages had substantial missingness (87,658 missing titles and 58,256 missing messages).
- ZIP prefixes were retained as text to preserve leading zeros.
- Geolocation coordinates were checked for numeric validity and against an approximate Brazil bounding box. The approximate boundary check flagged 29 records; this is a screening flag, not proof that every flagged coordinate is erroneous.

## 5. Stage 3 – Data Cleaning and Transformation

Nine clean tables were created from the staging layer. The transformations were performed in SQL so that the resulting data types and validation flags were available for downstream analysis.

### 5.1 Common cleaning patterns

The scripts applied the following patterns where appropriate:

- `TRIM()` to remove leading and trailing whitespace.
- `NULLIF(value, '')` to convert empty strings to `NULL`.
- `STR_TO_DATE()` to convert timestamp text into `DATETIME` values.
- `REGEXP` checks to validate numeric strings before casting.
- `CAST()` to convert validated values to integer, unsigned integer or decimal types.
- `UPPER()` and `LOWER()` to standardise selected state and city text fields.
- Explicit flag columns to retain evidence of missing, invalid or unusual source values.

### 5.2 Orders – `clean_orders`

- Trimmed order identifiers, customer identifiers and order status.
- Converted blank values to `NULL` where appropriate.
- Parsed purchase, approval, carrier, actual delivery and estimated delivery timestamps as `DATETIME`.
- Created flags for approval-before-purchase, carrier-before-approval and delivery-before-carrier conditions.
- Retained order rows and did not invent missing timestamps.

### 5.3 Order items – `clean_order_items`

- Trimmed order, product and seller identifiers.
- Validated `order_item_id` as an integer before converting it to an unsigned integer.
- Parsed `shipping_limit_date` as `DATETIME`.
- Validated `price` and `freight_value` as numeric strings before casting to `DECIMAL(10,2)`.
- Added missing and invalid flags for item sequence, price and freight values.
- Used (`order_id`, `order_item_id`) as the composite primary key.

### 5.4 Payments – `clean_order_payments`

- Trimmed the order identifier and payment type.
- Validated and converted payment sequence and instalment count to unsigned integers.
- Validated payment value and converted it to `DECIMAL(10,2)`.
- Added missing and invalid flags for payment sequence, instalments and payment value.
- Used (`order_id`, `payment_sequential`) as the composite primary key.

### 5.5 Products – `clean_products`

- Trimmed the product identifier.
- Standardised the category using this priority:
  1. English category translation when available.
  2. Original category name when no English translation is available.
  3. `Uncategorized` when the original category is missing or blank.
- Validated product-name length, description length and photo quantity as integer values.
- Validated weight and dimensions as numeric values before converting them to `DECIMAL(10,2)`.
- Added flags for missing category/name length/description length/photo quantity, invalid weight and zero weight.
- Used `product_id` as the primary key.

### 5.6 Customers – `clean_customers`

- Trimmed customer identifiers, unique customer identifiers, ZIP prefixes and city names.
- Standardised state codes to uppercase.
- Preserved ZIP prefixes as text.
- Added flags for missing customer ID, unique customer ID, ZIP prefix, city and state.
- Used `customer_id` as the primary key.
- Retained `customer_unique_id` separately for person-level retention analysis.

### 5.7 Sellers – `clean_sellers`

- Trimmed seller identifiers, ZIP prefixes and city names.
- Standardised state codes to uppercase.
- Preserved ZIP prefixes as text.
- Added flags for missing seller ID, ZIP prefix, city and state.
- Used `seller_id` as the primary key.

### 5.8 Reviews – `clean_order_reviews`

- Used the corrected review staging table, `stg_order_reviews_fixed`.
- Trimmed source review ID, order ID and comment fields.
- Accepted review scores only when they matched the range 1–5; invalid or missing values became `NULL` and were flagged.
- Parsed review creation and answer timestamps as `DATETIME`.
- Added `invalid_score_flag`.
- Added a surrogate `review_row_id` as an auto-increment primary key because `review_id` was repeated in the source.
- Preserved review rows rather than assuming repeated `review_id` values were automatically duplicate records.

### 5.9 Geolocation – `clean_geolocation`

- Trimmed ZIP prefixes and preserved them as text.
- Validated latitude and longitude strings before casting to `DECIMAL(12,8)`.
- Standardised city values to lowercase and state codes to uppercase.
- Added flags for missing ZIP, latitude and longitude; invalid latitude and longitude; and coordinates outside the approximate Brazil bounding box.
- Added `geolocation_row_id` as an auto-increment primary key because ZIP prefixes repeat.

### 5.10 Category translation – `clean_category_translation`

- Trimmed original category names and English translations.
- Converted blank values to `NULL`.
- Used the original category name as the primary key after uniqueness checks.
- Retained the table as the translation reference used during product cleaning.

## 6. Primary Keys, Foreign Keys and Indexes

### 6.1 Primary keys

Primary keys were applied after candidate-key and null checks:

- `clean_orders(order_id)`
- `clean_order_items(order_id, order_item_id)`
- `clean_order_payments(order_id, payment_sequential)`
- `clean_products(product_id)`
- `clean_customers(customer_id)`
- `clean_sellers(seller_id)`
- `clean_order_reviews(review_row_id)`
- `clean_geolocation(geolocation_row_id)`
- `clean_category_translation(product_category_name)`

### 6.2 Foreign keys

Six foreign-key constraints were defined:

1. `clean_orders.customer_id` → `clean_customers.customer_id`
2. `clean_order_items.order_id` → `clean_orders.order_id`
3. `clean_order_items.product_id` → `clean_products.product_id`
4. `clean_order_items.seller_id` → `clean_sellers.seller_id`
5. `clean_order_payments.order_id` → `clean_orders.order_id`
6. `clean_order_reviews.order_id` → `clean_orders.order_id`

### 6.3 Index statements

The SQL script includes index statements for commonly analysed fields:

- Order purchase timestamp.
- Customer unique ID.
- Product category.
- Payment type.
- Review score.

The live database's index state should be confirmed with `SHOW INDEX` rather than assuming an index statement executed successfully in every environment.

## 7. Stage 3 Validation Results

The final checks compared staging and clean row counts, tested candidate keys and checked unmatched relationship records.

| Table | Staging rows | Clean rows |
|---|---:|---:|
| Orders | 99,441 | 99,441 |
| Order items | 112,650 | 112,650 |
| Payments | 103,886 | 103,886 |
| Products | 32,951 | 32,951 |
| Customers | 99,441 | 99,441 |
| Sellers | 3,095 | 3,095 |
| Reviews | 99,224 | 99,224 |
| Geolocation | 1,000,163 | 1,000,163 |
| Category translation | 71 | 71 |

The candidate keys used for the clean model were validated with no duplicate groups, and the six important foreign-key relationships had zero unmatched records in the final checks.

**Validation does not mean every source-data issue was removed.** Missing optional attributes, repeated source review IDs and flagged timestamp/coordinate anomalies were retained or documented where appropriate.

## 8. Stage 4 – SQL Business Analysis Method

The SQL analysis used joins, aggregations, conditional logic, date functions, subqueries, grouping, ranking and window-function patterns where appropriate to answer business questions.

The 44 business-analysis queries covered:

- Order-status distribution.
- Delivered product sales and freight revenue.
- Payment values associated with delivered orders.
- Product sales by order status.
- Average order value and freight per delivered order.
- Monthly, yearly and quarterly sales trends and month-over-month growth.
- Top sales months.
- Category revenue, item quantities and product performance.
- Freight by category.
- Customer and state-level sales.
- Customer purchase frequency and repeat-customer analysis.
- Repeat-purchase sales contribution and time between purchases.
- Payment methods, contribution percentages and instalment groupings.
- Delivery time, late delivery, delays by month and state.
- Review-score distribution and average satisfaction measures.
- Review scores by order status and delivery performance.
- Combined business KPI summaries and final integrity checks.

## 9. Stage 5 – Power BI Method

The nine clean MySQL tables were imported into Power BI Desktop. Power Query was used to inspect imported columns and verify data types before loading the model.

The initial Power BI model contained six active relationships corresponding to the core order/customer/item/product/seller/payment/review structure. The category translation and geolocation tables remained disconnected in the initial report model.

Eighteen main DAX measures were created for sales, orders, customer retention, delivery, reviews and payments. Their key outputs were compared with SQL results.

The report contains three pages:

1. `01 - Executive Overview`
2. `02 - Sales & Product Analysis`
3. `03 - Customer Behaviour & Satisfaction`

## 10. Important Analytical Methodology Rules

### Customer identity

Use `customer_unique_id` for person-level customer counts and repeat-purchase classification. `customer_id` identifies the order-level customer record and is not the appropriate identifier for deduplicating people across orders.

### Sales and payment grain

Product sales are calculated from order-item rows. Payment value is calculated from payment records. Because both tables can contain multiple rows per order, do not join them directly at raw row level and sum both amounts without first aggregating to a suitable common grain.

### Delivered-order scope

Many headline sales and operational metrics are deliberately scoped to orders with `order_status = 'delivered'`. The filter must be applied consistently when comparing SQL and Power BI measures.

### Delivery-rate denominator

The delivery split uses delivered orders with both actual and estimated customer-delivery timestamps. It therefore uses 96,470 orders, not all 96,478 delivered orders.

### Review records

The cleaned review table uses a surrogate row identifier because source `review_id` values repeat. Review-record counts and distinct review-ID counts answer different questions.

### Time-period interpretation

2016 and 2018 are partial years in the available data. Full-year comparisons should not treat these periods as equivalent to 2017.

### Association versus causation

Differences in review scores between late and on-time/early orders describe an association in the observed records. They do not prove that delivery timing alone caused the review-score difference.

## 11. Reproduction Notes

The SQL scripts are organised by project stage, but they represent the development workflow, including diagnostic checks and corrective statements. They should not all be blindly executed against an already-built database.

To reproduce the project in a fresh environment:

1. Obtain the Olist source datasets from the original dataset provider.
2. Update the `LOAD DATA LOCAL INFILE` paths for the local machine.
3. Review MySQL local-infile configuration and permissions.
4. Run the scripts in project-stage order against a fresh database.
5. Review any environment-specific or corrective `ALTER TABLE` statements before re-running them.
6. Validate all row counts, constraints and key metrics before connecting Power BI.

The original working SQL contains computer-specific local file paths. Those paths should be replaced with local placeholders or setup instructions before publishing the scripts publicly.

---

*This methodology document records the workflow actually used in this project. It should be updated if the database schema, SQL scripts or Power BI model changes.*
