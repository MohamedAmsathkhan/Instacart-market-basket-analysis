-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 2 - Data Import and Data Cleaning
-- File         : 05_cleaning_and_qa_views.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Profile Day 2 anomalies (placeholder categories, case-variant
--                duplicate product names, never-ordered SKUs) and create a
--                non-destructive QA-enriched product view without mutating
--                raw source records.
--
-- Cleaning Philosophy:
--   - Raw tables preserve 100% lineage with Kaggle source CSV files.
--   - Derived flags and normalized text live in analytical views so every
--     downstream query can explicitly include or exclude flagged records.
-- ============================================================================

-- 1. Profile products assigned to 'missing' or 'other' placeholder categories
SELECT
    d.department_id,
    d.department,
    a.aisle_id,
    a.aisle,
    COUNT(p.product_id) AS product_count
FROM instacart.products p
JOIN instacart.departments d ON d.department_id = p.department_id
JOIN instacart.aisles a ON a.aisle_id = p.aisle_id
WHERE LOWER(d.department) IN ('missing', 'other')
   OR LOWER(a.aisle) IN ('missing', 'other')
GROUP BY d.department_id, d.department, a.aisle_id, a.aisle
ORDER BY product_count DESC;

-- 2. Inspect the exact products never ordered in either prior or train
SELECT
    p.product_id,
    p.product_name,
    a.aisle,
    d.department
FROM instacart.products p
JOIN instacart.aisles a ON a.aisle_id = p.aisle_id
JOIN instacart.departments d ON d.department_id = p.department_id
WHERE NOT EXISTS (SELECT 1 FROM instacart.order_products_prior op WHERE op.product_id = p.product_id)
  AND NOT EXISTS (SELECT 1 FROM instacart.order_products_train ot WHERE ot.product_id = p.product_id)
ORDER BY p.product_id;

-- 3. Create non-destructive QA-enriched product view
--    Exposes normalized_product_name, case-duplicate flag, and placeholder flag.
CREATE OR REPLACE VIEW instacart.v_products_qa AS
WITH name_counts AS (
    SELECT
        LOWER(btrim(product_name)) AS normalized_product_name,
        COUNT(*) AS name_variant_count
    FROM instacart.products
    GROUP BY LOWER(btrim(product_name))
)
SELECT
    p.product_id,
    p.product_name,
    LOWER(btrim(p.product_name)) AS normalized_product_name,
    p.aisle_id,
    a.aisle,
    p.department_id,
    d.department,
    (nc.name_variant_count > 1) AS is_case_duplicate_name,
    nc.name_variant_count,
    (
        LOWER(a.aisle) IN ('missing', 'other')
        OR LOWER(d.department) IN ('missing', 'other')
    ) AS is_placeholder_category
FROM instacart.products p
JOIN instacart.aisles a
    ON a.aisle_id = p.aisle_id
JOIN instacart.departments d
    ON d.department_id = p.department_id
JOIN name_counts nc
    ON nc.normalized_product_name = LOWER(btrim(p.product_name));

COMMENT ON VIEW instacart.v_products_qa IS
    'Non-destructive QA-enriched product catalog flagging case-variant duplicate names and missing/other placeholder categories.';

-- 4. Summarize QA flags exposed by instacart.v_products_qa
SELECT
    COUNT(*) AS total_products,
    COUNT(*) FILTER (WHERE is_case_duplicate_name) AS products_in_case_dup_groups,
    COUNT(*) FILTER (WHERE is_placeholder_category) AS products_in_placeholder_cats,
    COUNT(*) FILTER (WHERE NOT is_case_duplicate_name AND NOT is_placeholder_category) AS clean_unflagged_products
FROM instacart.v_products_qa;
