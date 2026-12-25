-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 4 - Customer Behaviour Analysis
-- File         : 02_customer_segmentation.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Segment all 206,209 customers into actionable frequency tiers
--                and reorder-behavior archetypes to support targeted CRM,
--                retention, and merchandising strategies.
-- ============================================================================

-- 1. Five-Tier Customer Frequency Segmentation (based on total orders across all eval_sets)
--    Segments:
--      - Casual      : 4-9 orders   (dataset minimum is 4)
--      - Regular     : 10-19 orders
--      - Frequent    : 20-39 orders
--      - Loyal       : 40-59 orders
--      - Power Buyer : 60-100 orders
WITH order_items AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        SUM(reordered) AS reordered_items
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_metrics AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE o.eval_set = 'prior') AS prior_orders,
        COALESCE(SUM(oi.basket_size), 0) AS prior_items,
        COALESCE(SUM(oi.reordered_items), 0) AS prior_reordered_items,
        AVG(o.days_since_prior_order) AS avg_interval_days
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
),
segmented AS (
    SELECT
        CASE
            WHEN total_orders <= 9  THEN '1. Casual (4-9)'
            WHEN total_orders <= 19 THEN '2. Regular (10-19)'
            WHEN total_orders <= 39 THEN '3. Frequent (20-39)'
            WHEN total_orders <= 59 THEN '4. Loyal (40-59)'
            ELSE '5. Power Buyer (60-100)'
        END AS customer_segment,
        total_orders,
        prior_orders,
        prior_items,
        prior_reordered_items,
        avg_interval_days
    FROM user_metrics
)
SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    SUM(total_orders) AS total_orders,
    ROUND(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER (), 2) AS pct_of_orders,
    SUM(prior_items) AS total_prior_items,
    ROUND(100.0 * SUM(prior_items) / SUM(SUM(prior_items)) OVER (), 2) AS pct_of_prior_items,
    ROUND(SUM(prior_items)::NUMERIC / NULLIF(SUM(prior_orders), 0), 2) AS avg_basket_size,
    ROUND(100.0 * SUM(prior_reordered_items) / NULLIF(SUM(prior_items), 0), 2) AS weighted_reorder_pct,
    ROUND(AVG(avg_interval_days), 2) AS avg_interval_days
FROM segmented
GROUP BY customer_segment
ORDER BY customer_segment;

-- 2. Behavioral Archetype Segmentation: Explorer vs. Balanced vs. Habit-Driven
--    Business Purpose: Distinguish customers who routinely repurchase staples
--    from customers frequently trying new products.
--    Note: Measured on prior orders with order_number >= 2 (where reorders are possible).
WITH user_repeat_behavior AS (
    SELECT
        o.user_id,
        COUNT(DISTINCT o.order_id) AS repeat_prior_orders,
        COUNT(*) AS repeat_prior_items,
        SUM(op.reordered) AS reordered_items,
        ROUND(100.0 * SUM(op.reordered) / COUNT(*), 2) AS user_reorder_pct
    FROM instacart.orders o
    JOIN instacart.order_products_prior op
        ON op.order_id = o.order_id
    WHERE o.order_number >= 2
    GROUP BY o.user_id
),
archetypes AS (
    SELECT
        CASE
            WHEN user_reorder_pct < 30  THEN '1. Explorer (<30% reordered)'
            WHEN user_reorder_pct < 60  THEN '2. Balanced (30-59.9% reordered)'
            WHEN user_reorder_pct < 80  THEN '3. Habit-Driven (60-79.9% reordered)'
            ELSE '4. Routine Loyal (80%+ reordered)'
        END AS buyer_archetype,
        repeat_prior_orders,
        repeat_prior_items,
        reordered_items
    FROM user_repeat_behavior
)
SELECT
    buyer_archetype,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(AVG(repeat_prior_orders), 2) AS avg_repeat_orders,
    ROUND(SUM(repeat_prior_items)::NUMERIC / SUM(repeat_prior_orders), 2) AS avg_basket_size,
    ROUND(100.0 * SUM(reordered_items) / SUM(repeat_prior_items), 2) AS archetype_reorder_pct
FROM archetypes
GROUP BY buyer_archetype
ORDER BY buyer_archetype;

-- 3. Customer Product Breadth vs. Frequency Segment (pre-deduplicated for speed)
WITH user_products AS (
    SELECT o.user_id, op.product_id
    FROM instacart.orders o
    JOIN instacart.order_products_prior op
        ON op.order_id = o.order_id
    GROUP BY o.user_id, op.product_id
),
user_sku_cnt AS (
    SELECT user_id, COUNT(*) AS unique_skus
    FROM user_products
    GROUP BY user_id
),
user_ord_cnt AS (
    SELECT user_id, COUNT(*) AS total_orders
    FROM instacart.orders
    GROUP BY user_id
)
SELECT
    CASE
        WHEN uo.total_orders <= 9  THEN '1. Casual (4-9)'
        WHEN uo.total_orders <= 19 THEN '2. Regular (10-19)'
        WHEN uo.total_orders <= 39 THEN '3. Frequent (20-39)'
        WHEN uo.total_orders <= 59 THEN '4. Loyal (40-59)'
        ELSE '5. Power Buyer (60-100)'
    END AS customer_segment,
    ROUND(AVG(us.unique_skus), 2) AS avg_unique_skus_prior,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY us.unique_skus) AS median_unique_skus_prior,
    MAX(us.unique_skus) AS max_unique_skus_prior
FROM user_ord_cnt uo
JOIN user_sku_cnt us
    ON us.user_id = uo.user_id
GROUP BY 1
ORDER BY 1;
