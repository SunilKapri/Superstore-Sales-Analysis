# US Superstore Sales Analysis (SQL + Power BI)

An end-to-end retail data analytics project exploring four years of US Superstore order data (**Jan 2014 – Dec 2017**). This project combines **SQL Server (SSMS)** for data validation, integrity auditing, and exploratory cohort/Pareto analysis with an interactive, three-page **Power BI** executive dashboard.

---

## Project Overview & Business Objectives

Retail leadership needs visibility into revenue growth, margin erosion, customer retention, and product-level profitability across US regions. Specifically, this analysis answers:
1. **Sales & Regional Performance:** Which categories, regions, and shipping modes drive top-line revenue versus bottom-line profit?
2. **Customer Retention & Profitability:** How is customer acquisition trending year-over-year, and what share of customers generate net losses?
3. **Product & Discount Impact:** Which products and sub-categories anchor company profits, and at what point does discounting erode margins?

---

## Tech Stack & Workflow

* **Database & Querying:** Microsoft SQL Server (SSMS) — Data type enforcement, integrity checks (`NULL` & date validation), CTEs, and window functions (`RANK`, `DENSE_RANK`, cumulative running totals).
* **Data Modeling & Visualization:** Microsoft Power BI — Star Schema data modeling (`Orders` fact table linked to `Products` and `Customers` dimension tables), custom DAX measures (`AVERAGEX(RELATEDTABLE(...))`, `DISTINCTCOUNT`), dynamic metric selectors, and interactive drill-downs.

---

## Dashboard Previews

### 1. Sales Overview
![Sales Overview](Screenshots/Sales_Overview.png)
*Tracks headline KPIs (**$2.30M** Total Sales, **5,009** Orders, **37.9K** Units Sold, **$286.4K** Total Profit, **12.47%** Profit Margin), dynamic metric switching (`Orders`, `Sales`, `Profit`), regional share, shipping mode preferences, and seasonal sales trends.*

### 2. Customer Analysis
![Customer Analysis](Screenshots/Customer_Analysis.png)
*Evaluates **793** unique customers (**$2,897** Sales/Customer, **$458.6** Avg Order Value), year-over-year New vs. Returning customer cohorts, segment profitability, and loss-making customer distribution.*

### 3. Product Performance
![Product Performance](Screenshots/Product_Performance.png)
*Highlights **1,862** unique products (**$87.00** Avg Catalog Unit Price, **15.6%** Avg Discount), top revenue and profit drivers, sub-category order volume, and the relationship between heavy discounting and negative margins.*

---

## Key Analytical Findings

* **Technology Anchors Profitability:** Technology generates **$145.5K** in profit—more than Furniture and Office Supplies combined—while Furniture drives high top-line sales (**$742.0K**) at razor-thin margins due to heavy discounting.
* **Customer Acquisition Slowdown:** New customer acquisitions dropped sharply from **595** in 2014 to just **11** in 2017, shifting revenue reliance almost entirely onto the existing returning customer base (**682** returning customers in 2017).
* **Nearly 1 in 5 Customers Is Unprofitable:** **155 out of 793 customers (19.5%)** generated a net loss, with Consumer (**17.0%**) and Corporate (**16.6%**) segments showing slightly higher loss rates than Home Office (**14.0%**).
* **Heavy Discounting Erodes Sub-Category Margins:** Sub-categories with high average discounts—specifically **Tables**, **Bookcases**, and **Supplies**—consistently post negative net profits, whereas low-discount staples like **Copiers**, **Paper**, and **Labels** achieve margins exceeding **40%**.
* **Hero Product Concentration:** The *Canon imageCLASS 2200 Advanced Copier* alone generated **$61.60K** in sales and **$25.2K** in profit (**40.9%** margin) across just **5** orders.

---
\
