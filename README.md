# Instacart Market Basket Analysis — SQL Portfolio Project

An end-to-end, industry-standard **PostgreSQL** data analytics portfolio project built on the **Kaggle Instacart Market Basket Analysis** dataset. This project follows a disciplined **10-day development lifecycle**, progressing from normalized relational database architecture and data quality engineering to advanced SQL analytics, Market Basket Analysis (Support, Confidence, Lift), and executive-ready business recommendations.

---

## Tech Stack

- **Database**: PostgreSQL 17+
- **SQL Client / IDE**: pgAdmin 4 / `psql`
- **Dataset**: Kaggle Instacart Market Basket Analysis (6 CSV files — see [`dataset/README.md`](dataset/README.md))
- **Version Control**: Git & GitHub (daily milestone commits)

---

## Repository Structure

```text
instacart-market-basket-analysis/
├── README.md
├── PROJECT_PROGRESS.md
├── .gitignore
├── dataset/
│   └── README.md
├── sql/
│   ├── 01_database_setup/
│   │   ├── 01_create_database.sql
│   │   ├── 02_create_schema_and_tables.sql
│   │   ├── 03_create_indexes.sql
│   │   └── 04_verify_schema.sql
│   ├── 02_data_import_cleaning/
│   │   ├── 01_import_csv_data.sql
│   │   ├── 02_row_count_validation.sql
│   │   ├── 03_null_and_duplicate_checks.sql
│   │   ├── 04_key_integrity_and_quality_checks.sql
│   │   └── 05_cleaning_and_qa_views.sql
│   ├── 03_exploratory_analysis/
│   │   ├── 01_dataset_overview_kpis.sql
│   │   ├── 02_order_distribution_eda.sql
│   │   ├── 03_product_catalog_distribution.sql
│   │   └── 04_basket_and_dataset_statistics.sql
│   ├── 04_customer_analysis/
│   │   ├── 01_customer_ordering_frequency.sql
│   │   ├── 02_customer_segmentation.sql
│   │   ├── 03_frequent_customers_profile.sql
│   │   └── 04_customer_ordering_intervals.sql
│   ├── 05_product_analysis/
│   │   ├── 01_top_and_bottom_products.sql
│   │   ├── 02_department_and_aisle_performance.sql
│   │   ├── 03_product_popularity_and_pareto.sql
│   │   └── 04_product_reorders_and_dept_leaders.sql
│   ├── 06_order_analysis/
│   ├── 07_reorder_analysis/
│   ├── 08_advanced_sql/
│   ├── 09_market_basket_analysis/
│   └── 10_business_insights/
├── documentation/
│   ├── 10_day_execution_plan.md
│   ├── day_02_data_quality_report.md
│   ├── day_03_eda_summary.md
│   ├── day_04_customer_behaviour_report.md
│   └── day_05_product_performance_report.md
├── business_insights/
└── project_architecture/
    └── database_architecture.md
```

---

## 10-Day Project Progress

| Day | Milestone | Status |
| :---: | :--- | :--- |
| **Day 1** | Database Architecture and Setup | Completed |
| **Day 2** | Data Import and Data Cleaning | Completed |
| **Day 3** | Exploratory Data Analysis (EDA) | Completed |
| **Day 4** | Customer Behaviour Analysis | Completed |
| **Day 5** | Product Performance Analysis | Completed |
| **Day 6** | Order Trend Analysis | Pending |
| **Day 7** | Reorder and Customer Retention Analysis | Pending |
| **Day 8** | Advanced SQL Analytics | Pending |
| **Day 9** | Market Basket Analysis | Pending |
| **Day 10** | Final Business Insights and Documentation | Pending |

See [`PROJECT_PROGRESS.md`](PROJECT_PROGRESS.md) for detailed daily tracking and [`documentation/10_day_execution_plan.md`](documentation/10_day_execution_plan.md) for the full roadmap.

---

## Database Architecture Overview

The project uses a dedicated `instacart` schema inside `instacart_db` with 6 normalized tables:

- `instacart.aisles` (PK: `aisle_id`)
- `instacart.departments` (PK: `department_id`)
- `instacart.products` (PK: `product_id`, FKs: `aisle_id`, `department_id`)
- `instacart.orders` (PK: `order_id`, degenerate customer key: `user_id`)
- `instacart.order_products_prior` (PK: `(order_id, product_id)`, FKs: `order_id`, `product_id`)
- `instacart.order_products_train` (PK: `(order_id, product_id)`, FKs: `order_id`, `product_id`)

Full ER diagram, design decisions, and indexing strategy: [`project_architecture/database_architecture.md`](project_architecture/database_architecture.md).

---

## Getting Started (Day 1 Setup)

1. Place the 6 Kaggle Instacart CSV files into `dataset/` (see [`dataset/README.md`](dataset/README.md)).
2. Connect to the default `postgres` database in pgAdmin 4 or `psql` and execute:
   - `sql/01_database_setup/01_create_database.sql`
3. Connect to `instacart_db` and execute in order:
   - `sql/01_database_setup/02_create_schema_and_tables.sql`
   - `sql/01_database_setup/03_create_indexes.sql` *(for Day 2 bulk load performance, secondary indexes may be applied right after importing the CSVs)*
   - `sql/01_database_setup/04_verify_schema.sql`

---

## Note on Data & Findings

All analytical results and business insights will be computed directly from the imported PostgreSQL dataset in Days 2–10. No synthetic or fabricated metrics are included.

