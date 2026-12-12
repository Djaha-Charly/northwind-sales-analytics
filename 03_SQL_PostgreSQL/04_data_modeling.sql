-- Project: Northwind Traders
-- Phase 05: Data Analysis
-- Analytical Data Modeling

-- 5.1 Create ANALYTICS schema

CREATE SCHEMA IF NOT EXISTS analytics;

-- 5.3 Create Sales Analytical VIEW

CREATE OR REPLACE VIEW analytics.sales AS

SELECT
    od.order_id,
    o.order_date,
    od.product_id,
    p.product_name,
    p.category_id,
    c.category_name,
    od.unit_price,
    od.quantity,
    od.discount,

    -- Business calculations
    od.unit_price * od.quantity AS gross_revenue,
    od.unit_price * od.quantity * od.discount AS discount_amount,
    od.unit_price * od.quantity * (1 - od.discount) AS net_revenue

FROM clean.order_details AS od

LEFT JOIN clean.orders AS o
    ON od.order_id = o.order_id

LEFT JOIN clean.products AS p
    ON od.product_id = p.product_id

LEFT JOIN clean.categories AS c
    ON p.category_id = c.category_id;

-- 5.4.1 Row Count Reconciliation

SELECT
    (SELECT COUNT(*) FROM clean.order_details)
        AS source_rows,
    (SELECT COUNT(*) FROM analytics.sales)
        AS view_rows;
-- Result: source_rows = 2155, view_rows = 2155.
-- No net change in row count.
-- Status: PASS.

-- 5.4.2 Granularity Validation

SELECT
    order_id,
    product_id,
    COUNT(*) AS occurrence_count
FROM analytics.sales
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;
-- Result: 0 duplicate order_id and product_id combinations.
-- Original sales line granularity preserved.
-- Status: PASS.

-- 5.4.3 JOIN Completeness Validation

SELECT
    COUNT(*) FILTER (WHERE order_date IS NULL)
        AS missing_order_dates,

    COUNT(*) FILTER (WHERE product_name IS NULL)
        AS missing_product_names,

    COUNT(*) FILTER (WHERE category_id IS NULL)
        AS missing_category_ids,

    COUNT(*) FILTER (WHERE category_name IS NULL)
        AS missing_category_names

FROM analytics.sales;
-- Result: 0 missing order dates, product names,
-- category IDs and category names.
-- All sales lines have matching related records.
-- Status: PASS.

-- 5.4.4 Financial Calculation Validation

SELECT
    COUNT(*) FILTER (
        WHERE gross_revenue - discount_amount
        IS DISTINCT FROM net_revenue
    ) AS revenue_mismatches,

    COUNT(*) FILTER (
        WHERE net_revenue > gross_revenue
    ) AS invalid_net_revenue,

    COUNT(*) FILTER (
        WHERE discount_amount < 0
    ) AS negative_discounts,

    COUNT(*) FILTER (
        WHERE net_revenue < 0
    ) AS negative_net_revenue

FROM analytics.sales;
-- Result: 0 revenue mismatches, 0 invalid net revenues,
-- 0 negative discounts and 0 negative net revenues.
-- Financial calculations are internally consistent.
-- Status: PASS.

-- 5.4.5 Revenue Reconciliation

SELECT
    source_revenue,
    view_revenue,
    source_revenue - view_revenue AS revenue_difference

FROM
    (
        SELECT SUM(unit_price * quantity * (1 - discount))
            AS source_revenue
        FROM clean.order_details
    ) AS source

CROSS JOIN
    (
        SELECT SUM(net_revenue) AS view_revenue
        FROM analytics.sales
    ) AS analytical;
-- Result: source_revenue = 1265793.0395.
-- View_revenue = 1265793.0395.
-- Revenue_difference = 0.0000.
-- Total net revenue fully reconciled.
-- Status: PASS.

-- 5.5 ANALYTICAL MODELING SUMMARY
--
-- Analytical schema: analytics
-- Analytical view: analytics.sales
-- Source tables: 4
-- Total columns: 12
-- Calculated columns: 3
-- Sales lines preserved: 2155
-- Granularity: one product per order
--
-- Row count reconciliation: PASS
-- Granularity validation: PASS
-- JOIN completeness: PASS
-- Financial calculation validation: PASS
-- Revenue reconciliation: PASS
--
-- Status: READY FOR KPI ANALYSIS.