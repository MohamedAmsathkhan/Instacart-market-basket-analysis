-- ============================================================================
-- Project      : Instacart Market Basket Analysis
-- Day          : Day 1 - Database Architecture and Setup
-- File         : 04_verify_schema.sql
-- Database     : instacart_db (PostgreSQL 17+ / pgAdmin 4)
-- Purpose      : Read-only verification queries to confirm that the schema,
--                all 6 tables, columns, primary keys, foreign keys, check
--                constraints, indexes, and comments are properly created.
-- ============================================================================

-- 1. Verify schema exists
SELECT
    schema_name,
    schema_owner
FROM information_schema.schemata
WHERE schema_name = 'instacart';

-- 2. Verify all tables and table comments inside the instacart schema
SELECT
    c.relname AS table_name,
    obj_description(c.oid, 'pg_class') AS table_comment
FROM pg_class c
JOIN pg_namespace n
    ON n.oid = c.relnamespace
WHERE n.nspname = 'instacart'
  AND c.relkind = 'r'
ORDER BY c.relname;

-- 3. Verify column definitions, data types, and nullability
SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    character_maximum_length,
    numeric_precision,
    numeric_scale,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'instacart'
ORDER BY table_name, ordinal_position;

-- 4. Verify all PRIMARY KEY, FOREIGN KEY, and CHECK constraints
SELECT
    tc.table_name,
    tc.constraint_type,
    tc.constraint_name,
    STRING_AGG(kcu.column_name, ', ' ORDER BY kcu.ordinal_position) AS key_columns,
    ccu.table_name AS referenced_table,
    STRING_AGG(ccu.column_name, ', ' ORDER BY kcu.ordinal_position) AS referenced_columns
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
LEFT JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
   AND tc.constraint_type = 'FOREIGN KEY'
   AND ccu.table_schema = 'instacart'
WHERE tc.table_schema = 'instacart'
  AND tc.constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY', 'CHECK')
  AND tc.constraint_name NOT LIKE '%_not_null'
GROUP BY
    tc.table_name,
    tc.constraint_type,
    tc.constraint_name,
    ccu.table_name
ORDER BY
    tc.table_name,
    tc.constraint_type,
    tc.constraint_name;

-- 5. Verify secondary and primary key indexes
SELECT
    tablename AS table_name,
    indexname AS index_name,
    indexdef AS index_definition
FROM pg_indexes
WHERE schemaname = 'instacart'
ORDER BY tablename, indexname;

