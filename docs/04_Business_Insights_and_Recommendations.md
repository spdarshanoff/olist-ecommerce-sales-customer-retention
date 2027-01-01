# Business Insights and Recommendations – Olist E-commerce Analytics

## 1. Executive Summary

The Olist E-commerce Sales & Customer Retention project analysed historical marketplace data across orders, order items, customers, products, sellers, payments, reviews and delivery timestamps.

The SQL analysis and Power BI report focus on five business areas:

1. Sales and order performance.
2. Product and category performance.
3. Customer purchasing behaviour and repeat purchases.
4. Payment methods.
5. Delivery performance and customer satisfaction.

The findings below are based on the completed SQL analysis. Monetary values are in Brazilian Real (R$). They describe the dataset's observed period, not current Olist business performance.

## 2. Key Performance Indicators

| Metric | Result | Definition used in the project |
|---|---:|---|
| Delivered orders | 96,478 | Distinct orders with delivered status. |
| Product sales | R$13,221,498.11 | Sum of item prices for delivered orders. |
| Freight revenue | R$2,198,275.64 | Sum of freight values on delivered order items. |
| Average Order Value | R$137.04 | Delivered product sales divided by delivered orders. |
| Delivered customers | 93,358 | Distinct `customer_unique_id` values associated with delivered orders. |
| Repeat customers | 2,801 | Unique customers with more than one delivered order in the observed data. |
| One-time customers | 90,557 | Unique customers with exactly one delivered order in the observed data. |
| Repeat customer rate | 3.00% | Repeat customers divided by delivered customers. |
| Payment value for delivered orders | R$15,422,461.77 | Sum of payment records associated with delivered orders. |
| Average delivery time | 12.50 days | Average elapsed days from purchase to actual customer delivery for the defined delivered-order set. |
| On-time/early deliveries | 88,644 | Delivered orders with valid dates and actual delivery on or before estimate. |
| Late deliveries | 7,826 | Delivered orders with valid dates and actual delivery after estimate. |
| Late delivery rate | 8.11% | Late deliveries divided by on-time/early plus late deliveries. |
| Average review score | 4.09 / 5 | Average valid review score. |
| Five-star reviews | 57,328 | Review records with score 5. |
| Negative reviews | 14,575 | Review records with score 1 or 2. |

## 3. Sales and Order Performance

### Findings

- The analysis identified **96,478 delivered orders**.
- Delivered product sales totalled **R$13,221,498.11**.
- Freight revenue associated with delivered order items totalled **R$2,198,275.64**.
- The project's Average Order Value was **R$137.04**, calculated as delivered product sales divided by delivered orders.
- The highest month by delivered product sales was **November 2017**, with **R$987,765.37**.
- The dataset contains partial years at the beginning and end of the observed period, so 2016 and 2018 should not be compared with the full year 2017 as though all periods were complete.

### Interpretation

The dataset provides a substantial historical view of delivered product sales and freight. Separating product sales from freight makes the revenue components easier to interpret. The monthly trend can help identify seasonal or peak trading periods, but the November 2017 peak should be treated as an observed historical result rather than a forecast.

### Recommendations

1. Review the monthly sales trend alongside campaign calendars, promotions and seasonal events if those data become available.
2. Track product sales and freight separately in future reporting so changes in shipping charges are not mistaken for changes in product sales.
3. When comparing years, use comparable date windows or clearly label partial years.
4. Consider adding margin or cost data in a future version before making profitability claims; the current project measures sales value, not profit.

## 4. Product and Category Performance

### Findings

| Category / measure | Result |
|---|---:|
| Health & Beauty revenue | R$1,233,131.72 |
| Watches & Gifts revenue | R$1,166,176.98 |
| Bed Bath Table item quantity among leading categories | 10,953 items |
| Uncategorized delivered item records | 1,537 |
| Orders containing uncategorized products | 1,392 |
| Revenue from uncategorized delivered items | R$170,726.63 |

Health & Beauty was the highest-revenue category in the analysis, followed by Watches & Gifts. Bed Bath Table had the highest item quantity among the leading categories reported in the SQL analysis.

### Interpretation

Revenue leadership and item-volume leadership are not necessarily the same. A category can sell more item lines without generating the highest revenue, because item prices differ. The uncategorized amount is also material enough to affect category-level reporting if left hidden.

### Recommendations

