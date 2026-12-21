-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 2 - Data Import and Data Cleaning
-- File         : 04_key_integrity_and_quality_checks.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Validate foreign key integrity, eval_set cross-table
--                consistency, domain boundaries, sequence continuity, and
--                business-rule anomalies across all 6 Instacart tables.
-- ============================================================================

-- ============================================================================
-- PART A: FOREIGN KEY ORPHAN AUDITS (defensive verification)
-- ============================================================================
SELECT 'products -> aisles' AS relationship,
       COUNT(*) AS orphan_rows
FROM instacart.products p
LEFT JOIN instacart.aisles a ON a.aisle_id = p.aisle_id
WHERE a.aisle_id IS NULL
UNION ALL
SELECT 'products -> departments',
       COUNT(*)
FROM instacart.products p
LEFT JOIN instacart.departments d ON d.department_id = p.department_id
WHERE d.department_id IS NULL
UNION ALL
SELECT 'order_products_prior -> orders',
       COUNT(*)
FROM instacart.order_products_prior op
LEFT JOIN instacart.orders o ON o.order_id = op.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_products_prior -> products',
       COUNT(*)
FROM instacart.order_products_prior op
LEFT JOIN instacart.products p ON p.product_id = op.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'order_products_train -> orders',
       COUNT(*)
FROM instacart.order_products_train ot
LEFT JOIN instacart.orders o ON o.order_id = ot.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_products_train -> products',
       COUNT(*)
FROM instacart.order_products_train ot
LEFT JOIN instacart.products p ON p.product_id = ot.product_id
WHERE p.product_id IS NULL;

-- ============================================================================
-- PART B: CROSS-TABLE EVAL_SET CONSISTENCY
--    Business Rule:
--      - Every row in order_products_prior must belong to eval_set = 'prior'.
--      - Every row in order_products_train must belong to eval_set = 'train'.
--      - Every 'prior' / 'train' order header should have >= 1 line item.
-- ============================================================================

-- B1. Misclassified eval_set line items
SELECT 'prior table with non-prior eval_set' AS check_name,
       COUNT(*) AS violation_count
FROM instacart.order_products_prior op
JOIN instacart.orders o ON o.order_id = op.order_id
WHERE o.eval_set <> 'prior'
UNION ALL
SELECT 'train table with non-train eval_set',
       COUNT(*)
FROM instacart.order_products_train ot
JOIN instacart.orders o ON o.order_id = ot.order_id
WHERE o.eval_set <> 'train';

-- B2. Empty order headers (prior or train orders missing line items)
SELECT 'prior orders with 0 line items' AS check_name,
       COUNT(*) AS empty_order_count
FROM instacart.orders o
WHERE o.eval_set = 'prior'
  AND NOT EXISTS (
      SELECT 1 FROM instacart.order_products_prior op
      WHERE op.order_id = o.order_id
  )
UNION ALL
SELECT 'train orders with 0 line items',
       COUNT(*)
FROM instacart.orders o
WHERE o.eval_set = 'train'
  AND NOT EXISTS (
      SELECT 1 FROM instacart.order_products_train ot
      WHERE ot.order_id = o.order_id
  );

-- B3. Overlap check: any order_id appearing in BOTH prior and train
SELECT COUNT(*) AS overlapping_order_ids
FROM (SELECT DISTINCT order_id FROM instacart.order_products_prior) p
JOIN (SELECT DISTINCT order_id FROM instacart.order_products_train) t
  ON t.order_id = p.order_id;

-- ============================================================================
-- PART C: ORDERS DOMAIN & BUSINESS-RULE CHECKS
-- ============================================================================

-- C1. days_since_prior_order NULL alignment with order_number = 1
SELECT
    COUNT(*) FILTER (WHERE order_number = 1 AND days_since_prior_order IS NOT NULL) AS first_order_with_non_null_days,
    COUNT(*) FILTER (WHERE order_number > 1 AND days_since_prior_order IS NULL) AS repeat_order_with_null_days,
    COUNT(*) FILTER (WHERE days_since_prior_order IS NOT NULL AND days_since_prior_order <> TRUNC(days_since_prior_order)) AS non_integer_days_count,
    MIN(days_since_prior_order) AS min_days,
    MAX(days_since_prior_order) AS max_days,
    COUNT(*) FILTER (WHERE days_since_prior_order = 30.0) AS orders_at_cap_30_days
