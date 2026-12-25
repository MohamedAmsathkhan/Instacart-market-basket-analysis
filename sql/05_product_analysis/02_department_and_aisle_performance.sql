-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 5 - Product Performance Analysis
-- File         : 02_department_and_aisle_performance.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Rank all 21 departments and top 20 aisles by purchase volume,
--                comparing SKU breadth against actual demand (sales velocity
--                per SKU) and flagging placeholder categories from Day 2.
-- ============================================================================

-- 1. All 21 Departments Ranked by Prior Line-Item Volume & SKU Efficiency
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS order_lines,
        SUM(reordered) AS reordered_lines
    FROM instacart.order_products_prior
    GROUP BY product_id
),
dept_summary AS (
    SELECT
        p.department_id,
        p.department,
        COUNT(p.product_id) AS sku_count,
        COALESCE(SUM(pa.order_lines), 0) AS total_items_sold,
        COALESCE(SUM(pa.reordered_lines), 0) AS total_reordered,
        BOOL_OR(p.is_placeholder_category) AS is_placeholder_dept
    FROM instacart.v_products_qa p
    LEFT JOIN product_agg pa
        ON pa.product_id = p.product_id
    GROUP BY p.department_id, p.department
)
SELECT
    department_id,
    department,
    sku_count,
    ROUND(100.0 * sku_count / SUM(sku_count) OVER (), 2) AS pct_of_catalog_skus,
    total_items_sold,
    ROUND(100.0 * total_items_sold / SUM(total_items_sold) OVER (), 2) AS pct_of_volume,
    ROUND(total_items_sold::NUMERIC / sku_count, 1) AS avg_orders_per_sku,
    ROUND(100.0 * total_reordered / NULLIF(total_items_sold, 0), 2) AS reorder_rate_pct,
    is_placeholder_dept
FROM dept_summary
ORDER BY total_items_sold DESC, department;

-- 2. Top 20 Aisles by Prior Line-Item Volume
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS order_lines,
        SUM(reordered) AS reordered_lines
    FROM instacart.order_products_prior
    GROUP BY product_id
),
aisle_summary AS (
    SELECT
        p.aisle_id,
        p.aisle,
        p.department,
        COUNT(p.product_id) AS sku_count,
        COALESCE(SUM(pa.order_lines), 0) AS total_items_sold,
        COALESCE(SUM(pa.reordered_lines), 0) AS total_reordered
    FROM instacart.v_products_qa p
    LEFT JOIN product_agg pa
        ON pa.product_id = p.product_id
    GROUP BY p.aisle_id, p.aisle, p.department
)
SELECT
    aisle_id,
    aisle,
    department,
    sku_count,
    total_items_sold,
    ROUND(100.0 * total_items_sold / SUM(total_items_sold) OVER (), 2) AS pct_of_volume,
    ROUND(total_items_sold::NUMERIC / sku_count, 1) AS avg_orders_per_sku,
    ROUND(100.0 * total_reordered / NULLIF(total_items_sold, 0), 2) AS reorder_rate_pct
FROM aisle_summary
ORDER BY total_items_sold DESC, aisle
LIMIT 20;
