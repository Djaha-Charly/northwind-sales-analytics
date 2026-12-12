-- Project: Northwind Traders
-- Phase 03: Data Quality
-- Script: 02_data_quality.sql

-- 3.1 Primary Key Uniqueness

-- Table: raw.orders
SELECT order_id, COUNT(*) AS occurrences
FROM raw.orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
-- Result: 0 duplicate order IDs found.
-- Status: PASS

SELECT COUNT(*) AS missing_order_ids
FROM raw.orders
WHERE order_id IS NULL
   OR TRIM(order_id) = ''
   OR UPPER(TRIM(order_id)) = 'NULL';
-- Result: 0 missing order IDs found.
-- Status: PASS

-- Table: raw.products
SELECT product_id, COUNT(*) AS occurrences
FROM raw.products
GROUP BY product_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
-- Result: 0 duplicate product IDs found.
-- Status: PASS

SELECT COUNT(*) AS missing_product_ids
FROM raw.products
WHERE product_id IS NULL
   OR TRIM(product_id) = ''
   OR UPPER(TRIM(product_id)) = 'NULL';
-- Result: 0 missing product IDs found.
-- Status: PASS

-- Table: raw.categories
SELECT category_id, COUNT(*) AS occurrences
FROM raw.categories
GROUP BY category_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
-- Result: 0 duplicate category IDs found.
-- Status: PASS

SELECT COUNT(*) AS missing_category_ids
FROM raw.categories
WHERE category_id IS NULL
   OR TRIM(category_id) = ''
   OR UPPER(TRIM(category_id)) = 'NULL';
-- Result: 0 missing category IDs found.
-- Status: PASS

-- Table: raw.order_details
-- Composite key: order_id, product_id
SELECT order_id, product_id, COUNT(*) AS occurrences
FROM raw.order_details
GROUP BY order_id, product_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
-- Result: 0 duplicate composite key order IDs and product IDs found.
-- Status: PASS

SELECT
    SUM(CASE WHEN order_id IS NULL OR TRIM(order_id) = '' OR UPPER(TRIM(order_id)) = 'NULL' THEN 1 ELSE 0 END) AS missing_order_ids,
    SUM(CASE WHEN product_id IS NULL OR TRIM(product_id) = '' OR UPPER(TRIM(product_id)) = 'NULL' THEN 1 ELSE 0 END) AS missing_product_ids
FROM raw.order_details;

-- Result: 0 missing order IDs and product IDs found.
-- Status: PASS

-- 3.2 Referential Integrity

-- Relationship: order_details -> orders
SELECT od.*
FROM raw.order_details AS od
LEFT JOIN raw.orders AS o
    ON od.order_id = o.order_id
WHERE o.order_id IS NULL;
-- Result: 0 orphan order references found.
-- Status: PASS

-- Relationship: order_details -> products
SELECT od.*
FROM raw.order_details AS od
LEFT JOIN raw.products AS p
    ON od.product_id = p.product_id
WHERE p.product_id IS NULL;
-- Result: 0 orphan product references found.
-- Status: PASS

-- Relationship: products -> categories
SELECT p.*
FROM raw.products AS p
LEFT JOIN raw.categories AS c
    ON p.category_id = c.category_id
WHERE c.category_id IS NULL;
-- Result: 0 orphan category references found.
-- Status: PASS

-- 3.3 Data Completeness

-- Table: raw.order_details
SELECT
    SUM(CASE WHEN unit_price IS NULL OR TRIM(unit_price) = '' OR UPPER(TRIM(unit_price)) = 'NULL' THEN 1 ELSE 0 END) AS missing_unit_prices,
    SUM(CASE WHEN quantity IS NULL OR TRIM(quantity) = '' OR UPPER(TRIM(quantity)) = 'NULL' THEN 1 ELSE 0 END) AS missing_quantities,
	SUM(CASE WHEN discount IS NULL OR TRIM(discount) = '' OR UPPER(TRIM(discount)) = 'NULL' THEN 1 ELSE 0 END) AS missing_discounts
FROM raw.order_details;
-- Result: 0 missing unit prices, quantities and discounts.
-- Status: PASS

-- Table: raw.orders
SELECT
    SUM(CASE WHEN order_date IS NULL OR TRIM(order_date) = '' OR UPPER(TRIM(order_date)) = 'NULL' THEN 1 ELSE 0 END) AS missing_order_dates
FROM raw.orders;
-- Result: 0 missing order dates found.
-- Status: PASS

-- Table: raw.products
SELECT COUNT(*) AS missing_product_names
FROM raw.products
WHERE product_name IS NULL
   OR TRIM(product_name) = ''
   OR UPPER(TRIM(product_name)) = 'NULL';
-- Result: 0 missing product names found.
-- Status: PASS

-- Table: raw.categories
SELECT COUNT(*) AS missing_category_names
FROM raw.categories
WHERE category_name IS NULL
   OR TRIM(category_name) = ''
   OR UPPER(TRIM(category_name)) = 'NULL';
-- Result: 0 missing category names found.
-- Status: PASS

-- 3.4 Data Type Validation
-- Table: raw.order_details

SELECT
    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(unit_price, 'numeric')
    ) AS invalid_unit_prices,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(quantity, 'integer')
    ) AS invalid_quantities,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(discount, 'numeric')
    ) AS invalid_discounts
