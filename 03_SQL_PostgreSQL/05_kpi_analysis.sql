-- Project: Northwind Traders
-- Phase 05: Data Analysis
-- Business KPI Analysis

-- 5.6.1 Business Objective and Analysis Periods
--
-- Objective: Analyze net revenue growth,
-- identify its main drivers and support
-- commercial decision-making.
--
-- Reference period: Q1 1997
-- Comparison period: Q1 1998
-- Data source: analytics.sales

-- 5.6.2 Net Revenue by Year — Q1 Comparison

SELECT
    EXTRACT(YEAR FROM order_date)::INT AS year,
    SUM(net_revenue) AS net_revenue
FROM analytics.sales
WHERE EXTRACT(QUARTER FROM order_date) = 1
    AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;
-- Result:
-- Q1 1997 net revenue = 138288.9250
-- Q1 1998 net revenue = 298491.5530
-- Net revenue more than doubled.

-- 5.6.2.1 Absolute and Relative Revenue Growth

WITH quarterly_revenue AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(net_revenue) AS net_revenue
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY EXTRACT(YEAR FROM order_date)
),

revenue_comparison AS (
    SELECT
        year,
        net_revenue,
        LAG(net_revenue) OVER (
            ORDER BY year
        ) AS previous_revenue
    FROM quarterly_revenue
)

SELECT
    year,
    net_revenue,
    previous_revenue,

    net_revenue - previous_revenue
        AS absolute_revenue_growth,

    ROUND(
        (net_revenue - previous_revenue)
        / NULLIF(previous_revenue, 0) * 100, 2
    ) AS revenue_growth_pct

FROM revenue_comparison
ORDER BY year;
-- Results:
-- Q1 1997 net revenue = 138288.9250
-- Q1 1998 net revenue = 298491.5530
-- Absolute revenue growth = 160202.6280
-- Revenue growth rate = 115.85%
--
-- Business interpretation:
-- Net revenue more than doubled between
-- Q1 1997 and Q1 1998, showing significant
-- year-over-year growth.
--
-- Further analysis is required to determine
-- the contribution of order volume, sales
-- quantity, prices, product mix and discounts
-- to overall revenue growth.

-- 5.6.3 Order Analysis
-- 5.6.3.1 Total Orders by Year

SELECT
    EXTRACT(YEAR FROM order_date)::INT AS year,
    COUNT(DISTINCT order_id) AS total_orders
FROM analytics.sales
WHERE EXTRACT(QUARTER FROM order_date) = 1
    AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;
-- Results:
-- Q1 1997 total orders = 92
-- Q1 1998 total orders = 182
--
-- Business interpretation:
-- The number of orders almost doubled
-- between the two comparable quarters.
--
-- Further analysis is required to evaluate
-- order growth and average order value (AOV)
-- as drivers of net revenue growth.

-- 5.6.3.2 Order Growth and Average Order Value
WITH quarterly_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INT AS year,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(net_revenue) AS net_revenue,
        SUM(net_revenue) /
            NULLIF(COUNT(DISTINCT order_id), 0) AS aov
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY EXTRACT(YEAR FROM order_date)
),
order_comparison AS (
    SELECT
        *,
        LAG(total_orders) OVER (ORDER BY year)
            AS previous_orders,
        LAG(aov) OVER (ORDER BY year)
            AS previous_aov
    FROM quarterly_orders
)
SELECT
    year,
    total_orders,
    previous_orders,
    ROUND(
        (total_orders - previous_orders)::NUMERIC
        / NULLIF(previous_orders, 0) * 100, 2
    ) AS order_growth_pct,
    ROUND(aov, 2) AS average_order_value,
    ROUND(
        (aov - previous_aov)
        / NULLIF(previous_aov, 0) * 100, 2
    ) AS aov_growth_pct
