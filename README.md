# Olist E-Commerce Analytics Dashboard

End-to-end analytics project exploring an e-commerce marketplace dataset to uncover insights about revenue performance, customer behavior, product performance, and logistics efficiency.

The project has two versions of the same analysis:

* **MySQL and Power BI:** exploratory SQL and an interactive dashboard (`2_sql`, `3_powerBI`)
* **dbt and Snowflake:** the same logic rebuilt as tested, layered models (`5_dbt`)

---

## Project Overview

The goal of this project was to analyze marketplace transaction data and build an interactive dashboard that answers key business questions such as:

* How is revenue evolving over time?
* Which products and sellers drive the most revenue?
* What is the behavior of repeat vs one-time customers?
* How efficient is the delivery process?

The analysis combines **SQL for data exploration and transformation** with **Power BI for interactive dashboard visualization**.

---

## Dataset

Dataset used: **Brazilian E-Commerce Public Dataset (Olist)**

The dataset contains transactional information from a Brazilian e-commerce marketplace including:

* Customers
* Orders
* Order items
* Payments
* Reviews
* Products
* Sellers
* Geolocation

Total dataset size:

| Table       | Approx Rows |
| ----------- | ----------- |
| Customers   | ~99k        |
| Orders      | ~99k        |
| Order Items | ~112k       |
| Payments    | ~103k       |
| Products    | ~32k        |
| Reviews     | ~100k       |

---

## Tools Used

* SQL (MySQL) – Data cleaning and analytical queries
* Power BI – Data modeling and dashboard visualization
* Snowflake – Cloud data warehouse for the dbt version
* dbt – Layered models, tests and documentation
* Git & GitHub – Version control and portfolio hosting

---

## Data Cleaning

Several preprocessing steps were required before analysis:

**1. Missing Review Comments**

* 145,903 blank values in review comment fields
* Converted blank values to `NULL`

**2. Product Attributes**

* 2,448 missing values in product attributes such as:

  * weight
  * dimensions
  * description length

These were converted to `NULL` to properly represent missing data.

**3. Delivery Dates**

Missing delivery timestamps correspond to orders that were:

* cancelled
* unavailable
* not yet delivered

These values were preserved to maintain dataset integrity.

---

## Data Model

The dataset was structured using a relational model.

Customers → Orders → Order Items → Products
Orders → Payments
Orders → Reviews

This schema allows analysis of revenue, customer behavior, and operational performance.

---

## Key Metrics Calculated

Several core e-commerce KPIs were calculated using SQL. Revenue is the sum of all payments, including canceled orders.

| Metric                | Value      |
| --------------------- | ---------- |
| Total Revenue         | 16,008,872 |
| Total Orders          | 99,441     |
| Average Order Value   | 160.99     |
| Average Delivery Time | 12.5 days  |
| Customer Repeat Rate  | ~3%        |

---

## SQL Analysis

Key SQL analyses included:

### Total Revenue

```sql
SELECT ROUND(SUM(payment_value),2) AS total_revenue
FROM order_payments;
```

### Monthly Revenue Trend

```sql
SELECT 
DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m') AS month,
ROUND(SUM(p.payment_value),2) AS revenue
FROM orders o
JOIN order_payments p
ON o.order_id = p.order_id
GROUP BY month
ORDER BY month;
```

### Top Product Categories

```sql
SELECT 
t.product_category_name_english AS category,
ROUND(SUM(oi.price),2) AS revenue
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
JOIN category_translation t
ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;
```

### Average Delivery Time

```sql
SELECT 
AVG(DATEDIFF(order_delivered_customer_date,order_purchase_timestamp))
AS avg_delivery_days
FROM orders
WHERE order_status='delivered';
```

---

## Dashboard Pages

The Power BI dashboard contains four pages.

### 1. Executive Overview

High-level business performance metrics:

* Total revenue
* Total orders
* Average order value
* Average delivery time
* Revenue growth trend
* Orders by state

