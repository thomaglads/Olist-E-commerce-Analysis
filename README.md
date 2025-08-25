# Olist E-commerce: End-to-End Sales Analysis

## Introduction

This project provides a comprehensive analysis of the Olist e-commerce dataset, a large public dataset of Brazilian e-commerce orders. The goal of this analysis was to move through the entire data analysis lifecycle: from cleaning and preparing raw data to uncovering actionable insights that could help a business make strategic decisions.

The final result is an interactive Power BI dashboard that summarizes sales performance, customer behavior, and operational efficiency.

---

## Business Questions

The analysis aimed to answer key business questions, including:
1.  What are the overall sales trends over time?
2.  Which product categories and geographic locations are the most profitable?
3.  Who are our most valuable customers?
4.  How does shipping performance impact customer satisfaction?
5.  How well are we retaining customers over time?

---

## Data Source

The dataset used is the public "Brazilian E-Commerce Public Dataset by Olist," available on [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). It contains information on over 100,000 orders from 2016 to 2018 and is spread across 9 separate CSV files.

---

## Tools Used

* **Database:** MySQL
* **Data Visualization:** Power BI
* **Language:** SQL

---

## The Process

### 1. Data Cleaning and Preparation (in MySQL)
The first step was to load the 9 raw CSV files into a MySQL database. A dedicated script (`Data Quality and Validation.sql`) was used to check for inconsistencies and errors.

The main cleaning and transformation steps included:
* **Renaming Tables:** Simplified table names for easier querying.
* **Converting Data Types:** All text-based timestamp columns were converted into the proper `DATETIME` format to enable time-based analysis.
* **Handling Nulls:** `CASE` statements were used to gracefully handle `NULL` values during the data type conversion to prevent errors.

### 2. Data Transformation (in MySQL)
To simplify the analysis, a unified `master_order_view` was created. This **SQL View** joins the key tables (`orders`, `customers`, `order_items`, `products`) into a single, comprehensive source of truth for all subsequent analysis.

### 3. Business Analysis (in MySQL)
Using the cleaned data and the master view, a series of complex SQL queries were written in the `business_analysis_queries.sql` script to answer the business questions. This included advanced techniques such as:
* Time-series analysis to track monthly revenue.
* Customer segmentation using RFM (Recency, Frequency, Monetary) analysis.
* Calculating the impact of shipping delays on customer review scores.
* A full **Cohort Analysis** to measure customer retention over time.

### 4. Data Visualization (in Power BI)
The final, clean dataset was exported from MySQL and connected to Power BI to create an interactive dashboard.

---

## Key Findings & Visualizations

The final dashboard provides a clear overview of the business's performance.
<img width="1484" height="833" alt="image" src="https://github.com/user-attachments/assets/0fc768f2-eac2-45cb-a6a6-027b293e1336" />



### Key Insights:
* **Strong Growth:** The business shows significant year-over-year revenue growth, with sales accelerating dramatically from 2016 to 2018.
* **Top Product Categories:** The most profitable product categories are consistently related to home goods, sports & leisure, and beauty (`cama_mesa_banho`, `beleza_saude`, `esporte_lazer`).
* **Shipping is Critical:** The analysis revealed a strong negative correlation between late deliveries and low customer review scores. On-time or early deliveries consistently receive higher ratings.
* **Customer Retention:** The cohort analysis shows a significant drop-off in customer engagement after the second month, indicating an opportunity to improve customer loyalty.

---

## Actionable Recommendations

Based on the findings, here are three actionable recommendations for the business:
1.  **Optimize Logistics:** Given the strong link between late deliveries and poor reviews, the company should prioritize investigating and improving its shipping and logistics network, especially in regions with the highest delay rates.
2.  **Implement a Customer Retention Strategy:** To combat the drop-off after the second month, a targeted email or promotion campaign should be implemented to re-engage customers who have not made a purchase in 60-90 days.
3.  **Focus Marketing on Top Categories:** Marketing efforts should be concentrated on the top-performing product categories to maximize return on investment. Further analysis could explore why lower-rated categories are underperforming.
