# Database Architecture — Instacart Market Basket Analysis

## 1. Overview

The `instacart_db` PostgreSQL database stores normalized grocery e-commerce data from the **Kaggle Instacart Market Basket Analysis** dataset inside a dedicated `instacart` schema (keeping the default `public` schema clean).

- **RDBMS**: PostgreSQL 17+
- **Client / IDE**: pgAdmin 4 / `psql`
- **Database Name**: `instacart_db`
- **Schema Name**: `instacart`
- **Encoding**: `UTF8`
- **Modeling Pattern**: Normalized Relational / Snowflake-Hybrid Analytics Schema

---

## 2. Entity-Relationship Diagram

```mermaid
erDiagram
    AISLES ||--o{ PRODUCTS : "contains (1:N)"
    DEPARTMENTS ||--o{ PRODUCTS : "groups (1:N)"
    ORDERS ||--o{ ORDER_PRODUCTS_PRIOR : "has prior items (1:N)"
    PRODUCTS ||--o{ ORDER_PRODUCTS_PRIOR : "ordered in prior (1:N)"
    ORDERS ||--o{ ORDER_PRODUCTS_TRAIN : "has train items (1:N)"
    PRODUCTS ||--o{ ORDER_PRODUCTS_TRAIN : "ordered in train (1:N)"

    AISLES {
        INTEGER aisle_id PK "Positive, NOT NULL"
        VARCHAR(100) aisle "NOT NULL, non-blank"
    }

    DEPARTMENTS {
        INTEGER department_id PK "Positive, NOT NULL"
        VARCHAR(100) department "NOT NULL, non-blank"
    }

    PRODUCTS {
        INTEGER product_id PK "Positive, NOT NULL"
        VARCHAR(255) product_name "NOT NULL, non-blank"
        INTEGER aisle_id FK "References aisles.aisle_id"
        INTEGER department_id FK "References departments.department_id"
    }

    ORDERS {
        INTEGER order_id PK "Positive, NOT NULL"
        INTEGER user_id "Degenerate customer key"
        VARCHAR(10) eval_set "prior | train | test"
        SMALLINT order_number ">= 1"
        SMALLINT order_dow "0 (Sun) - 6 (Sat)"
        SMALLINT order_hour_of_day "0 - 23"
        NUMERIC(5,1) days_since_prior_order "NULL for order_number=1, >= 0"
    }

    ORDER_PRODUCTS_PRIOR {
        INTEGER order_id PK,FK "References orders.order_id"
        INTEGER product_id PK,FK "References products.product_id"
        SMALLINT add_to_cart_order ">= 1"
        SMALLINT reordered "0 or 1"
    }

    ORDER_PRODUCTS_TRAIN {
        INTEGER order_id PK,FK "References orders.order_id"
        INTEGER product_id PK,FK "References products.product_id"
        SMALLINT add_to_cart_order ">= 1"
        SMALLINT reordered "0 or 1"
    }
```

---

## 3. Table Relationships & Referential Integrity

| Child Table | Foreign Key Column | Parent Table | Referenced Column | Cardinality | On Update / Delete |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `instacart.products` | `aisle_id` | `instacart.aisles` | `aisle_id` | N : 1 | `RESTRICT` / `RESTRICT` |
| `instacart.products` | `department_id` | `instacart.departments` | `department_id` | N : 1 | `RESTRICT` / `RESTRICT` |
| `instacart.order_products_prior` | `order_id` | `instacart.orders` | `order_id` | N : 1 | `RESTRICT` / `RESTRICT` |
| `instacart.order_products_prior` | `product_id` | `instacart.products` | `product_id` | N : 1 | `RESTRICT` / `RESTRICT` |
| `instacart.order_products_train` | `order_id` | `instacart.orders` | `order_id` | N : 1 | `RESTRICT` / `RESTRICT` |
| `instacart.order_products_train` | `product_id` | `instacart.products` | `product_id` | N : 1 | `RESTRICT` / `RESTRICT` |

