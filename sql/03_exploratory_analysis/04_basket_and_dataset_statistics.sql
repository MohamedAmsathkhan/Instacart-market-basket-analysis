-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 3 - Exploratory Data Analysis (EDA)
-- File         : 04_basket_and_dataset_statistics.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Summarize overall basket-size distributions, first-time vs.
--                repeat line-item mix, and product-order sparsity metrics
--                across both 'prior' and 'train' partitions.
-- ============================================================================

-- 1. Basket Size Distribution Statistics: Prior vs. Train
WITH basket_sizes AS (
    SELECT 'prior' AS eval_set, order_id, COUNT(*) AS items_in_order
    FROM instacart.order_products_prior
    GROUP BY order_id
    UNION ALL
    SELECT 'train' AS eval_set, order_id, COUNT(*) AS items_in_order
    FROM instacart.order_products_train
    GROUP BY order_id
)
SELECT
    eval_set,
    COUNT(*) AS order_count,
    SUM(items_in_order) AS total_items,
    MIN(items_in_order) AS min_items,
    PERCENTILE_CONT(0.10) WITHIN GROUP (ORDER BY items_in_order) AS p10,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY items_in_order) AS p25,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY items_in_order) AS median_items,
    ROUND(AVG(items_in_order), 2) AS mean_items,
    ROUND(STDDEV_POP(items_in_order), 2) AS stddev_items,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY items_in_order) AS p75,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY items_in_order) AS p90,
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY items_in_order) AS p95,
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY items_in_order) AS p99,
    MAX(items_in_order) AS max_items
FROM basket_sizes
GROUP BY eval_set
ORDER BY eval_set;

-- 2. Bucketed Basket Size Distribution (Prior Orders)
WITH prior_baskets AS (
    SELECT order_id, COUNT(*) AS items_in_order
    FROM instacart.order_products_prior
    GROUP BY order_id
),
bucketed AS (
    SELECT
        CASE
            WHEN items_in_order = 1  THEN '01. 1 item'
            WHEN items_in_order <= 5 THEN '02. 2-5 items'
            WHEN items_in_order <= 10 THEN '03. 6-10 items'
            WHEN items_in_order <= 15 THEN '04. 11-15 items'
            WHEN items_in_order <= 20 THEN '05. 16-20 items'
            WHEN items_in_order <= 30 THEN '06. 21-30 items'
            ELSE '07. 31+ items'
        END AS basket_size_bucket,
        items_in_order
    FROM prior_baskets
)
SELECT
    basket_size_bucket,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    SUM(items_in_order) AS total_items_in_bucket,
    ROUND(100.0 * SUM(items_in_order) / SUM(SUM(items_in_order)) OVER (), 2) AS pct_of_items
FROM bucketed
GROUP BY basket_size_bucket
ORDER BY basket_size_bucket;

-- 3. First-Time vs. Reordered Line-Item Mix (Prior vs. Train)
SELECT
    eval_set,
    reordered,
    CASE reordered WHEN 1 THEN 'Reordered' ELSE 'First-time purchase' END AS purchase_type,
    COUNT(*) AS line_item_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY eval_set), 2) AS pct_within_split
FROM (
    SELECT 'prior' AS eval_set, reordered FROM instacart.order_products_prior
    UNION ALL
    SELECT 'train' AS eval_set, reordered FROM instacart.order_products_train
) all_items
GROUP BY eval_set, reordered
ORDER BY eval_set, reordered DESC;

-- 4. Product Demand Skew Summary (Prior Orders — orders per SKU)
WITH sku_demand AS (
    SELECT
        p.product_id,
        COUNT(op.order_id) AS order_count
    FROM instacart.products p
    LEFT JOIN instacart.order_products_prior op
        ON op.product_id = p.product_id
    GROUP BY p.product_id
)
SELECT
    COUNT(*) AS total_skus,
    COUNT(*) FILTER (WHERE order_count = 0) AS zero_order_skus,
    MIN(order_count) AS min_orders,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY order_count) AS p25_orders,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY order_count) AS median_orders,
    ROUND(AVG(order_count), 2) AS mean_orders,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY order_count) AS p75_orders,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY order_count) AS p90_orders,
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY order_count) AS p99_orders,
    MAX(order_count) AS max_orders
FROM sku_demand;

-- 5. Average Distinct Products Purchased per Customer (Prior Orders)
--    Deduplicate (user_id, product_id) first so PostgreSQL avoids maintaining
--    per-user in-memory sort sets across 32.4M line items.
WITH user_products AS (
    SELECT
        o.user_id,
        op.product_id,
        COUNT(*) AS times_bought
    FROM instacart.orders o
    JOIN instacart.order_products_prior op
        ON op.order_id = o.order_id
    GROUP BY o.user_id, op.product_id
),
customer_breadth AS (
    SELECT
        user_id,
        COUNT(*) AS unique_products_bought,
        SUM(times_bought) AS total_items_bought
    FROM user_products
    GROUP BY user_id
)
SELECT
    COUNT(*) AS customers_in_prior,
    MIN(unique_products_bought) AS min_unique_skus,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY unique_products_bought) AS p25_unique_skus,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY unique_products_bought) AS median_unique_skus,
    ROUND(AVG(unique_products_bought), 2) AS mean_unique_skus,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY unique_products_bought) AS p75_unique_skus,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY unique_products_bought) AS p90_unique_skus,
    MAX(unique_products_bought) AS max_unique_skus,
    ROUND(AVG(total_items_bought), 2) AS mean_total_items
FROM customer_breadth;
