-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 4 - Customer Behaviour Analysis
-- File         : 03_frequent_customers_profile.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Profile the highest-volume frequent customers (top 20 by
--                prior line items) and compare the 100-order cap cohort
--                against the rest of the customer base.
-- ============================================================================

-- 1. Top 20 Highest-Volume Customers (by Prior Line Items) with Top Department
WITH order_items AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        SUM(reordered) AS reordered_items
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_stats AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders_all,
        COUNT(*) FILTER (WHERE o.eval_set = 'prior') AS prior_orders,
        COALESCE(SUM(oi.basket_size), 0) AS total_prior_items,
        COALESCE(SUM(oi.reordered_items), 0) AS total_reordered_items,
        ROUND(AVG(o.days_since_prior_order), 2) AS avg_days_between_orders
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
),
top20_users AS (
    SELECT *
    FROM user_stats
    ORDER BY total_prior_items DESC, total_orders_all DESC, user_id
    LIMIT 20
),
top20_dept_rank AS (
    SELECT
        o.user_id,
        d.department,
        COUNT(*) AS dept_items,
        ROW_NUMBER() OVER (PARTITION BY o.user_id ORDER BY COUNT(*) DESC, d.department) AS rn
    FROM top20_users t
    JOIN instacart.orders o
        ON o.user_id = t.user_id
    JOIN instacart.order_products_prior op
        ON op.order_id = o.order_id
    JOIN instacart.products p
        ON p.product_id = op.product_id
    JOIN instacart.departments d
        ON d.department_id = p.department_id
    GROUP BY o.user_id, d.department
)
SELECT
    t.user_id,
    t.total_orders_all,
    t.prior_orders,
    t.total_prior_items,
    ROUND(t.total_prior_items::NUMERIC / NULLIF(t.prior_orders, 0), 2) AS avg_basket_size,
    ROUND(100.0 * t.total_reordered_items / NULLIF(t.total_prior_items, 0), 2) AS reorder_pct,
    t.avg_days_between_orders,
    td.department AS top_department,
    td.dept_items AS top_department_items
FROM top20_users t
LEFT JOIN top20_dept_rank td
    ON td.user_id = t.user_id
   AND td.rn = 1
ORDER BY t.total_prior_items DESC, t.user_id;

-- 2. Cohort Comparison: 100-Order Cap Customers vs. Non-Capped Customers
--    Business Purpose: Evaluate whether the 1,374 capped power users behave
--    differently from the broader customer base.
WITH order_items AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        SUM(reordered) AS reordered_items
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_stats AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE o.eval_set = 'prior') AS prior_orders,
        COALESCE(SUM(oi.basket_size), 0) AS prior_items,
        COALESCE(SUM(oi.reordered_items), 0) AS reordered_items,
        AVG(o.days_since_prior_order) AS avg_interval_days
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
)
SELECT
    CASE
        WHEN total_orders = 100 THEN '100-Order Cap Cohort'
        ELSE 'Non-Capped (4-99 orders)'
    END AS customer_cohort,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    SUM(total_orders) AS total_orders,
    ROUND(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER (), 2) AS pct_of_orders,
    SUM(prior_items) AS total_prior_items,
    ROUND(100.0 * SUM(prior_items) / SUM(SUM(prior_items)) OVER (), 2) AS pct_of_prior_items,
    ROUND(SUM(prior_items)::NUMERIC / NULLIF(SUM(prior_orders), 0), 2) AS avg_basket_size,
    ROUND(100.0 * SUM(reordered_items) / NULLIF(SUM(prior_items), 0), 2) AS reorder_pct,
    ROUND(AVG(avg_interval_days), 2) AS avg_interval_days
FROM user_stats
GROUP BY 1
ORDER BY 1;