### Key Design Decisions

1. **No Separate `users` Table**: The Kaggle Instacart dataset does not ship a `users.csv` file. `user_id` is modeled directly as a degenerate dimension key on `instacart.orders`. Customer-level summaries and segmentation views will be derived from `orders` in Day 4 and Day 8.
2. **Composite Primary Keys on Line-Item Tables**: Both `order_products_prior` and `order_products_train` use `(order_id, product_id)` as a composite PK to prevent duplicate product rows within the same basket and accelerate order-level joins.
3. **`days_since_prior_order` as `NUMERIC(5,1)`**: Source CSV values are formatted with a decimal component (e.g., `15.0`) and are blank (`NULL`) for each customer's first order (`order_number = 1`). Using `NUMERIC(5,1)` prevents bulk-load cast errors and preserves exact source fidelity prior to Day 2 data quality profiling.
4. **Separate `prior` and `train` Tables**: Source data partitions historical orders (`prior`) from the most recent labeled order (`train`) and unlabeled holdout orders (`test`). Preserving separate tables maintains lineage with the raw Kaggle files; unified analytical views can be introduced in Day 8 if needed.
5. **Conservative `RESTRICT` Foreign Keys**: Prevents accidental cascading deletes or orphan records in analytical fact tables.
6. **Domain `CHECK` Constraints**: Enforces valid value boundaries at the database layer (`eval_set`, `order_dow` 0–6, `order_hour_of_day` 0–23, binary `reordered` 0/1, positive IDs, non-blank dimension names).
7. **Deferred Uniqueness on Dimension Names**: `aisle` and `department` names are marked `NOT NULL` and non-blank, but uniqueness constraints are intentionally deferred until Day 2 duplicate audits confirm source cleanliness.

---

## 4. Indexing Strategy

PostgreSQL automatically creates indexes for `PRIMARY KEY` constraints, **not** for `FOREIGN KEY` constraints. Dedicated secondary B-tree indexes are scripted separately in `sql/01_database_setup/03_create_indexes.sql`:

| Index Name | Table | Column(s) | Analytical Purpose |
| :--- | :--- | :--- | :--- |
| `idx_products_aisle_id` | `products` | `(aisle_id)` | Accelerates aisle-level joins and rollups |
| `idx_products_department_id` | `products` | `(department_id)` | Accelerates department-level joins and rollups |
| `idx_orders_user_id_order_number` | `orders` | `(user_id, order_number)` | Speeds up customer journey, frequency, and `LAG`/`LEAD` queries |
| `idx_orders_eval_set` | `orders` | `(eval_set)` | Filters `prior`, `train`, and `test` partitions efficiently |
| `idx_orders_dow_hour` | `orders` | `(order_dow, order_hour_of_day)` | Supports temporal demand heatmaps and peak-hour analysis |
| `idx_op_prior_product_id` | `order_products_prior` | `(product_id)` | Enables reverse product lookups and reorder rate aggregations |
| `idx_op_train_product_id` | `order_products_train` | `(product_id)` | Enables reverse product lookups for training orders |

> **Bulk-Load Best Practice (Day 2)**: Because `order_products__prior.csv` is ~551 MB, import CSV data into the base tables **before** building heavy secondary indexes and running `ANALYZE`.

---

## 5. Execution Order (pgAdmin 4 / psql)

1. Connect to default `postgres` database → Run `sql/01_database_setup/01_create_database.sql`
2. Connect to `instacart_db` → Run `sql/01_database_setup/02_create_schema_and_tables.sql`
3. Connect to `instacart_db` → Run `sql/01_database_setup/03_create_indexes.sql` *(or run after Day 2 bulk import for optimal load performance)*
4. Connect to `instacart_db` → Run `sql/01_database_setup/04_verify_schema.sql`

