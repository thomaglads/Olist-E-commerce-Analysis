-- ====================================================================================================
--
-- OLIST E-COMMERCE DATA ANALYSIS PROJECT (Corrected Script)
-- Author: [Thoma Glads Choppala]
-- Date: August 25, 2025
-- Description: A comprehensive analysis of the Olist dataset, covering data cleaning,
--              transformation, and answering key business questions.
-- Tools: MySQL
--
-- ====================================================================================================


-- ====================================================================================================
-- PHASE 1: SETUP AND DATA LOADING
-- ====================================================================================================

-- Create the database schema to house all the tables.
CREATE SCHEMA IF NOT EXISTS olist_db;
USE olist_db;

-- NOTE ON DATA LOADING:
-- The 9 raw CSV files from the Olist dataset were loaded into 9 corresponding tables.
-- The following RENAME commands simplify the table names for easier querying.

RENAME TABLE olist_customers_dataset TO customers;
RENAME TABLE olist_orders_dataset TO orders;
RENAME TABLE olist_order_items_dataset TO order_items;
RENAME TABLE olist_order_payments_dataset TO order_payments;
RENAME TABLE olist_order_reviews_dataset TO order_reviews;
RENAME TABLE olist_products_dataset TO products;
RENAME TABLE olist_sellers_dataset TO sellers;
RENAME TABLE olist_geolocation_dataset TO geolocation;
RENAME TABLE product_category_name_translation TO category_name_translation;


-- ====================================================================================================
-- PHASE 2: DATA CLEANING AND TRANSFORMATION
-- ====================================================================================================

-- The timestamp columns in the `orders` table were loaded as TEXT.
-- This section converts them to the proper DATETIME format for time-based analysis.
-- New columns are added to preserve the original data.

-- Add new columns with the DATETIME data type.
ALTER TABLE orders ADD COLUMN purchase_timestamp DATETIME;
ALTER TABLE orders ADD COLUMN approved_at DATETIME;
ALTER TABLE orders ADD COLUMN delivered_to_carrier_at DATETIME;
ALTER TABLE orders ADD COLUMN delivered_to_customer_at DATETIME;

-- Disable safe update mode to allow for updating the entire table.
SET SQL_SAFE_UPDATES = 0;

-- Populate the new columns with the converted timestamps.
-- A CASE statement is used to handle NULL or empty strings gracefully to prevent errors.
UPDATE orders
SET
    purchase_timestamp = STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s'),
    approved_at = CASE
        WHEN order_approved_at IS NOT NULL AND order_approved_at != ''
        THEN STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END,
    delivered_to_carrier_at = CASE
        WHEN order_delivered_carrier_date IS NOT NULL AND order_delivered_carrier_date != ''
        THEN STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END,
    delivered_to_customer_at = CASE
        WHEN order_delivered_customer_date IS NOT NULL AND order_delivered_customer_date != ''
        THEN STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END;

-- Re-enable safe update mode as a good practice.
SET SQL_SAFE_UPDATES = 1;


-- ====================================================================================================
-- PHASE 3: CREATING A UNIFIED VIEW FOR ANALYSIS
-- ====================================================================================================

-- To simplify future queries, a VIEW is created to join the most essential tables.
-- This acts as a single, clean "master table" for analysis.
CREATE OR REPLACE VIEW master_order_view AS
SELECT
    o.order_id,
    o.order_status,
    o.purchase_timestamp,
    oi.order_item_id,
    oi.price,
    oi.freight_value,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    p.product_category_name
FROM
    orders o
LEFT JOIN
    order_items oi ON o.order_id = oi.order_id
LEFT JOIN
    customers c ON o.customer_id = c.customer_id
LEFT JOIN
    products p ON oi.product_id = p.product_id;


-- ====================================================================================================
-- PHASE 4: BUSINESS ANALYSIS QUERIES
-- ====================================================================================================

-- BUSINESS QUESTION 1: What are the monthly sales trends?
SELECT
    DATE_FORMAT(purchase_timestamp, '%Y-%m') AS sales_month,
    SUM(price) AS total_revenue,
    COUNT(*) AS number_of_items_sold
FROM
    master_order_view
WHERE
    order_status = 'delivered'
GROUP BY
    sales_month
ORDER BY
    sales_month;

-- BUSINESS QUESTION 2: What are the top 10 best-selling product categories by revenue?
SELECT
    product_category_name,
    SUM(price) AS total_revenue
FROM
    master_order_view
WHERE
    order_status = 'delivered'
    AND product_category_name IS NOT NULL
GROUP BY
    product_category_name