---

### 2. Product Insights

Analyzes product and seller performance.

* Revenue by product category
* Top performing sellers
* Category revenue distribution

---

### 3. Customer Behavior

Explores customer purchasing patterns.

* Customer repeat rate
* Top customers by revenue
* Orders per customer
* Customer type distribution

---

### 4. Delivery & Operations

Evaluates logistics efficiency.

* Delivery time distribution
* Order status breakdown
* Shipping cost by product category
* Average delivery time by state
* Late delivery metrics

---

## Dashboard Preview

### Executive Summary
![Executive Summary](4_images/dashboard/1_executive_summary.png)

Revenue grew about sevenfold from January 2017 to August 2018, while average order value stayed around R$ 160. Growth came from more orders, not bigger ones.

### Product Performance
![Product Performance](4_images/dashboard/2_product_performance.png)

Health & beauty leads, followed by watches & gifts and bed, bath & table.

### Customer Behavior
![Customer Behavior](4_images/dashboard/3_customer_behavior.png)

Only 2,997 of 96,096 customers (3.12%) ordered more than once.

### Operations and Logistics
![Operations and Logistics](4_images/dashboard/4_operations_logistics.png)

6,534 orders (6.77% of deliveries) arrived after the promised date. Northern states such as Roraima (RR) and Amapá (AP) wait longest.

*The monthly line charts leave out late 2016 and September to October 2018, which hold very few orders. The totals include them.*

---

## Key Business Insights

### Revenue Performance

Monthly revenue grew from about R$ 138K in January 2017 to R$ 1.19M in November 2017. In 2018 it levelled off at roughly R$ 1.0M to 1.2M a month.

---

### Customer Behavior

Only about **3% of customers place repeat orders**, suggesting the platform heavily relies on new customer acquisition rather than retention.

Improving retention strategies could significantly increase revenue without increasing acquisition costs.

---

### Product Performance

A small number of product categories drive a significant portion of revenue, demonstrating a **typical e-commerce long-tail distribution**.

**Health & beauty (9.3%), watches & gifts (8.9%) and bed, bath & table (7.6%)** bring in the most item sales.

---

### Geographic Insights

The majority of orders originate from the state of **São Paulo**, indicating strong regional demand concentration.

---

### Logistics Performance

Average delivery time is approximately **12.5 days**.

Most deliveries occur between **7–15 days**, though a long tail of deliveries exceeding 20 days indicates potential logistics inefficiencies.

Late orders average **2.3 stars, against 4.3 for orders that arrive on time**.

---

## dbt and Snowflake Version

`raw (text)` → `staging` → `intermediate` → `marts`

* 15 models and 19 tests, built with `dbt build`
* Facts: `fct_orders`, `fct_order_items`. Dimensions: `dim_customers`, `dim_products`, `dim_sellers`
* One test fails the build if mart totals differ from the raw files

**A bug this version fixed:** the first RFM query joined orders to payments before counting. Orders paid in several parts were counted more than once, so 5,729 customers looked like repeat buyers. The correct number is 2,997. Payments are now summed to one row per order before the join.

See [`5_dbt/README.md`](5_dbt/README.md) for how to run it.

---

## Project Structure

```
├── 1_Data        Olist CSV files
├── 2_sql         MySQL: tables, loading, metrics, retention, RFM
├── 3_powerBI     Power BI dashboard (.pbix)
├── 4_images      Query result screenshots
├── 5_dbt         dbt project for Snowflake
└── README.md
```

---

## Future Improvements

Potential extensions for deeper analysis:

* Customer cohort analysis
* Customer lifetime value modeling
* Delivery delay prediction
* Product recommendation analysis

---

## Author

Lohitaaksh Bethaa
Data Analyst

This project is part of my analytics portfolio showcasing practical business intelligence workflows using SQL, dbt, Snowflake and Power BI.
