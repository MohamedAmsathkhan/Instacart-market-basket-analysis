-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 1 - Database Architecture and Setup
-- File         : 03_create_indexes.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Create secondary B-tree indexes to accelerate foreign key
--                joins, customer behavior tracking, temporal order analysis,
--                and market basket self-joins.
--
-- Performance Best Practice:
--   - PostgreSQL automatically indexes PRIMARY KEY columns, NOT FOREIGN KEY
--     columns.
--   - For large bulk imports on Day 2 (order_products__prior.csv is ~551 MB),
--     prefer loading CSV data BEFORE creating heavy secondary indexes, then
--     execute this script followed by ANALYZE.
--   - Script is idempotent via IF NOT EXISTS.
-- ============================================================================

-- Product dimension foreign key indexes (speeds up department/aisle rollups)
CREATE INDEX IF NOT EXISTS idx_products_aisle_id
    ON instacart.products (aisle_id);

CREATE INDEX IF NOT EXISTS idx_products_department_id
    ON instacart.products (department_id);

-- Orders table analytical indexes (customer sequence, partition, and timing)
CREATE INDEX IF NOT EXISTS idx_orders_user_id_order_number
    ON instacart.orders (user_id, order_number);

CREATE INDEX IF NOT EXISTS idx_orders_eval_set
    ON instacart.orders (eval_set);

CREATE INDEX IF NOT EXISTS idx_orders_dow_hour
    ON instacart.orders (order_dow, order_hour_of_day);

-- Line-item reverse lookup indexes (product-centric joins & reorder queries)
-- Note: (order_id, product_id) is already covered by the composite PRIMARY KEY.
CREATE INDEX IF NOT EXISTS idx_op_prior_product_id
    ON instacart.order_products_prior (product_id);

CREATE INDEX IF NOT EXISTS idx_op_train_product_id
    ON instacart.order_products_train (product_id);

-- Refresh planner statistics after index creation
ANALYZE instacart.aisles;
ANALYZE instacart.departments;
ANALYZE instacart.products;
ANALYZE instacart.orders;
ANALYZE instacart.order_products_prior;
ANALYZE instacart.order_products_train;