FROM order_comparison
ORDER BY year;
-- Results:
-- Q1 1997 total orders = 92
-- Q1 1998 total orders = 182
-- Order growth rate = 97.83%
--
-- Q1 1997 average order value = 1503.14
-- Q1 1998 average order value = 1640.06
-- AOV growth rate = 9.11%
--
-- Business interpretation:
-- Revenue growth was primarily driven by
-- an increase in the number of orders.
-- The increase in average order value
-- also contributed positively to revenue growth.
--
-- Further analysis is required to evaluate
-- sales volume, prices, product mix and discounts.

-- 5.6.4 Sales Volume Analysis
-- 5.6.4.1 Total Units Sold by Year

SELECT
    EXTRACT(YEAR FROM order_date)::INT AS year,
    SUM(quantity) AS total_units_sold
FROM analytics.sales
WHERE EXTRACT(QUARTER FROM order_date) = 1
    AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;
-- Results:
-- Q1 1997 total units sold = 6303
-- Q1 1998 total units sold = 10646
--
-- Business interpretation:
-- Total sales volume increased significantly
-- between Q1 1997 and Q1 1998.
--
-- Further analysis is required to evaluate
-- sales volume growth and the average
-- number of units sold per order.

-- 5.6.4.2 Sales Volume Growth and Average Units per Order

WITH quarterly_volume AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_units_sold,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity)::NUMERIC /
            NULLIF(COUNT(DISTINCT order_id), 0)
            AS avg_units_per_order
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY EXTRACT(YEAR FROM order_date)
),
volume_comparison AS (
    SELECT
        *,
        LAG(total_units_sold) OVER (ORDER BY year)
            AS previous_units,
        LAG(avg_units_per_order) OVER (ORDER BY year)
            AS previous_avg_units
    FROM quarterly_volume
)
SELECT
    year,
    total_units_sold,
    ROUND(
        (total_units_sold - previous_units)::NUMERIC
        / NULLIF(previous_units, 0) * 100, 2
    ) AS volume_growth_pct,
    ROUND(avg_units_per_order, 2)
        AS average_units_per_order,
    ROUND(
        (avg_units_per_order - previous_avg_units)
        / NULLIF(previous_avg_units, 0) * 100, 2
    ) AS avg_units_growth_pct
FROM volume_comparison
ORDER BY year;
-- Results:
-- Q1 1997 total units sold = 6303
-- Q1 1998 total units sold = 10646
-- Sales volume growth rate = 68.90%
--
-- Q1 1997 average units per order = 68.51
-- Q1 1998 average units per order = 58.49
-- Average units per order growth = -14.62%
--
-- Business interpretation:
-- Total sales volume increased despite a
-- decrease in the average units per order.
-- Average order value increased by 9.11%,
-- indicating higher average revenue per unit.
--
-- Further analysis of prices, product mix
-- and discounts is required to identify
-- the underlying revenue growth drivers.

-- 5.6.5 Category Analysis
-- 5.6.5.1 Category Revenue Growth and Contribution

WITH category_revenue AS (
    SELECT
        category_id,
        category_name,
        COALESCE(SUM(net_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1997
        ), 0) AS revenue_1997,
        COALESCE(SUM(net_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1998
        ), 0) AS revenue_1998
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY category_id, category_name
),
category_growth AS (
    SELECT
        *,
        revenue_1998 - revenue_1997 AS absolute_growth
    FROM category_revenue
)
SELECT
    category_name,
    ROUND(revenue_1997, 2) AS revenue_1997,
    ROUND(revenue_1998, 2) AS revenue_1998,
    ROUND(absolute_growth, 2) AS absolute_growth,
    ROUND(
        absolute_growth
        / NULLIF(revenue_1997, 0) * 100, 2
    ) AS growth_pct,
    ROUND(
        absolute_growth
        / NULLIF(SUM(absolute_growth) OVER (), 0)
        * 100, 2
    ) AS growth_contribution_pct
