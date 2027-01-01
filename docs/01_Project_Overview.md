# Olist E-commerce Sales & Customer Retention Analytics

## 1. Project Overview

This project analyses the Brazilian Olist e-commerce marketplace dataset to understand sales performance, product and category performance, customer purchasing behaviour, payment patterns, delivery operations, and customer satisfaction.

The project follows an end-to-end data analytics workflow: importing raw CSV files into MySQL, assessing data quality, preparing cleaned relational tables, performing SQL-based business analysis, and presenting the results in an interactive three-page Power BI report.

**Project domain:** E-commerce / Retail Analytics  
**Primary tools:** MySQL 8.4.8, MySQL Workbench, Power BI Desktop, SQL, DAX and Power Query  
**Currency:** Brazilian Real (R$)

## 2. Business Context and Problem Statement

An e-commerce business generates data across orders, order items, customers, products, sellers, payments, reviews and delivery events. Looking at these records separately makes it difficult to understand overall business performance or identify areas that may need attention.

The project addresses this analytical problem by bringing the available datasets into a structured relational database, checking and preparing the data, and analysing the information from several business perspectives.

The analysis focuses on questions such as:

- How much product revenue was generated from delivered orders?
- How do sales and freight revenue change over time?
- Which product categories and customer states contribute the most revenue?
- How many customers made repeat purchases during the observed dataset period?
- Which payment methods account for the largest share of payment value?
- How long did delivered orders take to reach customers, and what share arrived late?
- What does the customer review-score distribution show?
- How do average review scores differ between on-time/early and late deliveries?

## 3. Project Objectives

The main objectives are to:

1. Import the Olist CSV datasets into MySQL staging tables.
2. Assess data completeness, uniqueness, validity and relationships before analysis.
3. Create cleaned tables with appropriate data types, standardised values and data-quality flags.
4. Establish and validate primary-key and foreign-key relationships where appropriate.
5. Use SQL to answer business questions about sales, products, customers, payments, delivery and reviews.
6. Build an interactive Power BI report with clearly organised business-focused pages.
7. Validate key Power BI measures against the corresponding SQL analysis.
8. Communicate findings, assumptions and limitations in a portfolio-ready format.

## 4. Dataset Description

The project uses the Brazilian Olist e-commerce public dataset obtained from Kaggle. It contains nine CSV datasets representing different parts of the marketplace process.

| Dataset area | Main information | Imported row count |
|---|---|---:|
| Customers | Customer records, unique customer identifiers and customer location | 99,441 |
| Geolocation | ZIP-code prefixes and geographic coordinates | 1,000,163 |
| Orders | Order status and purchase, approval and delivery timestamps | 99,441 |
| Order items | Products, sellers, item prices and freight values within orders | 112,650 |
| Payments | Payment methods, sequential payment records, instalments and values | 103,886 |
| Reviews | Review scores, comments and review timestamps | 99,224 |
| Products | Product categories and product attributes | 32,951 |
| Sellers | Seller identifiers and seller location | 3,095 |
| Category translation | Original product-category names and English translations | 71 |

The dataset covers activity across 2016–2018. The first and last calendar years are partial years in the available data, so annual comparisons need to be interpreted with that limitation in mind.

## 5. Tools and Technologies

| Tool / technology | How it was used |
|---|---|
| MySQL 8.4.8 | Database engine used to store staging and cleaned tables and execute SQL analysis. |
| MySQL Workbench | SQL development environment used to create tables, import data, run queries and validate results. |
| SQL | Used for data profiling, data cleaning, relational modelling checks and business analysis. |
| Power BI Desktop | Used to build the interactive three-page analytics report. |
| Power Query | Used to inspect imported tables and verify data types before loading them into the Power BI model. |
| DAX | Used to create measures for sales, orders, retention, delivery, reviews and payments. |

## 6. Project Workflow

### Stage 1 – Data Import

Nine source CSV files were imported into MySQL staging tables. The staging layer was retained as the raw-import reference for subsequent checks and transformations. The review dataset required a corrected re-import, and the fixed review staging table was used in the later workflow.

### Stage 2 – Data Quality Assessment

The staging data was examined for missing and blank values, duplicate identifiers, invalid numeric values, unexpected categories, unmatched relationships, date anomalies and unusual geographic coordinates. Candidate keys and relationships were assessed before creating the cleaned model.

### Stage 3 – Data Cleaning and Relational Modelling

Nine cleaned tables were created:

- `clean_orders`
- `clean_order_items`
- `clean_order_payments`
- `clean_products`
- `clean_customers`
- `clean_sellers`
- `clean_order_reviews`
- `clean_geolocation`
- `clean_category_translation`

Cleaning included trimming text, converting blank values to `NULL` where appropriate, parsing timestamps, validating numeric values, standardising category values and adding data-quality flags. Primary keys and relevant foreign-key relationships were added and checked. The clean-table row counts were compared with the corresponding staging-table row counts.

### Stage 4 – SQL Business Analysis

A set of 44 SQL business-analysis queries was completed. The analysis covered order-status distribution, product sales, freight, order value, monthly trends, category performance, geographic sales, customer retention, payment methods, delivery performance and review scores. Results were interpreted in business terms and checked through final validation queries.

### Stage 5 – Power BI Reporting

The nine cleaned MySQL tables were imported into Power BI. Their data types were inspected in Power Query, and relationships were created in the Power BI model. Eighteen main DAX measures were created and compared with the SQL findings.

