-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 2 - Data Import and Data Cleaning
-- File         : 01_import_csv_data.sql
-- Database     : instacart_db (PostgreSQL 17+ / psql)
-- Purpose      : Bulk-load all 6 Kaggle Instacart CSV files into the
--                normalized 'instacart' schema in dependency order.
--
-- Execution Notes:
--   1. Run this script via psql from the repository root directory:
--        cd D:\Data_Analytics\Projects\Instacart_SQL_Project
--        psql -U postgres -d instacart_db -v ON_ERROR_STOP=1 -f sql/02_data_import_cleaning/01_import_csv_data.sql
--   2. Uses client-side \copy so PostgreSQL server superuser filesystem
--      permissions are not required.
--   3. Performance Tip: For fastest bulk loading (~37.3M total rows), run
--      this script BEFORE creating secondary indexes in
--      sql/01_database_setup/03_create_indexes.sql, then run 03_create_indexes.sql
--      (which also executes ANALYZE). For even faster loads of the 32.4M-row
--      line-item tables, you may temporarily drop and re-add PK/FK constraints
--      on order_products_prior and order_products_train around \copy so
--      PostgreSQL validates integrity in bulk rather than row-by-row.
--   4. In pgAdmin 4 GUI: right-click each table -> Import/Export Data... ->
--      select the matching CSV file with Header = ON, Delimiter = ',',
--      Encoding = UTF8, in the exact order shown below.
--   5. If re-importing into already-populated tables, uncomment the TRUNCATE
--      line below first (use with caution).
-- ============================================================================

-- TRUNCATE TABLE instacart.order_products_train, instacart.order_products_prior, instacart.orders, instacart.products, instacart.departments, instacart.aisles;

\echo 'Loading instacart.aisles from dataset/aisles.csv ...'
\copy instacart.aisles (aisle_id, aisle) FROM 'dataset/aisles.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Loading instacart.departments from dataset/departments.csv ...'
\copy instacart.departments (department_id, department) FROM 'dataset/departments.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Loading instacart.products from dataset/products.csv ...'
\copy instacart.products (product_id, product_name, aisle_id, department_id) FROM 'dataset/products.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Loading instacart.orders from dataset/orders.csv ...'
\copy instacart.orders (order_id, user_id, eval_set, order_number, order_dow, order_hour_of_day, days_since_prior_order) FROM 'dataset/orders.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Loading instacart.order_products_prior from dataset/order_products__prior.csv (32.4M rows; may take 1-3 minutes) ...'
\copy instacart.order_products_prior (order_id, product_id, add_to_cart_order, reordered) FROM 'dataset/order_products__prior.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Loading instacart.order_products_train from dataset/order_products__train.csv ...'
\copy instacart.order_products_train (order_id, product_id, add_to_cart_order, reordered) FROM 'dataset/order_products__train.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

\echo 'Refreshing planner statistics (ANALYZE) ...'
ANALYZE instacart.aisles;
ANALYZE instacart.departments;
ANALYZE instacart.products;
ANALYZE instacart.orders;
ANALYZE instacart.order_products_prior;
ANALYZE instacart.order_products_train;

\echo 'All 6 CSV files imported successfully.'