FROM category_growth
ORDER BY absolute_growth DESC;
-- Results:
-- All eight product categories recorded
-- positive year-over-year revenue growth.
--
-- Beverages:
-- Absolute revenue growth = 54219.25
-- Growth contribution = 33.84%
--
-- Seafood:
-- Highest revenue growth rate = 370.78%
-- Growth contribution = 16.91%
--
-- Confections:
-- Growth contribution = 15.27%
--
-- Business interpretation:
-- Beverages, Seafood and Confections together
-- accounted for approximately 66% of total
-- net revenue growth.
--
-- Further product-level analysis is required
-- to determine the contribution of prices,
-- sales volume, product mix and discounts.

-- 5.6.6 Product Analysis
-- 5.6.6.1 Product Revenue Growth and Contribution

WITH product_revenue AS (
    SELECT
        product_id,
        product_name,
        category_name,
        COALESCE(SUM(net_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1997
        ), 0) AS revenue_1997,
        COALESCE(SUM(net_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1998
        ), 0) AS revenue_1998
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name, category_name
),
product_growth AS (
    SELECT
        *,
        revenue_1998 - revenue_1997 AS absolute_growth
    FROM product_revenue
)
SELECT
    product_name,
    category_name,
    ROUND(revenue_1997, 2) AS revenue_1997,
    ROUND(revenue_1998, 2) AS revenue_1998,
    ROUND(absolute_growth, 2) AS absolute_growth,
    ROUND(
        absolute_growth
        / NULLIF(revenue_1997, 0) * 100, 2
    ) AS growth_pct,
    ROUND(
        absolute_growth
        / NULLIF(SUM(absolute_growth) OVER (), 0)
        * 100, 2
    ) AS growth_contribution_pct
FROM product_growth
ORDER BY absolute_growth DESC;
-- Results:
-- Several products in Beverages, Seafood
-- and Confections contributed significantly
-- to total net revenue growth.
--
-- Some products recorded negative growth,
-- partially offsetting the positive results.
--
-- Business interpretation:
-- Revenue growth is not evenly distributed
-- across all products.
--
-- Further analysis is required to evaluate
-- the impact of price changes, sales volume,
-- product mix and discounts on revenue growth.

-- 5.6.7 Discount Analysis
-- 5.6.7.1 Discount Impact by Year

SELECT
    EXTRACT(YEAR FROM order_date)::INT AS year,
    ROUND(SUM(gross_revenue), 2)
        AS gross_revenue,
    ROUND(SUM(discount_amount), 2)
        AS total_discount_amount,
    ROUND(SUM(net_revenue), 2)
        AS net_revenue,
    ROUND(
        SUM(discount_amount) /
        NULLIF(SUM(gross_revenue), 0) * 100, 2
    ) AS effective_discount_pct
FROM analytics.sales
WHERE EXTRACT(QUARTER FROM order_date) = 1
    AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY year;
-- Discount Analysis — Business Insights
--
-- Total discount amount increased between Q1 1997
-- and Q1 1998, alongside strong gross revenue growth.
--
-- However, the weighted discount rate decreased
-- from 6.49% to 5.31% (-1.18 percentage points).
--
-- The company generated substantially higher revenue
-- while reducing the relative impact of discounts
-- on gross revenue.
--
-- The lower weighted discount rate had a favorable
-- impact on net revenue, all else being equal.
--
-- Further analysis is required to quantify the
-- contribution of pricing, sales volume, product
-- mix and discounts to overall revenue growth.
--
-- The underlying reasons for the change in the
-- weighted discount rate cannot be confirmed
-- with the available data.

-- 5.6.8.1 Product-Level Revenue Drivers

SELECT
    product_id,
    product_name,
    EXTRACT(YEAR FROM order_date)::INT AS year,
    SUM(quantity) AS total_quantity,
    SUM(gross_revenue) AS gross_revenue,
    SUM(discount_amount) AS discount_amount,
    SUM(net_revenue) AS net_revenue,

    SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
        AS weighted_avg_price

