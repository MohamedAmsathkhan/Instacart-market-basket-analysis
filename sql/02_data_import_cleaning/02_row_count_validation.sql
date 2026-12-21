-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 2 - Data Import and Data Cleaning
-- File         : 02_row_count_validation.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Reconcile imported PostgreSQL row counts against exact line
--                counts (excluding header) measured from each source CSV file.
-- ============================================================================

-- 1. Table-by-table row count reconciliation against source CSV counts
WITH expected_counts (table_name, csv_file, expected_rows) AS (
    VALUES
        ('aisles',               'aisles.csv',                134::BIGINT),
        ('departments',          'departments.csv',            21::BIGINT),
        ('products',             'products.csv',            49688::BIGINT),
        ('orders',               'orders.csv',            3421083::BIGINT),
        ('order_products_prior', 'order_products__prior.csv', 32434489::BIGINT),
        ('order_products_train', 'order_products__train.csv',  1384617::BIGINT)
),
actual_counts AS (
    SELECT 'aisles' AS table_name,               COUNT(*)::BIGINT AS actual_rows FROM instacart.aisles
    UNION ALL
    SELECT 'departments',                        COUNT(*)::BIGINT FROM instacart.departments
    UNION ALL
    SELECT 'products',                           COUNT(*)::BIGINT FROM instacart.products
    UNION ALL
    SELECT 'orders',                             COUNT(*)::BIGINT FROM instacart.orders
    UNION ALL
    SELECT 'order_products_prior',               COUNT(*)::BIGINT FROM instacart.order_products_prior
    UNION ALL
    SELECT 'order_products_train',               COUNT(*)::BIGINT FROM instacart.order_products_train
)
SELECT
    e.table_name,
    e.csv_file,
    e.expected_rows,
    a.actual_rows,
    a.actual_rows - e.expected_rows AS row_diff,
    CASE
        WHEN a.actual_rows = e.expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM expected_counts e
JOIN actual_counts a
    ON a.table_name = e.table_name
ORDER BY e.expected_rows;

-- 2. Grand total loaded rows across all 6 tables
SELECT
    SUM(row_count) AS total_rows_loaded
FROM (
    SELECT COUNT(*) AS row_count FROM instacart.aisles
    UNION ALL SELECT COUNT(*) FROM instacart.departments
    UNION ALL SELECT COUNT(*) FROM instacart.products
    UNION ALL SELECT COUNT(*) FROM instacart.orders
    UNION ALL SELECT COUNT(*) FROM instacart.order_products_prior
    UNION ALL SELECT COUNT(*) FROM instacart.order_products_train
) totals;

-- 3. Order partition breakdown (eval_set) to verify split sizes
--    Note: Kaggle holds out order_products__test.csv, so 'test' orders have
--    no line-item rows in this database.
SELECT
    eval_set,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM instacart.orders
GROUP BY eval_set
ORDER BY order_count DESC;
