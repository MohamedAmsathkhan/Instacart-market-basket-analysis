-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 2 - Data Import and Data Cleaning
-- File         : 03_null_and_duplicate_checks.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Audit NULL values, blank/whitespace strings, primary key
--                uniqueness, and natural/business key duplicates across all
--                6 tables in the 'instacart' schema.
-- ============================================================================

-- ============================================================================
-- PART A: NULL & BLANK STRING AUDITS
-- ============================================================================

-- A1. Dimension tables (aisles, departments, products)
SELECT
    'aisles' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE aisle_id IS NULL) AS null_pk,
    COUNT(*) FILTER (WHERE aisle IS NULL) AS null_name,
    COUNT(*) FILTER (WHERE btrim(aisle) = '') AS blank_name,
    COUNT(*) FILTER (WHERE aisle <> btrim(aisle)) AS leading_trailing_ws
FROM instacart.aisles
UNION ALL
SELECT
    'departments',
    COUNT(*),
    COUNT(*) FILTER (WHERE department_id IS NULL),
    COUNT(*) FILTER (WHERE department IS NULL),
    COUNT(*) FILTER (WHERE btrim(department) = ''),
    COUNT(*) FILTER (WHERE department <> btrim(department))
FROM instacart.departments
UNION ALL
SELECT
    'products',
    COUNT(*),
    COUNT(*) FILTER (WHERE product_id IS NULL),
    COUNT(*) FILTER (WHERE product_name IS NULL),
    COUNT(*) FILTER (WHERE btrim(product_name) = ''),
    COUNT(*) FILTER (WHERE product_name <> btrim(product_name))
FROM instacart.products;

-- A2. Products foreign key NULL check
SELECT
    COUNT(*) FILTER (WHERE aisle_id IS NULL) AS null_aisle_id,
    COUNT(*) FILTER (WHERE department_id IS NULL) AS null_department_id
FROM instacart.products;

-- A3. Orders column-by-column NULL & whitespace check
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_user_id,
    COUNT(*) FILTER (WHERE eval_set IS NULL) AS null_eval_set,
    COUNT(*) FILTER (WHERE btrim(eval_set) = '') AS blank_eval_set,
    COUNT(*) FILTER (WHERE order_number IS NULL) AS null_order_number,
    COUNT(*) FILTER (WHERE order_dow IS NULL) AS null_order_dow,
    COUNT(*) FILTER (WHERE order_hour_of_day IS NULL) AS null_order_hour_of_day,
    COUNT(*) FILTER (WHERE days_since_prior_order IS NULL) AS null_days_since_prior_order,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE days_since_prior_order IS NULL) / COUNT(*),
        2
    ) AS pct_null_days_since_prior
FROM instacart.orders;

-- A4. Order line-item tables NULL check (prior & train)
SELECT
    'order_products_prior' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS null_product_id,
    COUNT(*) FILTER (WHERE add_to_cart_order IS NULL) AS null_add_to_cart_order,
    COUNT(*) FILTER (WHERE reordered IS NULL) AS null_reordered
FROM instacart.order_products_prior
UNION ALL
SELECT
    'order_products_train',
    COUNT(*),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(*) FILTER (WHERE product_id IS NULL),
    COUNT(*) FILTER (WHERE add_to_cart_order IS NULL),
    COUNT(*) FILTER (WHERE reordered IS NULL)
FROM instacart.order_products_train;

-- ============================================================================
-- PART B: PRIMARY KEY DUPLICATE AUDITS (defensive verification)
-- ============================================================================

SELECT 'aisles (aisle_id)' AS pk_check,
       COUNT(*) AS duplicate_key_groups
FROM (
    SELECT aisle_id
    FROM instacart.aisles
    GROUP BY aisle_id
    HAVING COUNT(*) > 1
) d_aisles
UNION ALL
SELECT 'departments (department_id)',
       COUNT(*)
FROM (
    SELECT department_id
    FROM instacart.departments
    GROUP BY department_id
    HAVING COUNT(*) > 1
) d_depts
UNION ALL
SELECT 'products (product_id)',
       COUNT(*)
FROM (
    SELECT product_id
    FROM instacart.products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) d_products
UNION ALL
SELECT 'orders (order_id)',
       COUNT(*)
FROM (
    SELECT order_id
    FROM instacart.orders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) d_orders
UNION ALL
SELECT 'order_products_prior (order_id, product_id)',
       COUNT(*)
FROM (
    SELECT order_id, product_id
    FROM instacart.order_products_prior
    GROUP BY order_id, product_id
    HAVING COUNT(*) > 1
) d_prior
UNION ALL
SELECT 'order_products_train (order_id, product_id)',
       COUNT(*)
FROM (
    SELECT order_id, product_id
    FROM instacart.order_products_train
    GROUP BY order_id, product_id
    HAVING COUNT(*) > 1
) d_train;

-- Natural key uniqueness check: each user should have at most one row per order_number
SELECT 'orders (user_id, order_number)' AS natural_key_check,
       COUNT(*) AS duplicate_key_groups
FROM (
    SELECT user_id, order_number
    FROM instacart.orders
    GROUP BY user_id, order_number
    HAVING COUNT(*) > 1
) dup_user_ord;

-- ============================================================================
-- PART C: NATURAL / BUSINESS KEY DUPLICATE AUDITS (case-insensitive, trimmed)
-- ============================================================================

-- C1. Duplicate aisle names
SELECT
    LOWER(btrim(aisle)) AS normalized_aisle,
    COUNT(*) AS occurrence_count,
    STRING_AGG(aisle_id::TEXT, ', ' ORDER BY aisle_id) AS aisle_ids
FROM instacart.aisles
GROUP BY LOWER(btrim(aisle))
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC, normalized_aisle;

-- C2. Duplicate department names
SELECT
    LOWER(btrim(department)) AS normalized_department,
    COUNT(*) AS occurrence_count,
    STRING_AGG(department_id::TEXT, ', ' ORDER BY department_id) AS department_ids
FROM instacart.departments
GROUP BY LOWER(btrim(department))
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC, normalized_department;

-- C3. Duplicate product names (case-insensitive & trimmed) — summary count
SELECT
    COUNT(*) AS duplicate_name_groups,
    COALESCE(SUM(occurrence_count - 1), 0) AS extra_product_rows
FROM (
    SELECT
        LOWER(btrim(product_name)) AS normalized_name,
        COUNT(*) AS occurrence_count
    FROM instacart.products
    GROUP BY LOWER(btrim(product_name))
    HAVING COUNT(*) > 1
) dup_prod;

-- C4. Sample duplicate product names (top 20 groups if any exist)
SELECT
    LOWER(btrim(product_name)) AS normalized_name,
    COUNT(*) AS occurrence_count,
    STRING_AGG(product_id::TEXT || ' [' || product_name || ']', ' | ' ORDER BY product_id) AS matching_products
FROM instacart.products
GROUP BY LOWER(btrim(product_name))
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC, normalized_name
LIMIT 20;

-- C5. Special placeholder/unknown labels in aisles & departments
SELECT 'aisle' AS dimension, aisle_id AS id, aisle AS label
FROM instacart.aisles
WHERE LOWER(aisle) IN ('missing', 'other', 'unknown', 'n/a', 'none')
UNION ALL
SELECT 'department', department_id, department
FROM instacart.departments
WHERE LOWER(department) IN ('missing', 'other', 'unknown', 'n/a', 'none')
ORDER BY dimension, id;
