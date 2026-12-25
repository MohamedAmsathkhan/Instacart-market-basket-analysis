-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 5 - Product Performance Analysis
-- File         : 03_product_popularity_and_pareto.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Perform ABC / Pareto product concentration analysis and
--                classify all 49,688 SKUs into popularity tiers to inform
--                catalog management, availability, and assortment strategy.
-- ============================================================================

-- 1. ABC Product Concentration Summary (Top 1%, 5%, 10%, 20%, 50% of SKUs)
WITH product_agg AS (
    SELECT product_id, COUNT(*) AS order_lines
    FROM instacart.order_products_prior
    GROUP BY product_id
),
all_skus AS (
    SELECT
        p.product_id,
        COALESCE(pa.order_lines, 0) AS order_lines
    FROM instacart.products p
    LEFT JOIN product_agg pa
        ON pa.product_id = p.product_id
),
ranked AS (
    SELECT
        order_lines,
        ROW_NUMBER() OVER (ORDER BY order_lines DESC, product_id) AS rn,
        COUNT(*) OVER () AS total_skus,
        SUM(order_lines) OVER () AS total_volume
    FROM all_skus
)
SELECT
    tier_label,
    COUNT(*) AS sku_count,
    SUM(order_lines) AS volume_captured,
    ROUND(100.0 * SUM(order_lines) / MAX(total_volume), 2) AS pct_of_total_volume
FROM (
    SELECT 'Top 1% SKUs' AS tier_label, 1 AS sort_ord, order_lines, total_volume FROM ranked WHERE rn <= CEIL(total_skus * 0.01)
    UNION ALL
    SELECT 'Top 5% SKUs', 2, order_lines, total_volume FROM ranked WHERE rn <= CEIL(total_skus * 0.05)
    UNION ALL
    SELECT 'Top 10% SKUs', 3, order_lines, total_volume FROM ranked WHERE rn <= CEIL(total_skus * 0.10)
    UNION ALL
    SELECT 'Top 20% SKUs', 4, order_lines, total_volume FROM ranked WHERE rn <= CEIL(total_skus * 0.20)
    UNION ALL
    SELECT 'Top 50% SKUs', 5, order_lines, total_volume FROM ranked WHERE rn <= CEIL(total_skus * 0.50)
) slices
GROUP BY tier_label, sort_ord
ORDER BY sort_ord;

-- 2. Popularity Volume Tiers Across All 49,688 SKUs
WITH product_agg AS (
    SELECT
        product_id,
        COUNT(*) AS order_lines,
        SUM(reordered) AS reordered_lines
    FROM instacart.order_products_prior
    GROUP BY product_id
),
tiered AS (
    SELECT
        p.product_id,
        COALESCE(pa.order_lines, 0) AS order_lines,
        COALESCE(pa.reordered_lines, 0) AS reordered_lines,
        CASE
            WHEN COALESCE(pa.order_lines, 0) = 0     THEN '1. Zero Orders (0)'
            WHEN pa.order_lines <= 50                THEN '2. Niche / Tail (1-50)'
            WHEN pa.order_lines <= 250               THEN '3. Low (51-250)'
            WHEN pa.order_lines <= 1000              THEN '4. Medium (251-1,000)'
            WHEN pa.order_lines <= 10000             THEN '5. High (1,001-10,000)'
            ELSE '6. Blockbuster (10,001+)'
        END AS popularity_tier
    FROM instacart.products p
    LEFT JOIN product_agg pa
        ON pa.product_id = p.product_id
)
SELECT
    popularity_tier,
    COUNT(*) AS sku_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_skus,
    SUM(order_lines) AS total_volume,
    ROUND(100.0 * SUM(order_lines) / SUM(SUM(order_lines)) OVER (), 2) AS pct_of_volume,
    ROUND(100.0 * SUM(reordered_lines) / NULLIF(SUM(order_lines), 0), 2) AS reorder_rate_pct
FROM tiered
GROUP BY popularity_tier
ORDER BY popularity_tier;
