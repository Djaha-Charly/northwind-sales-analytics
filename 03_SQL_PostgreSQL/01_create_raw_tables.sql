
-- Project: Northwind Traders
-- Phase: Raw Data Layer
-- Script: 01_create_raw_tables.sql

CREATE SCHEMA IF NOT EXISTS raw;

-- 1. Categories
CREATE TABLE IF NOT EXISTS raw.categories (
    category_id TEXT,
    category_name TEXT,
    description TEXT,
    picture TEXT
);

-- 2. Products
CREATE TABLE IF NOT EXISTS raw.products (
    product_id TEXT,
    product_name TEXT,
    supplier_id TEXT,
    category_id TEXT,
    quantity_per_unit TEXT,
    unit_price TEXT,
    units_in_stock TEXT,
    units_on_order TEXT,
    reorder_level TEXT,
    discontinued TEXT
);

-- 3. Orders
CREATE TABLE IF NOT EXISTS raw.orders (
    order_id TEXT,
    customer_id TEXT,
    employee_id TEXT,
    order_date TEXT,
    required_date TEXT,
    shipped_date TEXT,
    ship_via TEXT,
    freight TEXT,
    ship_name TEXT,
    ship_address TEXT,
    ship_city TEXT,
    ship_region TEXT,
    ship_postal_code TEXT,
    ship_country TEXT
);

-- 4. Order Details
CREATE TABLE IF NOT EXISTS raw.order_details (
    order_id TEXT,
    product_id TEXT,
    unit_price TEXT,
    quantity TEXT,
    discount TEXT
);
