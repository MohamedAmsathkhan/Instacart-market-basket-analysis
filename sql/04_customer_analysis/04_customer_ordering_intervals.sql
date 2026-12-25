-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 4 - Customer Behaviour Analysis
-- File         : 04_customer_ordering_intervals.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Analyze customer ordering intervals, cadence regularity
--                (standard deviation), and shopping-time preferences across
--                customer frequency tiers.
--    Note: days_since_prior_order is right-censored at 30.0 days in Kaggle.
-- ============================================================================

-- 1. Customer Cadence Segmentation (by Mean days_since_prior_order per Customer)
WITH order_items AS (
    SELECT order_id, COUNT(*) AS basket_size
    FROM instacart.order_products_prior
    GROUP BY order_id
),
user_cadence AS (
    SELECT
        o.user_id,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE o.eval_set = 'prior') AS prior_orders,
        COALESCE(SUM(oi.basket_size), 0) AS prior_items,
        AVG(o.days_since_prior_order) AS avg_interval_days,
        STDDEV_POP(o.days_since_prior_order) AS stddev_interval_days
    FROM instacart.orders o
    LEFT JOIN order_items oi
        ON oi.order_id = o.order_id
    GROUP BY o.user_id
)
SELECT
    CASE
        WHEN avg_interval_days <= 7   THEN '1. Weekly or Faster (<=7d)'
        WHEN avg_interval_days <= 14  THEN '2. Bi-Weekly (7.1-14d)'
        WHEN avg_interval_days <= 21  THEN '3. Tri-Weekly (14.1-21d)'
        ELSE '4. Monthly/Infrequent (>21d)'
    END AS cadence_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(AVG(total_orders), 2) AS avg_total_orders,
    ROUND(SUM(prior_items)::NUMERIC / NULLIF(SUM(prior_orders), 0), 2) AS avg_basket_size,
    ROUND(AVG(avg_interval_days), 2) AS segment_mean_interval,
    ROUND(AVG(stddev_interval_days), 2) AS avg_interval_stddev
FROM user_cadence
GROUP BY 1
ORDER BY 1;

-- 2. Cadence Consistency Check (Regular Routine vs. Erratic Shoppers)
--    Uses per-user STDDEV_POP(days_since_prior_order) on repeat orders.
WITH user_regularity AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders,
        AVG(days_since_prior_order) AS avg_interval_days,
        STDDEV_POP(days_since_prior_order) AS stddev_interval_days
    FROM instacart.orders
    GROUP BY user_id
)
SELECT
    CASE
        WHEN stddev_interval_days <= 3  THEN '1. Very Consistent (stddev <=3d)'
        WHEN stddev_interval_days <= 7  THEN '2. Moderately Consistent (3.1-7d)'
        WHEN stddev_interval_days <= 10 THEN '3. Variable (7.1-10d)'
        ELSE '4. Highly Irregular (>10d)'
    END AS regularity_tier,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(AVG(total_orders), 2) AS avg_total_orders,
    ROUND(AVG(avg_interval_days), 2) AS avg_interval_days
FROM user_regularity
GROUP BY 1
ORDER BY 1;

-- 3. Shopping-Day Preference (Weekend [Sat/Sun] vs. Weekday) by Frequency Tier
--    Kaggle order_dow: 0 = Sunday, 6 = Saturday.
WITH user_timing AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE order_dow IN (0, 6)) AS weekend_orders,
        ROUND(100.0 * COUNT(*) FILTER (WHERE order_dow IN (0, 6)) / COUNT(*), 2) AS weekend_order_pct
    FROM instacart.orders
    GROUP BY user_id
)
SELECT
    CASE
        WHEN total_orders <= 9  THEN '1. Casual (4-9)'
        WHEN total_orders <= 19 THEN '2. Regular (10-19)'
        WHEN total_orders <= 39 THEN '3. Frequent (20-39)'
        WHEN total_orders <= 59 THEN '4. Loyal (40-59)'
        ELSE '5. Power Buyer (60-100)'
    END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * SUM(weekend_orders) / SUM(total_orders), 2) AS pct_orders_on_weekend,
    ROUND(100.0 * COUNT(*) FILTER (WHERE weekend_order_pct >= 50.0) / COUNT(*), 2) AS pct_mostly_weekend_buyers
FROM user_timing
GROUP BY 1
ORDER BY 1;
