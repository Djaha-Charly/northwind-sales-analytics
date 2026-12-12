-- Project: Northwind Traders
-- Phase 04: Data Preparation
-- Approach: Mission-oriented data cleaning

-- 4.2 Create CLEAN schema

CREATE SCHEMA IF NOT EXISTS clean;

-- 4.3.1 Create CLEAN categories table

CREATE TABLE IF NOT EXISTS clean.categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL
);

-- 4.3.2 Create CLEAN products table

CREATE TABLE IF NOT EXISTS clean.products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id INTEGER NOT NULL,

    FOREIGN KEY (category_id)
        REFERENCES clean.categories(category_id)
);

-- 4.3.3 Create CLEAN orders table

CREATE TABLE IF NOT EXISTS clean.orders (
    order_id INTEGER PRIMARY KEY,
    order_date DATE NOT NULL
);

-- 4.3.4 Create CLEAN order_details table

CREATE TABLE IF NOT EXISTS clean.order_details (
    order_id INTEGER,
    product_id INTEGER,
    unit_price NUMERIC NOT NULL,
    quantity INTEGER NOT NULL,
    discount NUMERIC NOT NULL,

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)
        REFERENCES clean.orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES clean.products(product_id),

    CHECK (unit_price > 0 AND unit_price < 'Infinity'::NUMERIC),
    CHECK (quantity > 0),
    CHECK (discount BETWEEN 0 AND 1)
);

-- 4.4.1 Populate CLEAN categories

INSERT INTO clean.categories (
    category_id,
    category_name
)
SELECT
    category_id::INTEGER,
    category_name
FROM raw.categories;

-- 4.4.2 Populate CLEAN products

INSERT INTO clean.products (
    product_id,
    product_name,
    category_id
)
SELECT
    product_id::INTEGER,
    product_name,
    category_id::INTEGER
FROM raw.products;

-- 4.4.3 Populate CLEAN orders

INSERT INTO clean.orders (
    order_id,
    order_date
)
SELECT
    order_id::INTEGER,
    order_date::DATE
FROM raw.orders;

-- 4.4.4 Populate CLEAN order_details

INSERT INTO clean.order_details (
    order_id,
    product_id,
    unit_price,
    quantity,
    discount
)
SELECT
    order_id::INTEGER,
    product_id::INTEGER,
    unit_price::NUMERIC,
    quantity::INTEGER,
    discount::NUMERIC
FROM raw.order_details;

-- 4.5.1 Row count reconciliation: RAW vs CLEAN

SELECT
    'categories' AS table_name,
    (SELECT COUNT(*) FROM raw.categories) AS raw_rows,
    (SELECT COUNT(*) FROM clean.categories) AS clean_rows

UNION ALL

SELECT
    'products',
    (SELECT COUNT(*) FROM raw.products),
    (SELECT COUNT(*) FROM clean.products)

UNION ALL

SELECT
    'orders',
    (SELECT COUNT(*) FROM raw.orders),
    (SELECT COUNT(*) FROM clean.orders)

UNION ALL

SELECT
    'order_details',
    (SELECT COUNT(*) FROM raw.order_details),
    (SELECT COUNT(*) FROM clean.order_details);
-- Result: All RAW and CLEAN row counts match.
-- Total: 3070 rows preserved across all four tables.
-- Status: PASS

-- 4.5.2 Data value reconciliation
-- Table: order_details

SELECT
    order_id::INTEGER,
    product_id::INTEGER,
    unit_price::NUMERIC,
    quantity::INTEGER,
    discount::NUMERIC
FROM raw.order_details

EXCEPT

SELECT
    order_id,
    product_id,
    unit_price,
    quantity,
    discount
FROM clean.order_details;
-- Result: 0 discrepancies between RAW and CLEAN order_details.
-- Status: PASS

-- Table: categories

SELECT category_id::INTEGER, category_name
FROM raw.categories

EXCEPT

SELECT category_id, category_name
FROM clean.categories;
-- Result: 0 discrepancies between RAW and CLEAN categories.
-- Status: PASS

-- Table: products

SELECT product_id::INTEGER, product_name, category_id::INTEGER
FROM raw.products

EXCEPT

SELECT product_id, product_name, category_id
FROM clean.products;
-- Result: 0 discrepancies between RAW and CLEAN products.
-- Status: PASS

-- Table: orders

SELECT order_id::INTEGER, order_date::DATE
FROM raw.orders

EXCEPT

SELECT order_id, order_date
FROM clean.orders;
-- Result: 0 discrepancies between RAW and CLEAN orders.
-- Status: PASS

-- INITIAL DATA PREPARATION SUMMARY
-- Tables created: 4
-- Columns retained: 12 out of 33
-- Total rows preserved: 3070
-- Row count reconciliation: PASS
-- Data value reconciliation: PASS
-- RAW data preserved without modifications.
-- Status: READY FOR STATISTICAL ANALYSIS