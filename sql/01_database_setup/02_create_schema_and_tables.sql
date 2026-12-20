-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 1 - Database Architecture and Setup
-- File         : 02_create_schema_and_tables.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Create the dedicated 'instacart' schema and all 6 normalized
--                relational tables with primary keys, foreign keys, check
--                constraints, and self-documenting catalog comments.
--
-- Execution Notes:
--   - Ensure you are connected to 'instacart_db' before executing this script.
--   - Tables are created in dependency order (dimensions before facts).
--   - Source CSV files will be imported on Day 2 into these tables.
-- ============================================================================

-- Create a dedicated schema instead of polluting the default 'public' schema.
CREATE SCHEMA IF NOT EXISTS instacart;

COMMENT ON SCHEMA instacart IS
    'Core relational schema storing Kaggle Instacart grocery orders, products, aisles, and departments.';

-- Optional session convenience: prioritize 'instacart' in search_path.
SET search_path TO instacart, public;

-- ============================================================================
-- 1. DIMENSION TABLE: aisles
--    Business Purpose: Categorizes grocery products into fine-grained store
--    aisles (e.g., fresh vegetables, specialty cheeses, yogurt).
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.aisles (
    aisle_id    INTEGER         NOT NULL,
    aisle       VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_aisles
        PRIMARY KEY (aisle_id),
    CONSTRAINT chk_aisles_id_positive
        CHECK (aisle_id > 0),
    CONSTRAINT chk_aisles_name_not_blank
        CHECK (btrim(aisle) <> '')
);

COMMENT ON TABLE instacart.aisles IS
    'Dimension table containing grocery store aisle classifications (source: aisles.csv).';
COMMENT ON COLUMN instacart.aisles.aisle_id IS
    'Unique surrogate identifier for each aisle (Primary Key).';
COMMENT ON COLUMN instacart.aisles.aisle IS
    'Descriptive aisle name (lowercase in source dataset).';

-- ============================================================================
-- 2. DIMENSION TABLE: departments
--    Business Purpose: Groups aisles and products into top-level store
--    departments (e.g., produce, dairy eggs, beverages, frozen).
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.departments (
    department_id   INTEGER         NOT NULL,
    department      VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_departments
        PRIMARY KEY (department_id),
    CONSTRAINT chk_departments_id_positive
        CHECK (department_id > 0),
    CONSTRAINT chk_departments_name_not_blank
        CHECK (btrim(department) <> '')
);

COMMENT ON TABLE instacart.departments IS
    'Dimension table containing top-level store departments (source: departments.csv).';
COMMENT ON COLUMN instacart.departments.department_id IS
    'Unique surrogate identifier for each department (Primary Key).';
COMMENT ON COLUMN instacart.departments.department IS
    'Descriptive department name (lowercase in source dataset).';