The final report is organised into three pages:

1. **01 - Executive Overview:** high-level sales, order, customer, delivery and payment indicators, with summary trends and breakdowns.
2. **02 - Sales & Product Analysis:** yearly and monthly sales analysis, category revenue and item quantity, and sales by customer state.
3. **03 - Customer Behaviour & Satisfaction:** customer retention, payment patterns, delivery performance and review-score analysis.

## 7. Selected Business Findings

The following results were produced during the SQL business analysis and used as validation benchmarks for the Power BI measures.

### Sales and Orders

| Metric | Result |
|---|---:|
| Delivered orders | 96,478 |
| Product sales from delivered orders | R$13,221,498.11 |
| Freight revenue from delivered orders | R$2,198,275.64 |
| Average order value (product sales / delivered orders) | R$137.04 |
| Payment value associated with delivered orders | R$15,422,461.77 |

### Product and Geographic Performance

- Health & Beauty was the highest-revenue product category, generating **R$1,233,131.72**.
- Watches & Gifts generated **R$1,166,176.98** in revenue.
- Bed Bath Table had the highest item quantity among the leading categories, with **10,953 items**.
- São Paulo was the highest-sales customer state, with **R$5,067,633.16** in product sales.
- Products without a usable category were assigned an `Uncategorized` category during cleaning rather than being silently dropped.

### Customer Behaviour

| Metric | Result |
|---|---:|
| Distinct customers with delivered orders | 93,358 |
| Repeat customers | 2,801 |
| One-time customers | 90,557 |
| Observed repeat customer rate | 3.00% |
| Average repeat-purchase interval | 79.15 days |

`customer_unique_id` was used for retention analysis because it identifies the same customer across multiple order-level customer records. The repeat-purchase rate describes observed repeat purchases within the available dataset period; it should not be interpreted as a complete lifetime retention rate.

### Payment Behaviour

The payment-value distribution for delivered orders was approximately:

| Payment method | Share of payment value |
|---|---:|
| Credit card | 78.46% |
| Boleto | 17.96% |
| Voucher | 2.22% |
| Debit card | 1.35% |

Percentages may not total exactly 100% because of rounding and the treatment of any small or undefined payment category. Payment value is a separate measure from product sales and should not be added to product sales as though they were the same metric.

### Delivery and Customer Satisfaction

| Metric | Result |
|---|---:|
| Average delivery time | 12.50 days |
| On-time or early deliveries | 88,644 |
| Late deliveries | 7,826 |
| Late delivery rate | 8.11% |
| Average review score | 4.09 / 5 |
| Five-star review records | 57,328 |
| Negative review records (scores 1–2) | 14,575 |

The on-time/early and late delivery counts are based on **96,470 delivered orders with valid actual and estimated delivery dates**. Eight delivered orders are excluded from that particular calculation because the required date information is unavailable.

The average review score was **4.29** for on-time/early deliveries and **2.57** for late deliveries in the combined analysis. This is an observed association, not proof that delivery timing caused the difference in review scores.

## 8. Important Definitions and Analytical Rules

- **Product sales:** sum of item prices for delivered orders. Freight is reported separately.
- **Freight revenue:** sum of freight values associated with delivered order items.
- **Average Order Value (AOV):** product sales divided by the number of delivered orders, as defined for this project.
- **Customer identity for retention:** `customer_unique_id`, not `customer_id`.
- **Repeat customer:** a unique customer with more than one delivered order in the observed data.
- **Late delivery:** a delivered order where the actual customer delivery timestamp is later than the estimated delivery timestamp.
- **Review record:** an individual row in the cleaned review table. Repeated `review_id` values were not automatically treated as duplicate review records.

A key SQL modelling rule is to avoid directly joining the two one-to-many tables `clean_order_items` and `clean_order_payments` and then summing both measures in the same unaggregated result. Such a join can multiply rows and inflate totals. Item and payment values should be aggregated at their appropriate grains or analysed separately.

## 9. Project Limitations

- The dataset covers a historical period (2016–2018), not current marketplace activity.
- 2016 and 2018 are partial years, so comparisons with the full year 2017 require caution.
- Repeat purchasing is measured only within the period represented in the dataset. Customers classified as one-time may have purchased outside the available observation window.
- Some product attributes and review text fields contain missing values. Data-quality flags were retained to make relevant issues visible.
- The geolocation table contains more than one million records and was not connected directly to the Power BI report model in the initial dashboard design.
- Differences in the grain of orders, order items, payments and reviews mean that metrics must be calculated at the correct level to avoid double counting.
- Relationships between delivery timing and review scores are descriptive and do not establish causation.

## 10. Project Deliverables

The project is organised into the following deliverables:

- Four SQL scripts covering database setup and staging import, data-quality assessment, data cleaning and modelling, and business analysis/final validation.
- A Power BI Desktop report containing three dashboard pages.
- Screenshots of the three report pages for documentation and portfolio presentation.
- Supporting project documentation and a main GitHub README.

## 11. Dataset Source

The source dataset is the **Brazilian E-Commerce Public Dataset by Olist**, available through Kaggle. The repository documentation should link to the original dataset page and follow its applicable terms of use rather than redistributing the raw files without checking those terms.

**Suggested source link:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

---

*This document describes the scope, methodology and selected findings of the Olist E-commerce Sales & Customer Retention Analytics project. Metric definitions and limitations should be retained when presenting the results in a portfolio or interview.*
