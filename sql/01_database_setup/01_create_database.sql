-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 1 - Database Architecture and Setup
-- File         : 01_create_database.sql
-- Database     : PostgreSQL 17+ (pgAdmin 4 / psql)
-- Purpose      : Create the dedicated project database for Instacart analysis.
--
-- Execution Notes:
--   1. Run this script while connected to the default 'postgres' database.
--   2. In PostgreSQL, CREATE DATABASE cannot run inside a transaction block.
--   3. After creating the database, connect to 'instacart_db' before running
--      02_create_schema_and_tables.sql, 03_create_indexes.sql, and
--      04_verify_schema.sql.
-- ============================================================================

-- Create the database using UTF8 encoding to safely store international
-- product names and symbols present in the Kaggle Instacart catalog.
CREATE DATABASE instacart_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    TEMPLATE = template0
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE instacart_db IS
    'Portfolio project database for Kaggle Instacart Market Basket Analysis (PostgreSQL 17+).';

