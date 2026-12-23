-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 3 - Exploratory Data Analysis (EDA)
-- File         : 03_product_catalog_distribution.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Understand how the 49,688-SKU product catalog is distributed
--                across departments and aisles, including placeholder category
--                flags from Day 2 (instacart.v_products_qa).
-- ============================================================================

-- 1. Department-Level Catalog Breadth (all 21 departments)
WITH ordered_skus_prior AS (
    SELECT DISTINCT product_id
    FROM instacart.order_products_prior
)
SELECT
    d.department_id,
    d.department,
    COUNT(DISTINCT p.aisle_id) AS aisle_count,
    COUNT(p.product_id) AS sku_count,
    ROUND(100.0 * COUNT(p.product_id) / SUM(COUNT(p.product_id)) OVER (), 2) AS pct_of_catalog,
    COUNT(osp.product_id) AS skus_ordered_in_prior,
    COUNT(p.product_id) - COUNT(osp.product_id) AS skus_not_in_prior,
    BOOL_OR(p.is_placeholder_category) AS is_placeholder_dept
FROM instacart.v_products_qa p
JOIN instacart.departments d
    ON d.department_id = p.department_id
LEFT JOIN ordered_skus_prior osp
    ON osp.product_id = p.product_id
GROUP BY d.department_id, d.department
ORDER BY sku_count DESC, d.department;

-- 2. Summary Statistics of SKUs per Aisle (all 134 aisles)
WITH aisle_skus AS (
    SELECT
        a.aisle_id,
        a.aisle,
        COUNT(p.product_id) AS sku_count
    FROM instacart.aisles a
    LEFT JOIN instacart.products p
        ON p.aisle_id = a.aisle_id
    GROUP BY a.aisle_id, a.aisle
)
SELECT
    COUNT(*) AS total_aisles,
    MIN(sku_count) AS min_skus_per_aisle,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY sku_count) AS p25_skus,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY sku_count) AS median_skus,
    ROUND(AVG(sku_count), 2) AS mean_skus_per_aisle,
    ROUND(STDDEV_POP(sku_count), 2) AS stddev_skus,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY sku_count) AS p75_skus,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY sku_count) AS p90_skus,
    MAX(sku_count) AS max_skus_per_aisle
FROM aisle_skus;

-- 3. Top 15 Aisles by Catalog SKU Count
SELECT
    a.aisle_id,
    a.aisle,
    d.department,
    COUNT(p.product_id) AS sku_count,
    ROUND(100.0 * COUNT(p.product_id) / SUM(COUNT(p.product_id)) OVER (), 2) AS pct_of_catalog
FROM instacart.products p
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
GROUP BY a.aisle_id, a.aisle, d.department
ORDER BY sku_count DESC, a.aisle
LIMIT 15;

-- 4. Bottom 10 Aisles by Catalog SKU Count
SELECT
    a.aisle_id,
    a.aisle,
    d.department,
    COUNT(p.product_id) AS sku_count
FROM instacart.products p
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
GROUP BY a.aisle_id, a.aisle, d.department
ORDER BY sku_count ASC, a.aisle
LIMIT 10;