1. Monitor revenue and item quantity together; use both measures to distinguish high-value categories from high-volume categories.
2. Review the `Uncategorized` product records and improve category mapping where reliable source information is available.
3. Use category-level performance to guide further investigation of product assortment and merchandising, but do not infer profitability without product-cost data.
4. Keep category labels consistent and readable in reports while preserving the source category values in the underlying data.

## 5. Geographic Sales Performance

### Findings

- São Paulo was the highest-sales customer state, with **R$5,067,633.16** in delivered product sales.
- State-level comparisons should be based on the buyer's `customer_state` when the question is where customers are located.

### Interpretation

The observed sales are geographically concentrated, with São Paulo contributing the largest reported state-level amount. This describes sales associated with customers in that state; it is not a seller-location analysis.

### Recommendations

1. Compare revenue, order count and customer count by state rather than relying on revenue alone.
2. Investigate whether high-revenue states also have different delivery performance or review patterns.
3. Consider state-level sample sizes before interpreting delivery rates; a small number of orders can produce volatile percentages.

## 6. Customer Behaviour and Retention

### Findings

| Customer metric | Result |
|---|---:|
| Distinct delivered customers | 93,358 |
| Repeat customers | 2,801 |
| One-time customers | 90,557 |
| Repeat customer rate | 3.00% |
| Average interval between consecutive purchases for repeat customers | 79.15 days |
| Average product sales per repeat customer | R$260.05 |
| Average product sales per one-time customer | R$137.96 |
| Repeat-to-one-time average sales per customer ratio | Approximately 1.88× |

The analysis uses `customer_unique_id` to identify customers across multiple customer records. A repeat customer is a unique customer with more than one delivered order in the observed dataset period.

### Interpretation

The observed repeat customer rate is 3.00%, while most distinct delivered customers appear once in the available data. Repeat customers had higher average product sales per customer in this analysis. This suggests customer retention is a useful area for further investigation.

The 3.00% rate is not a full lifetime retention measure. The dataset covers a limited historical window, so customers with only one observed order may have made purchases before or after the available period.

### Recommendations

1. Investigate repeat-purchase behaviour by customer cohorts and first-purchase month if a cohort analysis is added.
2. Explore relevant retention initiatives such as post-purchase communication, loyalty offers or replenishment reminders, and evaluate them with future data rather than assuming they will work.
3. Compare repeat and one-time customers by category, payment method and purchase timing to understand differences in observed behaviour.
4. Track the repeat-purchase interval as a descriptive metric and avoid treating the 79.15-day average as a universal purchasing cycle for all customers.

## 7. Payment Behaviour

### Findings

Total payment value associated with delivered orders was **R$15,422,461.77**. The payment-method contribution by value was approximately:

| Payment method | Share of payment value |
|---|---:|
| Credit card | 78.46% |
| Boleto | 17.96% |
| Voucher | 2.22% |
| Debit card | 1.35% |

The displayed percentages may not total exactly 100% because of rounding and the presence of a small `not_defined` category in the source payment types. The SQL profiling found three `not_defined` payment-type records; their associated delivered-order payment values should be checked before deciding whether they need a separate visible category in the final visual.

The SQL analysis found 100,756 payment records across 96,477 delivered orders with a matching payment record. One delivered order did not have a matching payment record in that payment analysis. The sum of payment value should therefore not be assumed to equal product sales or to have the same row count.

### Interpretation

Credit cards represent the largest share of delivered-order payment value in the observed data. Payment value is recorded at payment-record grain and may include multiple payment records for an order.

### Recommendations

1. Monitor payment-method shares over time to identify changes in customer payment preferences.
2. Ensure that the checkout experience supports the payment methods that contribute meaningful transaction value.
3. Review small or undefined payment categories for data-quality and reporting completeness.
4. Keep payment totals separate from product sales and freight measures unless a clearly defined reconciliation is being performed.

## 8. Delivery Performance

### Findings

The delivery punctuality calculation uses **96,470 delivered orders** with both actual customer-delivery and estimated-delivery timestamps.

| Delivery metric | Result |
|---|---:|
| Average delivery time | 12.50 days |
| On-time or early deliveries | 88,644 |
| Late deliveries | 7,826 |
| On-time/early share | 91.89% |
| Late delivery rate | 8.11% |

Eight delivered orders are not included in the on-time/late split because the required actual or estimated delivery-date information is unavailable.