-- ============================================================================
-- 3. DIMENSION TABLE: products
--    Business Purpose: Master product catalog linking every SKU to its aisle
--    and department for product performance and category analytics.
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.products (
    product_id      INTEGER         NOT NULL,
    product_name    VARCHAR(255)    NOT NULL,
    aisle_id        INTEGER         NOT NULL,
    department_id   INTEGER         NOT NULL,

    CONSTRAINT pk_products
        PRIMARY KEY (product_id),
    CONSTRAINT fk_products_aisle
        FOREIGN KEY (aisle_id)
        REFERENCES instacart.aisles (aisle_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT fk_products_department
        FOREIGN KEY (department_id)
        REFERENCES instacart.departments (department_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT chk_products_id_positive
        CHECK (product_id > 0),
    CONSTRAINT chk_products_name_not_blank
        CHECK (btrim(product_name) <> '')
);

COMMENT ON TABLE instacart.products IS
    'Master product catalog referencing aisles and departments (source: products.csv).';
COMMENT ON COLUMN instacart.products.product_id IS
    'Unique identifier for each product SKU (Primary Key).';
COMMENT ON COLUMN instacart.products.product_name IS
    'Customer-facing name of the product.';
COMMENT ON COLUMN instacart.products.aisle_id IS
    'Foreign Key referencing instacart.aisles(aisle_id).';
COMMENT ON COLUMN instacart.products.department_id IS
    'Foreign Key referencing instacart.departments(department_id).';

-- ============================================================================
-- 4. FACT / HEADER TABLE: orders
--    Business Purpose: Captures order-level header metadata including customer
--    identifier, sequential order number, dataset partition, timing, and days
--    elapsed since the customer's prior order.
--    Design Note:
--      - Kaggle does not supply a separate users.csv file; user_id acts as a
--        degenerate customer dimension key on orders.
--      - days_since_prior_order uses NUMERIC(5,1) because source CSV values
--        are formatted as decimals (e.g., 15.0) and are NULL for each
--        customer's first order (order_number = 1).
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.orders (
    order_id                INTEGER         NOT NULL,
    user_id                 INTEGER         NOT NULL,
    eval_set                VARCHAR(10)     NOT NULL,
    order_number            SMALLINT        NOT NULL,
    order_dow               SMALLINT        NOT NULL,
    order_hour_of_day       SMALLINT        NOT NULL,
    days_since_prior_order  NUMERIC(5,1)    NULL,

    CONSTRAINT pk_orders
        PRIMARY KEY (order_id),
    CONSTRAINT chk_orders_id_positive
        CHECK (order_id > 0),
    CONSTRAINT chk_orders_user_id_positive
        CHECK (user_id > 0),
    CONSTRAINT chk_orders_eval_set
        CHECK (eval_set IN ('prior', 'train', 'test')),
    CONSTRAINT chk_orders_number_positive
        CHECK (order_number >= 1),
    CONSTRAINT chk_orders_dow_range
        CHECK (order_dow BETWEEN 0 AND 6),
    CONSTRAINT chk_orders_hour_range
        CHECK (order_hour_of_day BETWEEN 0 AND 23),
    CONSTRAINT chk_orders_days_since_prior_non_negative
        CHECK (days_since_prior_order IS NULL OR days_since_prior_order >= 0)
);

COMMENT ON TABLE instacart.orders IS
    'Order header fact table recording customer order sequence, day/hour timing, and recency (source: orders.csv).';
COMMENT ON COLUMN instacart.orders.order_id IS
    'Unique identifier for each customer order (Primary Key).';
COMMENT ON COLUMN instacart.orders.user_id IS
    'Unique customer identifier (degenerate dimension; no separate users table exists in Kaggle source).';
COMMENT ON COLUMN instacart.orders.eval_set IS
    'Dataset split indicator: prior (historical orders), train (labeled latest order), or test (unlabeled holdout).';
COMMENT ON COLUMN instacart.orders.order_number IS
    'Sequential order index per customer starting at 1 for the first recorded order.';
COMMENT ON COLUMN instacart.orders.order_dow IS
    'Day of week on which the order was placed (0 = Sunday through 6 = Saturday in Kaggle convention).';
COMMENT ON COLUMN instacart.orders.order_hour_of_day IS
    'Hour of day (0-23, 24-hour clock) when the order was placed.';
COMMENT ON COLUMN instacart.orders.days_since_prior_order IS
    'Days elapsed since the customer''s previous order; NULL when order_number = 1.';

-- ============================================================================
-- 5. FACT / LINE-ITEM TABLE: order_products_prior
--    Business Purpose: Stores item-level basket lines for historical ('prior')
--    orders, capturing add-to-cart sequence and reorder indicator.
--    Note: Uses composite Primary Key (order_id, product_id) because each
--    product appears at most once per order in the Instacart dataset.
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.order_products_prior (
    order_id            INTEGER     NOT NULL,
    product_id          INTEGER     NOT NULL,
    add_to_cart_order   SMALLINT    NOT NULL,
    reordered           SMALLINT    NOT NULL,

    CONSTRAINT pk_order_products_prior
        PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_op_prior_order
        FOREIGN KEY (order_id)
        REFERENCES instacart.orders (order_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT fk_op_prior_product
        FOREIGN KEY (product_id)
        REFERENCES instacart.products (product_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT chk_op_prior_cart_order_positive
        CHECK (add_to_cart_order >= 1),
    CONSTRAINT chk_op_prior_reordered_binary
        CHECK (reordered IN (0, 1))
);

COMMENT ON TABLE instacart.order_products_prior IS
    'Historical order line-item bridge/fact table for eval_set = prior orders (source: order_products__prior.csv).';
COMMENT ON COLUMN instacart.order_products_prior.order_id IS
    'Order identifier referencing instacart.orders(order_id); part 1 of composite Primary Key.';
COMMENT ON COLUMN instacart.order_products_prior.product_id IS
    'Product identifier referencing instacart.products(product_id); part 2 of composite Primary Key.';
COMMENT ON COLUMN instacart.order_products_prior.add_to_cart_order IS
    '1-based sequence indicating the order in which the item was added to the basket.';
COMMENT ON COLUMN instacart.order_products_prior.reordered IS
    'Binary flag: 1 if this customer has ordered the product previously, 0 if first-time purchase.';

-- ============================================================================
-- 6. FACT / LINE-ITEM TABLE: order_products_train
--    Business Purpose: Stores item-level basket lines for the most recent
--    labeled ('train') order per customer in the training subset.
-- ============================================================================
CREATE TABLE IF NOT EXISTS instacart.order_products_train (
    order_id            INTEGER     NOT NULL,
    product_id          INTEGER     NOT NULL,
    add_to_cart_order   SMALLINT    NOT NULL,
    reordered           SMALLINT    NOT NULL,

    CONSTRAINT pk_order_products_train
        PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_op_train_order
        FOREIGN KEY (order_id)
        REFERENCES instacart.orders (order_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT fk_op_train_product
        FOREIGN KEY (product_id)
        REFERENCES instacart.products (product_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT chk_op_train_cart_order_positive
        CHECK (add_to_cart_order >= 1),
    CONSTRAINT chk_op_train_reordered_binary
        CHECK (reordered IN (0, 1))
);

COMMENT ON TABLE instacart.order_products_train IS
    'Training-set order line-item bridge/fact table for eval_set = train orders (source: order_products__train.csv).';
COMMENT ON COLUMN instacart.order_products_train.order_id IS
    'Order identifier referencing instacart.orders(order_id); part 1 of composite Primary Key.';
COMMENT ON COLUMN instacart.order_products_train.product_id IS
    'Product identifier referencing instacart.products(product_id); part 2 of composite Primary Key.';
COMMENT ON COLUMN instacart.order_products_train.add_to_cart_order IS
    '1-based sequence indicating the order in which the item was added to the basket.';
COMMENT ON COLUMN instacart.order_products_train.reordered IS
    'Binary flag: 1 if this customer has ordered the product previously, 0 if first-time purchase.';