FROM analytics.sales

WHERE EXTRACT(QUARTER FROM order_date) = 1
    AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)

GROUP BY
    product_id,
    product_name,
    EXTRACT(YEAR FROM order_date)

ORDER BY product_id, year;

-- 5.6.8.2 Price Effect Calculation

WITH product_periods AS (
    SELECT
        product_id,
        product_name,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_quantity,
        SUM(gross_revenue) AS gross_revenue,
        SUM(net_revenue) AS net_revenue,
        SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
            AS weighted_avg_price
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name,
        EXTRACT(YEAR FROM order_date)
),

product_comparison AS (
    SELECT
        product_id,
        product_name,

        MAX(weighted_avg_price) FILTER (
            WHERE year = 1997
        ) AS price_1997,

        MAX(weighted_avg_price) FILTER (
            WHERE year = 1998
        ) AS price_1998,

        SUM(total_quantity) FILTER (
            WHERE year = 1998
        ) AS quantity_1998

    FROM product_periods
    GROUP BY product_id, product_name
)

SELECT
    product_id,
    product_name,
    price_1997,
    price_1998,
    quantity_1998,

    (price_1998 - price_1997) * quantity_1998
        AS price_effect

FROM product_comparison

WHERE price_1997 IS NOT NULL
    AND price_1998 IS NOT NULL

ORDER BY price_effect DESC;


-- 5.6.8.3 Total Price Effect

WITH product_periods AS (
    SELECT
        product_id,
        product_name,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_quantity,
        SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
            AS weighted_avg_price
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name,
        EXTRACT(YEAR FROM order_date)
),

product_comparison AS (
    SELECT
        product_id,
        product_name,

        MAX(weighted_avg_price) FILTER (
            WHERE year = 1997
        ) AS price_1997,

        MAX(weighted_avg_price) FILTER (
            WHERE year = 1998
        ) AS price_1998,

        SUM(total_quantity) FILTER (
            WHERE year = 1998
        ) AS quantity_1998

    FROM product_periods
    GROUP BY product_id, product_name
)

SELECT
    COUNT(*) AS comparable_products,

    SUM(
        (price_1998 - price_1997) * quantity_1998
    ) AS total_price_effect

FROM product_comparison

WHERE price_1997 IS NOT NULL
    AND price_1998 IS NOT NULL;
	
-- Result:
-- Comparable products = 67.
-- Total price effect = 58894.12.
--
-- Using Q1 1998 quantities as a reference,
-- price increases contributed 58894.12
-- to gross revenue growth for comparable products.
--
-- Status: VALIDATED.

-- 5.6.8.4 Volume Effect Calculation

WITH product_periods AS (
    SELECT
        product_id,
        product_name,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_quantity,
        SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
            AS weighted_avg_price
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name,
        EXTRACT(YEAR FROM order_date)
),
product_comparison AS (
    SELECT
        product_id,
        product_name,
        MAX(weighted_avg_price) FILTER (
            WHERE year = 1997
        ) AS price_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1997
        ) AS quantity_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1998
        ) AS quantity_1998
    FROM product_periods
    GROUP BY product_id, product_name
)
SELECT
    product_id,
    product_name,
    price_1997,
    quantity_1997,
    quantity_1998,
    (quantity_1998 - quantity_1997) AS quantity_change,
    (quantity_1998 - quantity_1997) * price_1997
        AS volume_effect
FROM product_comparison
WHERE quantity_1997 > 0
    AND quantity_1998 > 0
ORDER BY volume_effect DESC;


-- 5.6.8.5 Total Volume Effect

