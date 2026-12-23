-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 3 - Exploratory Data Analysis (EDA)
-- File         : 01_dataset_overview_kpis.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Produce an executive-level KPI snapshot of the Instacart
--                dataset covering entity counts, dataset partitions, line-item
--                volumes, and baseline order/reorder metrics.
-- ============================================================================

-- 1. Core Entity Counts & Headline KPI Summary
WITH order_stats AS (
    SELECT
        COUNT(*) AS total_orders,
        COUNT(DISTINCT user_id) AS total_customers,
        COUNT(*) FILTER (WHERE eval_set = 'prior') AS prior_orders,
        COUNT(*) FILTER (WHERE eval_set = 'train') AS train_orders,
        COUNT(*) FILTER (WHERE eval_set = 'test') AS test_orders,
        ROUND(AVG(days_since_prior_order), 2) AS avg_days_since_prior,
        ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_since_prior_order)::NUMERIC, 1) AS median_days_since_prior
    FROM instacart.orders
),
catalog_stats AS (
    SELECT
        (SELECT COUNT(*) FROM instacart.products) AS total_products,
        (SELECT COUNT(*) FROM instacart.aisles) AS total_aisles,
        (SELECT COUNT(*) FROM instacart.departments) AS total_departments
),
prior_items AS (
    SELECT
        COUNT(*) AS prior_line_items,
        -- Subquery with GROUP BY lets PostgreSQL use HashAggregate / index scan
        -- instead of sorting all 32.4M rows in memory for COUNT(DISTINCT).
        (SELECT COUNT(*) FROM (
            SELECT product_id
            FROM instacart.order_products_prior
            GROUP BY product_id
        ) p_skus) AS prior_unique_products_ordered,
        ROUND(100.0 * AVG(reordered), 2) AS prior_reorder_pct
    FROM instacart.order_products_prior
),
train_items AS (
    SELECT
        COUNT(*) AS train_line_items,
        (SELECT COUNT(*) FROM (
            SELECT product_id
            FROM instacart.order_products_train
            GROUP BY product_id
        ) t_skus) AS train_unique_products_ordered,
        ROUND(100.0 * AVG(reordered), 2) AS train_reorder_pct
    FROM instacart.order_products_train
)
SELECT metric, value
FROM (
    SELECT 1 AS sort_ord, 'Total Customers (distinct user_id)' AS metric, o.total_customers::TEXT AS value FROM order_stats o
    UNION ALL SELECT 2,  'Total Orders (all eval_sets)',             o.total_orders::TEXT FROM order_stats o
    UNION ALL SELECT 3,  '  - Prior Orders',                         o.prior_orders::TEXT FROM order_stats o
    UNION ALL SELECT 4,  '  - Train Orders',                         o.train_orders::TEXT FROM order_stats o
    UNION ALL SELECT 5,  '  - Test Orders (unlabeled holdout)',      o.test_orders::TEXT FROM order_stats o
    UNION ALL SELECT 6,  'Avg Orders per Customer (all eval_sets)',  ROUND(o.total_orders::NUMERIC / o.total_customers, 2)::TEXT FROM order_stats o
    UNION ALL SELECT 7,  'Total Catalog Products (SKUs)',            c.total_products::TEXT FROM catalog_stats c
    UNION ALL SELECT 8,  'Total Aisles',                             c.total_aisles::TEXT FROM catalog_stats c
    UNION ALL SELECT 9,  'Total Departments',                        c.total_departments::TEXT FROM catalog_stats c
    UNION ALL SELECT 10, 'Prior Line Items',                         p.prior_line_items::TEXT FROM prior_items p
    UNION ALL SELECT 11, 'Train Line Items',                         t.train_line_items::TEXT FROM train_items t
    UNION ALL SELECT 12, 'Combined Line Items (prior + train)',      (p.prior_line_items + t.train_line_items)::TEXT FROM prior_items p CROSS JOIN train_items t
    UNION ALL SELECT 13, 'Unique SKUs Ordered (prior)',              p.prior_unique_products_ordered::TEXT FROM prior_items p
    UNION ALL SELECT 14, 'Unique SKUs Ordered (train)',              t.train_unique_products_ordered::TEXT FROM train_items t
    UNION ALL SELECT 15, 'Prior Avg Basket Size (items/order)',      ROUND(p.prior_line_items::NUMERIC / o.prior_orders, 2)::TEXT FROM prior_items p CROSS JOIN order_stats o
    UNION ALL SELECT 16, 'Train Avg Basket Size (items/order)',      ROUND(t.train_line_items::NUMERIC / o.train_orders, 2)::TEXT FROM train_items t CROSS JOIN order_stats o
    UNION ALL SELECT 17, 'Prior Reorder Rate (%)',                   p.prior_reorder_pct::TEXT FROM prior_items p
    UNION ALL SELECT 18, 'Train Reorder Rate (%)',                   t.train_reorder_pct::TEXT FROM train_items t
    UNION ALL SELECT 19, 'Avg Days Since Prior Order (30d cap)',     o.avg_days_since_prior::TEXT FROM order_stats o
    UNION ALL SELECT 20, 'Median Days Since Prior Order (30d cap)',  o.median_days_since_prior::TEXT FROM order_stats o
) kpis
ORDER BY sort_ord;

-- 2. Customer Overlap Across Train and Test Holdout Partitions
--    Business Purpose: Confirm that Kaggle assigns each customer to either
--    'train' or 'test' for their final order (mutually exclusive evaluation sets).
SELECT
    CASE
        WHEN has_train AND has_test THEN 'Both train & test'
        WHEN has_train THEN 'Train cohort only'
        WHEN has_test THEN 'Test cohort only'
        ELSE 'Prior only'
    END AS customer_eval_cohort,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers
FROM (
    SELECT
        user_id,
        BOOL_OR(eval_set = 'train') AS has_train,
        BOOL_OR(eval_set = 'test') AS has_test
    FROM instacart.orders
    GROUP BY user_id
) user_cohorts
GROUP BY 1
ORDER BY customer_count DESC;
