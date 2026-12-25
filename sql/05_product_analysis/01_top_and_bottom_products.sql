-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 5 - Product Performance Analysis
-- File         : 01_top_and_bottom_products.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Identify the most purchased and least purchased products in
--                the catalog (prior orders), including zero-order SKUs and
--                average add-to-cart position.
-- ============================================================================

-- 1. Top 25 Most Purchased Products (Prior Orders)
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        SUM(reordered) AS reordered_count,
        ROUND(100.0 * AVG(reordered), 2) AS reorder_rate_pct,
        ROUND(AVG(add_to_cart_order), 2) AS avg_cart_position
    FROM instacart.order_products_prior
    GROUP BY product_id
),
totals AS (
    SELECT
        (SELECT COUNT(*) FROM instacart.orders WHERE eval_set = 'prior') AS prior_orders,
        (SELECT COUNT(*) FROM instacart.order_products_prior) AS prior_items
)
SELECT
    p.product_id,
    p.product_name,
    a.aisle,
    d.department,
    pa.total_orders,
    ROUND(100.0 * pa.total_orders / t.prior_orders, 2) AS pct_of_prior_orders,
    ROUND(100.0 * pa.total_orders / t.prior_items, 2) AS pct_of_all_items,
    pa.reorder_rate_pct,
    pa.avg_cart_position
FROM product_agg pa
CROSS JOIN totals t
JOIN instacart.products p
    ON p.product_id = pa.product_id
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
ORDER BY pa.total_orders DESC, p.product_id
LIMIT 25;

-- 2. Bottom 20 Least Purchased Products (Including 0-Order Catalog SKUs via LEFT JOIN)
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS total_orders,
        ROUND(100.0 * AVG(reordered), 2) AS reorder_rate_pct
    FROM instacart.order_products_prior
    GROUP BY product_id
)
SELECT
    p.product_id,
    p.product_name,
    a.aisle,
    d.department,
    COALESCE(pa.total_orders, 0) AS prior_order_count,
    pa.reorder_rate_pct
FROM instacart.products p
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
LEFT JOIN product_agg pa
    ON pa.product_id = p.product_id
ORDER BY COALESCE(pa.total_orders, 0) ASC, p.product_id
LIMIT 20;

-- 3. Long-Tail Product Summary (SKUs with Low Prior Order Volume)
WITH product_agg AS (
    SELECT product_id, COUNT(*) AS total_orders
    FROM instacart.order_products_prior
    GROUP BY product_id
)
SELECT
    COUNT(*) AS total_catalog_skus,
    COUNT(*) FILTER (WHERE COALESCE(pa.total_orders, 0) = 0) AS zero_order_skus,
    COUNT(*) FILTER (WHERE COALESCE(pa.total_orders, 0) <= 5) AS skus_5_or_fewer,
    COUNT(*) FILTER (WHERE COALESCE(pa.total_orders, 0) <= 10) AS skus_10_or_fewer,
    COUNT(*) FILTER (WHERE COALESCE(pa.total_orders, 0) <= 50) AS skus_50_or_fewer,
    ROUND(100.0 * COUNT(*) FILTER (WHERE COALESCE(pa.total_orders, 0) <= 50) / COUNT(*), 2) AS pct_skus_50_or_fewer
FROM instacart.products p
LEFT JOIN product_agg pa
    ON pa.product_id = p.product_id;