WITH product_periods AS (
    SELECT
        product_id,
        product_name,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_quantity,
        SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
            AS weighted_avg_price
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name,
        EXTRACT(YEAR FROM order_date)
),
product_comparison AS (
    SELECT
        product_id,
        product_name,
        MAX(weighted_avg_price) FILTER (
            WHERE year = 1997
        ) AS price_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1997
        ) AS quantity_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1998
        ) AS quantity_1998
    FROM product_periods
    GROUP BY product_id, product_name
)
SELECT
    COUNT(*) AS comparable_products,
    SUM(
        (quantity_1998 - quantity_1997) * price_1997
    ) AS total_volume_effect
FROM product_comparison
WHERE quantity_1997 > 0
    AND quantity_1998 > 0;

-- Result:
-- Comparable products = 67.
-- Total volume effect = 90352.50.
-- Volume effect includes product mix variations.
-- Status: VALIDATED.


-- 5.6.8.6 Pure Volume and Product Mix Effect

WITH product_periods AS (
    SELECT
        product_id,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(quantity) AS total_quantity,
        SUM(gross_revenue) / NULLIF(SUM(quantity), 0)
            AS weighted_avg_price
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, EXTRACT(YEAR FROM order_date)
),
product_comparison AS (
    SELECT
        product_id,
        MAX(weighted_avg_price) FILTER (
            WHERE year = 1997
        ) AS price_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1997
        ) AS quantity_1997,
        SUM(total_quantity) FILTER (
            WHERE year = 1998
        ) AS quantity_1998
    FROM product_periods
    GROUP BY product_id
),
totals AS (
    SELECT
        SUM(quantity_1997) AS q97,
        SUM(quantity_1998) AS q98,
        SUM(price_1997 * quantity_1997) AS revenue_1997,
        SUM(price_1997 * (quantity_1998 - quantity_1997))
            AS total_volume_effect
    FROM product_comparison
    WHERE quantity_1997 > 0
        AND quantity_1998 > 0
)
SELECT
    q97,
    q98,
    revenue_1997 / NULLIF(q97, 0)
        AS baseline_avg_price,
    (q98 - q97) * revenue_1997 / NULLIF(q97, 0)
        AS pure_volume_effect,
    total_volume_effect -
        (q98 - q97) * revenue_1997 / NULLIF(q97, 0)
        AS product_mix_effect,
    total_volume_effect
FROM totals;

-- Result:
-- Comparable products = 67.
-- Total volume effect = 90352.50.
-- Volume effect includes product mix variations.
-- Status: VALIDATED.


-- 5.6.8.7 Product Entry and Exit Effect

WITH product_comparison AS (
    SELECT
        product_id,
        product_name,
        COALESCE(SUM(quantity) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1997
        ), 0) AS quantity_1997,
        COALESCE(SUM(quantity) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1998
        ), 0) AS quantity_1998,
        COALESCE(SUM(gross_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1997
        ), 0) AS revenue_1997,
        COALESCE(SUM(gross_revenue) FILTER (
            WHERE EXTRACT(YEAR FROM order_date) = 1998
        ), 0) AS revenue_1998
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY product_id, product_name
)
SELECT
    product_id,
    product_name,
    quantity_1997,
    quantity_1998,
    revenue_1997,
    revenue_1998,
    CASE
        WHEN quantity_1997 = 0 THEN 'Entry'
        ELSE 'Exit'
    END AS effect_type,
    revenue_1998 - revenue_1997 AS revenue_effect
FROM product_comparison
WHERE (quantity_1997 = 0 AND quantity_1998 > 0)
   OR (quantity_1997 > 0 AND quantity_1998 = 0)
ORDER BY revenue_effect DESC;

-- Results:
-- Entry products = 7.
-- Exit products = 2.
-- Entry effect = 21217.00.
-- Exit effect = -3101.40.
-- Total entry and exit effect = 18115.60.
-- Status: VALIDATED.

-- 5.6.8.8 Discount Effect

