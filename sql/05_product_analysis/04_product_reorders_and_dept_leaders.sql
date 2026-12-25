-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 5 - Product Performance Analysis
-- File         : 04_product_reorders_and_dept_leaders.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Evaluate product reorder loyalty (filtering >=1,000 prior
--                orders to remove tiny-sample noise) and identify the top 3
--                best-selling SKUs inside every labeled department.
-- ============================================================================

-- 1. Top 20 Highest-Reorder-Rate Products (min. 1,000 prior orders)
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        SUM(reordered) AS reordered_orders,
        ROUND(100.0 * AVG(reordered), 2) AS reorder_rate_pct,
        ROUND(AVG(add_to_cart_order), 2) AS avg_cart_position
    FROM instacart.order_products_prior
    GROUP BY product_id
    HAVING COUNT(*) >= 1000
)
SELECT
    p.product_id,
    p.product_name,
    a.aisle,
    d.department,
    pa.total_orders,
    pa.reorder_rate_pct,
    pa.avg_cart_position
FROM product_agg pa
JOIN instacart.products p
    ON p.product_id = pa.product_id
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
ORDER BY pa.reorder_rate_pct DESC, pa.total_orders DESC
LIMIT 20;

-- 2. Bottom 15 Lowest-Reorder-Rate High-Volume Products (min. 1,000 prior orders)
--    Business Purpose: Spot one-time, seasonal, or trial-heavy SKUs.
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        ROUND(100.0 * AVG(reordered), 2) AS reorder_rate_pct,
        ROUND(AVG(add_to_cart_order), 2) AS avg_cart_position
    FROM instacart.order_products_prior
    GROUP BY product_id
    HAVING COUNT(*) >= 1000
)
SELECT
    p.product_id,
    p.product_name,
    a.aisle,
    d.department,
    pa.total_orders,
    pa.reorder_rate_pct,
    pa.avg_cart_position
FROM product_agg pa
JOIN instacart.products p
    ON p.product_id = pa.product_id
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
ORDER BY pa.reorder_rate_pct ASC, pa.total_orders DESC
LIMIT 15;

-- 3. Top 3 Products in Every Non-Placeholder Department (Window Function Ranking)
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        ROUND(100.0 * AVG(reordered), 2) AS reorder_rate_pct
    FROM instacart.order_products_prior
    GROUP BY product_id
),
ranked_dept_products AS (
    SELECT
        p.department,
        p.product_id,
        p.product_name,
        pa.total_orders,
        pa.reorder_rate_pct,
        ROW_NUMBER() OVER (
            PARTITION BY p.department_id
            ORDER BY pa.total_orders DESC, p.product_id
        ) AS dept_rank
    FROM product_agg pa
    JOIN instacart.v_products_qa p
        ON p.product_id = pa.product_id
    WHERE NOT p.is_placeholder_category
)
SELECT
    department,
    dept_rank,
    product_id,
    product_name,
    total_orders,
    reorder_rate_pct
FROM ranked_dept_products
WHERE dept_rank <= 3
ORDER BY department, dept_rank;
