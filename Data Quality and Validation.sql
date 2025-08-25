-- ====================================================================================================
--
-- OLIST DATASET: DATA QUALITY & VALIDATION SCRIPT
-- Description: This script contains a series of diagnostic queries to check the integrity,
--              consistency, and quality of the raw Olist dataset.
--
-- ====================================================================================================

USE olist_db;

-- ====================================================================================================
-- 1. Uniqueness and Duplication Checks
-- ====================================================================================================

-- CHECK 1: Are there any duplicate order IDs in the main orders table?
-- A "1" for each order_id is expected. Any count greater than 1 indicates a duplication issue.
SELECT
    order_id,
    COUNT(*) AS id_count
FROM
    orders
GROUP BY
    order_id
HAVING
    COUNT(*) > 1;


-- CHECK 2: Are there duplicate customer unique IDs?
-- This checks if a single unique customer has multiple entries in the customers table.
-- An empty result is expected.
SELECT
    customer_unique_id,
    COUNT(*) AS id_count
FROM
    customers
GROUP BY
    customer_unique_id
HAVING
    COUNT(*) > 1;


-- ====================================================================================================
-- 2. Referential Integrity Checks
-- ====================================================================================================

-- CHECK 3: Are there any order items that don't have a matching order in the `orders` table?
-- These are "orphan" records. An empty result is expected.
SELECT
    oi.order_id
FROM
    order_items oi
LEFT JOIN
    orders o ON oi.order_id = o.order_id
WHERE
    o.order_id IS NULL;


-- CHECK 4: Do all orders have a valid customer?
-- This checks if any `customer_id` in the `orders` table is missing from the `customers` table.
-- An empty result is expected.
SELECT
    o.customer_id
FROM
    orders o
LEFT JOIN
    customers c ON o.customer_id = c.customer_id
WHERE
    c.customer_id IS NULL;


-- ====================================================================================================
-- 3. Logical Consistency Checks
-- ====================================================================================================

-- CHECK 5: Are there any orders where the delivery date is before the purchase date?
-- This would indicate a logical error in the data. An empty result is expected.
SELECT
    order_id,
    purchase_timestamp,
    delivered_to_customer_at
FROM
    orders
WHERE
    delivered_to_customer_at < purchase_timestamp;


-- CHECK 6: Are there any orders that were approved before they were even purchased?
-- Another logical check. An empty result is expected.
SELECT
    order_id,
    purchase_timestamp,
    approved_at
FROM
    orders
WHERE
    approved_at < purchase_timestamp;


-- ====================================================================================================
-- 4. Outlier and Anomaly Detection
-- ====================================================================================================

-- CHECK 7: What are the extreme values for price and freight?
-- This helps identify potential data entry errors or unusual transactions.
SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    MIN(freight_value) AS min_freight,
    MAX(freight_value) AS max_freight
FROM
    order_items;


-- CHECK 8: How are payment installments distributed?
-- This query looks for an unusual number of payment installments (e.g., 0 or > 24).
SELECT
    payment_installments,
    COUNT(*) AS number_of_orders
FROM
    order_payments
GROUP BY
    payment_installments
ORDER BY
    payment_installments;


-- CHECK 9: Check for products with zero or negative dimensions/weight.
-- This would indicate missing or incorrect product information.
SELECT
    COUNT(*) AS products_with_invalid_dimensions
FROM
    products
WHERE
    product_weight_g <= 0
    OR product_length_cm <= 0
    OR product_height_cm <= 0
    OR product_width_cm <= 0;

-- End of Script