WITH period_revenue AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INT AS year,
        SUM(gross_revenue) AS gross_revenue,
        SUM(net_revenue) AS net_revenue,
        SUM(gross_revenue - net_revenue)
            AS total_discount
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
    GROUP BY EXTRACT(YEAR FROM order_date)
),
period_comparison AS (
    SELECT
        MAX(gross_revenue) FILTER (
            WHERE year = 1997
        ) AS gross_1997,
        MAX(gross_revenue) FILTER (
            WHERE year = 1998
        ) AS gross_1998,
        MAX(net_revenue) FILTER (
            WHERE year = 1997
        ) AS net_1997,
        MAX(net_revenue) FILTER (
            WHERE year = 1998
        ) AS net_1998,
        MAX(total_discount) FILTER (
            WHERE year = 1997
        ) AS discount_1997,
        MAX(total_discount) FILTER (
            WHERE year = 1998
        ) AS discount_1998
    FROM period_revenue
)
SELECT
    gross_1997,
    gross_1998,
    gross_1998 - gross_1997 AS gross_revenue_growth,
    discount_1997,
    discount_1998,
    discount_1997 - discount_1998 AS discount_effect,
    net_1997,
    net_1998,
    net_1998 - net_1997 AS net_revenue_growth
FROM period_comparison;

-- Results:
-- Gross revenue growth = 167362.22.
-- Discount effect = -7159.592.
-- Net revenue growth = 160202.628.
-- Status: VALIDATED.

-- 5.6.8.9 Final Revenue Reconciliation

WITH sales_periods AS (
    SELECT
        product_id,
        EXTRACT(YEAR FROM order_date)::INT AS year,
        quantity,
        gross_revenue,
        net_revenue
    FROM analytics.sales
    WHERE EXTRACT(QUARTER FROM order_date) = 1
        AND EXTRACT(YEAR FROM order_date) IN (1997, 1998)
),
product_comparison AS (
    SELECT
        product_id,
        COALESCE(SUM(quantity) FILTER (
            WHERE year = 1997), 0) AS q97,
        COALESCE(SUM(quantity) FILTER (
            WHERE year = 1998), 0) AS q98,
        COALESCE(SUM(gross_revenue) FILTER (
            WHERE year = 1997), 0) AS g97,
        COALESCE(SUM(gross_revenue) FILTER (
            WHERE year = 1998), 0) AS g98
    FROM sales_periods
    GROUP BY product_id
),
product_effects AS (
    SELECT
        *,
        g97::NUMERIC / NULLIF(q97, 0) AS p97,
        g98::NUMERIC / NULLIF(q98, 0) AS p98
    FROM product_comparison
),
effects AS (
    SELECT
        SUM((p98 - p97) * q98) FILTER (
            WHERE q97 > 0 AND q98 > 0
        ) AS price_effect,

        SUM((q98 - q97) * p97) FILTER (
            WHERE q97 > 0 AND q98 > 0
        ) AS volume_effect,

        SUM(q98 - q97) FILTER (
            WHERE q97 > 0 AND q98 > 0
        ) * SUM(g97) FILTER (
            WHERE q97 > 0 AND q98 > 0
        )::NUMERIC / NULLIF(SUM(q97) FILTER (
            WHERE q97 > 0 AND q98 > 0
        ), 0) AS pure_volume_effect,

        SUM(g98) FILTER (
            WHERE q97 = 0 AND q98 > 0
        ) AS entry_effect,

        -SUM(g97) FILTER (
            WHERE q97 > 0 AND q98 = 0
        ) AS exit_effect
    FROM product_effects
),
actual AS (
    SELECT
        SUM(gross_revenue) FILTER (WHERE year = 1998)
        - SUM(gross_revenue) FILTER (WHERE year = 1997)
            AS actual_gross_growth,

        SUM(net_revenue) FILTER (WHERE year = 1998)
        - SUM(net_revenue) FILTER (WHERE year = 1997)
            AS actual_net_growth,

        SUM(gross_revenue - net_revenue)
            FILTER (WHERE year = 1997)
        - SUM(gross_revenue - net_revenue)
            FILTER (WHERE year = 1998)
            AS discount_effect
    FROM sales_periods
),
reconciliation AS (
    SELECT
        price_effect,
        pure_volume_effect,
        volume_effect - pure_volume_effect
            AS product_mix_effect,
        entry_effect,
        exit_effect,
        discount_effect,
        price_effect + volume_effect
            + entry_effect + exit_effect
            AS calculated_gross_growth,
        price_effect + volume_effect
            + entry_effect + exit_effect
            + discount_effect
            AS calculated_net_growth,
        actual_gross_growth,
        actual_net_growth
    FROM effects
    CROSS JOIN actual
)
SELECT
    *,
    ROUND((actual_gross_growth
        - calculated_gross_growth)::NUMERIC, 6)
        AS gross_reconciliation_difference,
    ROUND((actual_net_growth
        - calculated_net_growth)::NUMERIC, 6)
        AS net_reconciliation_difference