The state-level analysis found that AL had the highest reported late-delivery rate at **23.93%**, while SP had the highest absolute late-delivery count among the reported states. Rates for states with small order volumes should be interpreted cautiously.

### Interpretation

Most delivered orders with valid dates arrived on time or early, while 8.11% arrived after the estimated date. State-level percentages and absolute counts answer different questions: a state can have a high late rate without having the greatest number of late orders.

### Recommendations

1. Monitor late-delivery rate and late-order count together.
2. Investigate states or periods with elevated late-delivery rates, while checking the number of orders behind each rate.
3. Review carrier hand-off and delivery-date anomalies before making operational conclusions.
4. Track actual versus estimated delivery performance consistently in future reporting.

## 9. Customer Satisfaction and Reviews

### Findings

| Review metric | Result |
|---|---:|
| Review records | 99,224 |
| Average review score | 4.09 / 5 |
| Five-star reviews | 57,328 |
| Five-star share | 57.78% |
| Negative reviews (scores 1–2) | 14,575 |
| Average score for on-time/early deliveries in the comparison analysis | 4.29 / 5 |
| Average score for late deliveries in the comparison analysis | 2.57 / 5 |

The on-time/early versus late review comparison is based on the subset of orders with the required valid delivery and review information. A separate combined query included 95,824 distinct orders with valid delivery dates and linked valid reviews, 96,353 review records, and an average review score of 4.16 for that subset. These subset figures should not be confused with the overall 99,224 review-record total and 4.09 overall average.

### Interpretation

The average review score is relatively high, but the distribution still contains a meaningful number of low scores. The comparison analysis shows a lower average review score for late deliveries than for on-time/early deliveries. This is an association in the observed data; it does not prove that late delivery alone caused lower scores. Product quality, seller communication, expectations and other factors may also contribute.

### Recommendations

1. Review low-score records and customer comments to identify recurring complaint themes.
2. Compare review patterns with delivery performance and product categories to prioritise further investigation.
3. Use the difference between late and on-time/early review averages as a signal for investigation, not as proof of causality.
4. Monitor both the average score and the score distribution; averages can conceal negative customer experiences.

## 10. Overall Business Recommendations

Based on the combined findings, the following areas merit further attention:

1. **Customer retention:** The observed repeat customer rate is 3.00%. Further cohort and repeat-purchase analysis can help explain when customers return and which categories are associated with repeat behaviour.
2. **Category performance:** Health & Beauty and Watches & Gifts led category revenue. Review revenue and item volume together, and improve categorisation for products currently labelled `Uncategorized`.
3. **Geographic performance:** São Paulo led customer-state sales. Compare other states using revenue, order count, customer count and delivery performance rather than revenue alone.
4. **Payment experience:** Credit cards accounted for the largest share of payment value. Continue monitoring method mix and validate the treatment of the small undefined category.
5. **Delivery operations:** The late delivery rate was 8.11% among orders with valid delivery dates. Investigate higher-rate states and periods while considering sample size.
6. **Customer satisfaction:** Late deliveries had a lower average review score in the comparison subset. Investigate late-delivery experiences alongside review comments and other potential contributing factors.
7. **Data quality:** Keep missing-value and anomaly flags visible in the data layer and improve source completeness where possible.

## 11. Limitations and Interpretation Notes

- The dataset is historical and covers approximately 2016–2018; it does not represent current Olist activity.
- 2016 and 2018 are partial years in the available data.
- Repeat purchases are observed only within the available dataset window, not across a customer's complete lifetime.
- The 3.00% repeat customer rate must not be interpreted as proof that the other 97% will never return.
- Payment records, order records, order-item records and review records have different grains.
- One delivered order did not have a matching payment record in the delivered-payment analysis.
- Eight delivered orders were excluded from the delivery punctuality split because required delivery dates were missing.
- Review IDs can repeat; review-row counts and distinct review-ID counts are different measures.
- Category assignment falls back to `Uncategorized` when the source category and translation are unavailable.
- The geolocation table contains repeated ZIP prefixes and more than one million records; it was not directly connected to the initial Power BI model.
- Observed relationships between delivery timing and review scores do not establish causation.
- Sales values are not profit. Product cost, operating cost, marketing spend and margin data were not included in this analysis.

---

*These findings are descriptive results from the Olist dataset and completed SQL analysis. Recommendations are investigation opportunities, not claims that a particular intervention will necessarily improve business performance.*