FROM raw.order_details;
-- Result: 0 invalid unit prices, quantities and discounts.
-- Status: PASS

-- Table: raw.order_details
-- Validate composite key data types

SELECT
    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(order_id, 'integer')
    ) AS invalid_order_ids,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(product_id, 'integer')
    ) AS invalid_product_ids
FROM raw.order_details;
-- Result: 0 invalid order IDs and product IDs.
-- Status: PASS

-- Table: raw.orders
SELECT COUNT(*) FILTER (
    WHERE NOT pg_input_is_valid(order_id, 'integer')
) AS invalid_order_ids
FROM raw.orders;
-- Result: 0 invalid order IDs found.
-- Status: PASS

-- Table: raw.products
SELECT
    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(product_id, 'integer')
    ) AS invalid_product_ids,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(category_id, 'integer')
    ) AS invalid_category_ids
FROM raw.products;
-- Result: 0 invalid product IDs and category IDs found.
-- Status: PASS

-- Table: raw.categories
SELECT COUNT(*) FILTER (
    WHERE NOT pg_input_is_valid(category_id, 'integer')
) AS invalid_category_ids
FROM raw.categories;
-- Result: 0 invalid category IDs found.
-- Status: PASS

-- Key uniqueness after integer conversion

SELECT 'orders' AS table_name,
    COUNT(*) - COUNT(DISTINCT order_id::INTEGER)
    AS duplicate_keys
FROM raw.orders

UNION ALL

SELECT 'products',
    COUNT(*) - COUNT(DISTINCT product_id::INTEGER)
FROM raw.products

UNION ALL

SELECT 'categories',
    COUNT(*) - COUNT(DISTINCT category_id::INTEGER)
FROM raw.categories

UNION ALL

SELECT 'order_details',
    COUNT(*) - COUNT(DISTINCT (
        order_id::INTEGER, product_id::INTEGER
    ))
FROM raw.order_details;

-- Result: 0 duplicate keys after integer conversion
-- across all four tables.
-- Status: PASS

-- 3.4.5 Date Validation
-- Table: raw.orders
-- Inspect original date format

SELECT order_date
FROM raw.orders
LIMIT 10;

-- Validate order date data type

SELECT COUNT(*) FILTER (
    WHERE NOT pg_input_is_valid(order_date, 'date')
) AS invalid_order_dates
FROM raw.orders;

-- Result: 0 invalid order dates found.
-- Target data type: DATE.
-- Status: PASS


-- 3.5 Business Rules & Temporal Consistency
-- 3.5.1 Sales business rules

SELECT
    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC < 0
    ) AS negative_prices,

    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC = 0
    ) AS zero_prices,

    COUNT(*) FILTER (
        WHERE quantity::INTEGER <= 0
    ) AS invalid_quantities,

    COUNT(*) FILTER (
        WHERE discount::NUMERIC NOT BETWEEN 0 AND 1
    ) AS invalid_discounts

FROM raw.order_details;
-- Result: 0 negative prices, zero prices,
-- invalid quantities and out-of-range discounts.
-- Status: PASS

-- 3.5.2 Special numeric values

SELECT
    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC IN (
            'NaN', 'Infinity', '-Infinity'
        )
    ) AS special_prices,

    COUNT(*) FILTER (
        WHERE discount::NUMERIC IN (
            'NaN', 'Infinity', '-Infinity'
        )
    ) AS special_discounts

FROM raw.order_details;
-- Result: 0 special numeric values in unit_price
-- and discount.
-- Status: PASS

-- 3.5.3 Temporal coverage

SELECT
    MIN(order_date::DATE) AS first_order_date,
    MAX(order_date::DATE) AS last_order_date,
    COUNT(*) AS total_orders
FROM raw.orders;
-- Result: 830 orders from 1996-07-04 to 1998-05-06.
-- Consistent with the preliminary Excel exploration.
-- Status: PASS

-- 3.5.4 Monthly order distribution

SELECT
    DATE_TRUNC('month', order_date::DATE)::DATE
        AS order_month,
    COUNT(*) AS total_orders
FROM raw.orders
GROUP BY order_month
ORDER BY order_month;
-- Result: All six target months are represented.
-- Q1 1997: 92 orders.
-- Q1 1998: 182 orders.
-- Status: PASS (temporal coverage)

-- 3.5.5 Orders without order details

SELECT COUNT(*) AS orders_without_details
FROM raw.orders AS o
LEFT JOIN raw.order_details AS od
    ON o.order_id::INTEGER = od.order_id::INTEGER
WHERE od.order_id IS NULL;
-- Result: 0 orders without order details.
-- Status: PASS

-- 3.5.6 Row count consistency after joins

SELECT
    (SELECT COUNT(*) FROM raw.order_details)
        AS original_rows,

    COUNT(*) AS joined_rows

FROM raw.order_details AS od

INNER JOIN raw.orders AS o
    ON od.order_id::INTEGER = o.order_id::INTEGER

INNER JOIN raw.products AS p
    ON od.product_id::INTEGER = p.product_id::INTEGER

INNER JOIN raw.categories AS c
    ON p.category_id::INTEGER = c.category_id::INTEGER;
-- Result: 2155 original rows and 2155 joined rows.
-- No row loss or duplication after joins.
-- Status: PASS