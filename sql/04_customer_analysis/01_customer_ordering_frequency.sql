-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 4 - Customer Behaviour Analysis
-- File         : 01_customer_ordering_frequency.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Quantify customer ordering frequency, average orders per
--                customer, and Pareto order/item concentration across the
--                entire customer base (206,209 users).
-- ============================================================================

-- 1. Core Customer Frequency & Volume Summary (All eval_sets vs. Prior)
WITH order_items AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        SUM(reordered) AS reordered_items
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_summary AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders_all,
        COUNT(*) FILTER (WHERE o.eval_set = 'prior') AS prior_orders,
        COALESCE(SUM(oi.basket_size), 0) AS prior_items,
        COALESCE(SUM(oi.reordered_items), 0) AS prior_reordered_items,
        AVG(o.days_since_prior_order) AS avg_interval_days
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
)
SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_orders_all), 2) AS avg_orders_all,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_orders_all) AS median_orders_all,
    ROUND(AVG(prior_orders), 2) AS avg_prior_orders,
    ROUND(AVG(prior_items), 2) AS avg_prior_items_per_customer,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY prior_items) AS median_prior_items,
    ROUND(AVG(avg_interval_days), 2) AS mean_of_user_avg_interval_days,
    ROUND(100.0 * SUM(prior_reordered_items) / NULLIF(SUM(prior_items), 0), 2) AS overall_prior_reorder_pct
FROM user_summary;

-- 2. Pareto Concentration Curve: Share of Total Orders & Items by Customer Decile
--    Business Purpose: Measure revenue/volume concentration among top buyers
--    to guide loyalty program investment.
WITH order_items AS (
    SELECT order_id, COUNT(*) AS basket_size
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_totals AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders,
        COALESCE(SUM(oi.basket_size), 0) AS prior_items
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
),
ranked AS (
    SELECT
        user_id,
        total_orders,
        prior_items,
        NTILE(10) OVER (ORDER BY total_orders DESC, prior_items DESC, user_id) AS order_decile
    FROM user_totals
)
SELECT
    order_decile,
    COUNT(*) AS customer_count,
    MIN(total_orders) AS min_orders,
    MAX(total_orders) AS max_orders,
    SUM(total_orders) AS total_orders,
    ROUND(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER (), 2) AS pct_of_orders,
    ROUND(
        100.0 * SUM(SUM(total_orders)) OVER (ORDER BY order_decile)
        / SUM(SUM(total_orders)) OVER (),
        2
    ) AS cumulative_pct_of_orders,
    SUM(prior_items) AS total_prior_items,
    ROUND(100.0 * SUM(prior_items) / SUM(SUM(prior_items)) OVER (), 2) AS pct_of_prior_items,
    ROUND(
        100.0 * SUM(SUM(prior_items)) OVER (ORDER BY order_decile)
        / SUM(SUM(prior_items)) OVER (),
        2
    ) AS cumulative_pct_of_items
FROM ranked
GROUP BY order_decile
ORDER BY order_decile;

-- 3. Top-Share Concentration Check (Top 1%, 5%, 10%, 20% of Customers by Order Count)
WITH user_totals AS (
    SELECT user_id, COUNT(*) AS total_orders
    FROM instacart.orders
    GROUP BY user_id
),
ranked AS (
    SELECT
        total_orders,
        ROW_NUMBER() OVER (ORDER BY total_orders DESC, user_id) AS rn,
        COUNT(*) OVER () AS total_users,
        SUM(total_orders) OVER () AS grand_total_orders
    FROM user_totals
)
SELECT
    threshold_label,
    COUNT(*) AS customer_count,
    SUM(total_orders) AS orders_captured,
    ROUND(100.0 * SUM(total_orders) / MAX(grand_total_orders), 2) AS pct_of_all_orders
FROM (
    SELECT 'Top 1% customers' AS threshold_label, 1 AS sort_ord, total_orders, grand_total_orders
    FROM ranked WHERE rn <= CEIL(total_users * 0.01)
    UNION ALL
    SELECT 'Top 5% customers', 2, total_orders, grand_total_orders
    FROM ranked WHERE rn <= CEIL(total_users * 0.05)
    UNION ALL
    SELECT 'Top 10% customers', 3, total_orders, grand_total_orders
    FROM ranked WHERE rn <= CEIL(total_users * 0.10)
    UNION ALL
    SELECT 'Top 20% customers', 4, total_orders, grand_total_orders
    FROM ranked WHERE rn <= CEIL(total_users * 0.20)
) slices
GROUP BY threshold_label, sort_ord
ORDER BY sort_ord;