FROM instacart.orders;

-- C2. Numeric ranges for orders columns
SELECT
    MIN(order_number) AS min_order_number,
    MAX(order_number) AS max_order_number,
    MIN(order_dow) AS min_dow,
    MAX(order_dow) AS max_dow,
    MIN(order_hour_of_day) AS min_hour,
    MAX(order_hour_of_day) AS max_hour
FROM instacart.orders;

-- C3. Customer order_number sequence continuity (must start at 1, no gaps)
SELECT
    COUNT(*) AS users_with_sequence_gaps
FROM (
    SELECT
        user_id,
        MIN(order_number) AS min_ord,
        MAX(order_number) AS max_ord,
        COUNT(*) AS ord_cnt
    FROM instacart.orders
    GROUP BY user_id
    HAVING MIN(order_number) <> 1
        OR MAX(order_number) <> COUNT(*)
) bad_seq;

-- ============================================================================
-- PART D: LINE-ITEM DOMAIN & SEQUENCE CHECKS
-- ============================================================================

-- D1. Line-item ranges (prior & train)
SELECT
    'order_products_prior' AS table_name,
    MIN(add_to_cart_order) AS min_cart_pos,
    MAX(add_to_cart_order) AS max_cart_pos,
    MIN(reordered) AS min_reordered,
    MAX(reordered) AS max_reordered
FROM instacart.order_products_prior
UNION ALL
SELECT
    'order_products_train',
    MIN(add_to_cart_order),
    MAX(add_to_cart_order),
    MIN(reordered),
    MAX(reordered)
FROM instacart.order_products_train;

-- D2. add_to_cart_order continuity check per order (must start at 1, no gaps)
SELECT 'order_products_prior' AS table_name,
       COUNT(*) AS orders_with_cart_seq_gaps
FROM (
    SELECT order_id
    FROM instacart.order_products_prior
    GROUP BY order_id
    HAVING MIN(add_to_cart_order) <> 1
        OR MAX(add_to_cart_order) <> COUNT(*)
) bad_prior
UNION ALL
SELECT 'order_products_train',
       COUNT(*)
FROM (
    SELECT order_id
    FROM instacart.order_products_train
    GROUP BY order_id
    HAVING MIN(add_to_cart_order) <> 1
        OR MAX(add_to_cart_order) <> COUNT(*)
) bad_train;

-- D3. Logical anomaly check: reordered = 1 on a customer's very first order
SELECT 'order_products_prior' AS table_name,
       COUNT(*) AS reordered_on_first_order
FROM instacart.order_products_prior op
JOIN instacart.orders o ON o.order_id = op.order_id
WHERE o.order_number = 1
  AND op.reordered = 1
UNION ALL
SELECT 'order_products_train',
       COUNT(*)
FROM instacart.order_products_train ot
JOIN instacart.orders o ON o.order_id = ot.order_id
WHERE o.order_number = 1
  AND ot.reordered = 1;

-- ============================================================================
-- PART E: UNUSED CATALOG COVERAGE CHECK
-- ============================================================================
SELECT 'aisles with 0 products' AS check_name,
       COUNT(*) AS unused_count
FROM instacart.aisles a
WHERE NOT EXISTS (SELECT 1 FROM instacart.products p WHERE p.aisle_id = a.aisle_id)
UNION ALL
SELECT 'departments with 0 products',
       COUNT(*)
FROM instacart.departments d
WHERE NOT EXISTS (SELECT 1 FROM instacart.products p WHERE p.department_id = d.department_id)
UNION ALL
SELECT 'products never ordered in prior',
       COUNT(*)
FROM instacart.products p
WHERE NOT EXISTS (SELECT 1 FROM instacart.order_products_prior op WHERE op.product_id = p.product_id)
UNION ALL
SELECT 'products never ordered in prior OR train',
       COUNT(*)
FROM instacart.products p
WHERE NOT EXISTS (SELECT 1 FROM instacart.order_products_prior op WHERE op.product_id = p.product_id)
  AND NOT EXISTS (SELECT 1 FROM instacart.order_products_train ot WHERE ot.product_id = p.product_id);