ORDER BY
    total_revenue DESC
LIMIT 10;

-- BUSINESS QUESTION 3: Who are the top 10 most valuable customers?
SELECT
    customer_unique_id,
    SUM(price) AS total_spending,
    COUNT(DISTINCT order_id) AS number_of_orders
FROM
    master_order_view
WHERE
    order_status = 'delivered'
GROUP BY
    customer_unique_id
ORDER BY
    total_spending DESC
LIMIT 10;

-- BUSINESS QUESTION 4: What is the average delivery time for orders?
SELECT
    AVG(DATEDIFF(delivered_to_customer_at, purchase_timestamp)) AS avg_delivery_days
FROM
    orders
WHERE
    order_status = 'delivered'
    AND delivered_to_customer_at IS NOT NULL
    AND purchase_timestamp IS NOT NULL;

-- BUSINESS QUESTION 5: What are the most popular payment methods?
SELECT
    payment_type,
    COUNT(*) AS number_of_uses,
    SUM(payment_value) AS total_value
FROM
    order_payments
GROUP BY
    payment_type
ORDER BY
    number_of_uses DESC;

-- BUSINESS QUESTION 6: What are the 10 lowest-rated product categories?
SELECT
    p.product_category_name,
    AVG(r.review_score) AS avg_review_score
FROM
    order_reviews r
JOIN
    order_items oi ON r.order_id = oi.order_id
JOIN
    products p ON oi.product_id = p.product_id
WHERE
    p.product_category_name IS NOT NULL
GROUP BY
    p.product_category_name
ORDER BY
    avg_review_score ASC
LIMIT 10;

-- BUSINESS QUESTION 7: Who are the top 10 performing sellers by revenue?
SELECT
    s.seller_id,
    s.seller_city,
    SUM(oi.price) AS total_revenue,
    AVG(r.review_score) AS avg_seller_rating
FROM
    sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
LEFT JOIN order_reviews r ON oi.order_id = r.order_id
GROUP BY
    s.seller_id, s.seller_city
ORDER BY
    total_revenue DESC
LIMIT 10;
    
-- BUSINESS QUESTION 8: How does shipping performance impact customer satisfaction?
WITH delivery_performance AS (
    SELECT
        r.review_score,
        CASE
            WHEN DATEDIFF(o.delivered_to_customer_at, o.order_estimated_delivery_date) <= 0 THEN 'On Time or Early'
            WHEN DATEDIFF(o.delivered_to_customer_at, o.order_estimated_delivery_date) > 0 THEN 'Late'
            ELSE 'Status Unknown'
        END AS delivery_status
    FROM
        orders o
    JOIN
        order_reviews r ON o.order_id = r.order_id
    WHERE
        o.order_status = 'delivered'
        AND o.delivered_to_customer_at IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(*) AS number_of_orders,
    AVG(review_score) AS average_review_score
FROM
    delivery_performance
GROUP BY
    delivery_status
ORDER BY
    average_review_score DESC;

-- BUSINESS QUESTION 9: How well are we retaining customers? (Cohort Analysis)
-- NOTE: This is a resource-intensive query and may require increasing the session timeout.

-- Increase the timeout to 5 minutes (300 seconds) to prevent connection loss.
SET SESSION net_read_timeout = 300;
SET SESSION net_write_timeout = 300;

WITH
-- Step 1: Find the first purchase date (cohort) for each unique customer.
customer_cohorts AS (
    SELECT
        c.customer_unique_id,
        MIN(o.purchase_timestamp) AS cohort_date
    FROM
        customers c
    JOIN
        orders o ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_unique_id
),
-- Step 2: Get all delivered purchase dates for each unique customer.
customer_purchases AS (
    SELECT
        c.customer_unique_id,
        o.purchase_timestamp
    FROM
        customers c
    JOIN
        orders o ON c.customer_id = o.customer_id
    WHERE
        o.order_status = 'delivered'
)
-- Step 3: Join them, calculate the month difference, and count the customers.
SELECT
    DATE_FORMAT(cc.cohort_date, '%Y-%m') AS cohort_month,
    TIMESTAMPDIFF(MONTH, cc.cohort_date, cp.purchase_timestamp) AS months_since_first_purchase,
    COUNT(DISTINCT cp.customer_unique_id) AS number_of_customers
FROM
    customer_cohorts cc
JOIN
    customer_purchases cp ON cc.customer_unique_id = cp.customer_unique_id
GROUP BY
    cohort_month, months_since_first_purchase
ORDER BY
    cohort_month, months_since_first_purchase;

-- End of Script