FROM reconciliation;

-- Results:
-- Calculated gross revenue growth = 167362.22.
-- Actual gross revenue growth = 167362.22.
-- Calculated net revenue growth = 160202.628.
-- Actual net revenue growth = 160202.628.
--
-- Gross reconciliation difference = 0.000000.
-- Net reconciliation difference = 0.000000.
--
-- Revenue growth decomposition: VALIDATED.

-- 5.7.1 Analytics Schema Inventory

SELECT
    table_schema,
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'analytics'
ORDER BY table_type, table_name;

-- 5.7.2 Sales View Structure

SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'analytics'
    AND table_name = 'sales'
ORDER BY ordinal_position;

-- 5.7.3 Fact Sales Validation

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT product_id) AS total_products,
    COUNT(DISTINCT category_id) AS total_categories,

    COUNT(DISTINCT (order_id, product_id))
        AS distinct_order_product_pairs,

    COUNT(*) - COUNT(DISTINCT (order_id, product_id))
        AS duplicate_pairs,

    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS null_order_ids,

    COUNT(*) FILTER (
        WHERE product_id IS NULL
    ) AS null_product_ids,

    COUNT(*) FILTER (
        WHERE order_date IS NULL
    ) AS null_order_dates

FROM analytics.sales;

-- Results:
-- Total sales rows = 2155.
-- Total orders = 830.
-- Total products = 77.
-- Total categories = 8.
-- Duplicate order-product pairs = 0.
-- Null order IDs = 0.
-- Null product IDs = 0.
-- Null order dates = 0.
-- Fact Sales grain: one row per order-product pair.
-- Status: VALIDATED.

-- 5.7.4 Product Dimension Validation

WITH product_check AS (
    SELECT
        product_id,
        COUNT(DISTINCT product_name) AS name_count,
        COUNT(DISTINCT category_id) AS category_count,
        COUNT(DISTINCT category_name) AS category_name_count,
        COUNT(*) FILTER (
            WHERE product_name IS NULL
               OR category_id IS NULL
               OR category_name IS NULL
        ) AS null_attributes
    FROM analytics.sales
    GROUP BY product_id
)
SELECT
    COUNT(*) AS total_products,
    COUNT(*) FILTER (
        WHERE name_count <> 1
    ) AS inconsistent_names,
    COUNT(*) FILTER (
        WHERE category_count <> 1
    ) AS inconsistent_categories,
    COUNT(*) FILTER (
        WHERE category_name_count <> 1
    ) AS inconsistent_category_names,
    COUNT(*) FILTER (
        WHERE null_attributes > 0
    ) AS products_with_null_attributes
FROM product_check;
-- Results:
-- Total products = 77.
-- Inconsistent product names = 0.
-- Inconsistent categories = 0.
-- Inconsistent category names = 0.
-- Products with null attributes = 0.
-- Status: VALIDATED.

