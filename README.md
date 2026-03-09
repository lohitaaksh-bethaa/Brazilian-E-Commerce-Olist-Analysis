# Olist E-Commerce Analytics Dashboard

End-to-end analytics project exploring an e-commerce marketplace dataset to uncover insights about revenue performance, customer behavior, product performance, and logistics efficiency.

This project demonstrates how SQL and Power BI can be used together to transform raw transactional data into meaningful business insights.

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

Several core e-commerce KPIs were calculated using SQL.

| Metric                | Value      |
| --------------------- | ---------- |
| Total Revenue         | 16,008,872 |
| Total Orders          | ~103,000   |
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

## Key Business Insights

### Revenue Performance

Revenue shows steady growth through 2017–2018, indicating increasing marketplace adoption and expanding transaction volume.

---

### Customer Behavior

Only about **3% of customers place repeat orders**, suggesting the platform heavily relies on new customer acquisition rather than retention.

Improving retention strategies could significantly increase revenue without increasing acquisition costs.

---

### Product Performance

A small number of product categories drive a significant portion of revenue, demonstrating a **typical e-commerce long-tail distribution**.

Categories like **health & beauty, furniture, and electronics** dominate revenue contribution.

---

### Geographic Insights

The majority of orders originate from the state of **São Paulo**, indicating strong regional demand concentration.

---

### Logistics Performance

Average delivery time is approximately **12.5 days**.

Most deliveries occur between **7–15 days**, though a long tail of deliveries exceeding 20 days indicates potential logistics inefficiencies.

---

## Dashboard Preview

(Add screenshots here)

Executive Overview
Product Insights
Customer Behavior
Delivery & Operations

---

## Project Structure

```
E-Commerce-Revenue-Customer-Retention-Analysis
│
├── README.md
│
├── data
│   ├── olist_customers_dataset.csv
│   ├── olist_geolocation_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_orders_dataset.csv
│   ├── olist_products_dataset.csv
│   ├── olist_sellers_dataset.csv
│   └── product_category_name_translation.csv
│
├── sql
│
│   ├── 01_table_creation
│   │   ├── customers_table.sql
│   │   ├── geolocation_table.sql
│   │   ├── order_items_table.sql
│   │   ├── order_payments_table.sql
│   │   ├── orders_table.sql
│   │   ├── order_reviews_table.sql
│   │   ├── products_table.sql
│   │   ├── sellers_table.sql
│   │   ├── category_translation_table.sql
│   │   └── clean_geolocation.sql
│
│   ├── 02_data_import
│   │   ├── loading_customers_dataset.sql
│   │   ├── loading_products.sql
│   │   ├── loading_sellers.sql
│   │   ├── loading_product_category_name_translation.sql
│   │   ├── loading_geolocation.sql
│   │   ├── loading_orders.sql
│   │   ├── loading_order_items.sql
│   │   ├── loading_order_payments.sql
│   │   └── loading_order_reviews.sql
│
│   ├── 03_data_validation
│   │   └── data_validation.sql
│
│   ├── 04_business_metrics
│   │   ├── monthly_revenue_trends.sql
│   │   ├── monthly_orders.sql
│   │   ├── AOV.sql
│   │   ├── top_product_categories_by_revenue.sql
│   │   ├── orders_by_state.sql
│   │   ├── average_delivery_time.sql
│   │   └── retention_rate.sql
│
│   ├── 05_customer_retention
│   │   ├── customer_retention.sql
│   │   ├── repeat_vs_one_time_customers.sql
│   │   └── retention_rate.sql
│
│   └── 06_RFM_segmentation
│       ├── building_customer_metrics.sql
│       ├── RFM_scores.sql
│       └── customer_segmentation.sql
│
├── powerbi
│   └── Ecommerce_Business_Intelligence_Dashboard.pbix
│
└── images
    ├── tables
    │   ├── customers_table.png
    │   ├── geolocation_table.png
    │   ├── order_items_table.png
    │   ├── order_payments_table.png
    │   ├── orders_table.png
    │   ├── order_reviews_table.png
    │   ├── products_table.png
    │   ├── sellers_table.png
    │   └── category_translation_table.png
    │
    ├── business_metrics
    │   ├── total_revenue.png
    │   ├── monthly_revenue_trends.png
    │   ├── monthly_orders.png
    │   ├── AOV.png
    │   ├── average_delivery_time.png
    │   ├── orders_by_state.png
    │   ├── order_count.png
    │   ├── order_items.png
    │   └── top_revenue_products.png
    │
    ├── customer_retention
    │   ├── customer_retention_analysis.png
    │   ├── repeat_vs_one_time_customers.png
    │   └── retention_rate.png
    │
    └── rfm_segmentation
        ├── base_customer_metrics.png
        ├── RFM_scores.png
        ├── customer_segmentation_pt1.png
        └── customer_segmentation_pt2.png
```

---

## Future Improvements

Potential extensions for deeper analysis:

* Customer cohort analysis
* Customer lifetime value modeling
* RFM segmentation
* Delivery delay prediction
* Product recommendation analysis

---

## Author

Lohitaaksh Bethaa
Data Analyst

This project is part of my analytics portfolio showcasing practical business intelligence workflows using SQL and Power BI.