-- 5.7.5.1 Fact Sales View

CREATE OR REPLACE VIEW analytics.fact_sales AS
SELECT
    order_id,
    order_date,
    product_id,
    unit_price,
    quantity,
    discount,
    gross_revenue,
    discount_amount,
    net_revenue
FROM analytics.sales;

-- 5.7.5.2 Product Dimension View

CREATE OR REPLACE VIEW analytics.dim_product AS
SELECT DISTINCT
    product_id,
    product_name,
    category_id,
    category_name
FROM analytics.sales;

---------
SELECT
    (SELECT COUNT(*)
     FROM analytics.fact_sales) AS fact_rows,

    (SELECT COUNT(*)
     FROM analytics.dim_product) AS product_rows,

    (SELECT COUNT(DISTINCT product_id)
     FROM analytics.dim_product) AS unique_products,

    (SELECT COUNT(*)
     FROM analytics.fact_sales AS f
     LEFT JOIN analytics.dim_product AS p
         ON f.product_id = p.product_id
     WHERE p.product_id IS NULL) AS unmatched_rows;

-- Results:
-- Fact sales rows = 2155.
-- Product dimension rows = 77.
-- Unique products = 77.
-- Unmatched sales rows = 0.
--
-- Product key uniqueness and referential
-- integrity between both views are validated.
-- Status: VALIDATED.

-- 5.7.5.3 Date Dimension View

CREATE OR REPLACE VIEW analytics.dim_date AS
WITH date_bounds AS (
    SELECT
        DATE_TRUNC('year', MIN(order_date))::DATE
            AS start_date,
        (
            DATE_TRUNC('year', MAX(order_date))
            + INTERVAL '1 year'
            - INTERVAL '1 day'
        )::DATE AS end_date
    FROM analytics.fact_sales
),
calendar AS (
    SELECT
        GENERATE_SERIES(
            start_date::TIMESTAMP,
            end_date::TIMESTAMP,
            INTERVAL '1 day'
        )::DATE AS calendar_date
    FROM date_bounds
)
SELECT
    calendar_date,
    EXTRACT(YEAR FROM calendar_date)::INT AS year,
    EXTRACT(QUARTER FROM calendar_date)::INT AS quarter,
    EXTRACT(MONTH FROM calendar_date)::INT AS month_number,
    TO_CHAR(calendar_date, 'FMMonth') AS month_name,
    EXTRACT(DAY FROM calendar_date)::INT AS day,
    TO_CHAR(calendar_date, 'YYYY-MM') AS year_month
FROM calendar;

-- 5.7.5.4 Date Dimension Validation

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT calendar_date) AS unique_dates,
    MIN(calendar_date) AS first_date,
    MAX(calendar_date) AS last_date
FROM analytics.dim_date;
-- Results:
-- Total calendar rows = 1096.
-- Unique dates = 1096.
-- Calendar range: 1996-01-01 to 1998-12-31.
-- Continuous calendar with no missing dates.
-- Status: VALIDATED.

-- 5.7.6 Star Schema Validation

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE p.product_id IS NULL
    ) AS unmatched_products,
    COUNT(*) FILTER (
        WHERE d.calendar_date IS NULL
    ) AS unmatched_dates,
    SUM(f.net_revenue) AS total_net_revenue
FROM analytics.fact_sales AS f
LEFT JOIN analytics.dim_product AS p
    ON f.product_id = p.product_id
LEFT JOIN analytics.dim_date AS d
    ON f.order_date = d.calendar_date;

-- Results:
-- Total sales rows = 2155.
-- Unmatched products = 0.
-- Unmatched dates = 0.
-- Total net revenue = 1265793.0395.
--
-- No sales rows were lost or duplicated.
-- Total net revenue remains unchanged.
--
-- Star schema validation: PASS.
-- Status: READY FOR POWER BI.