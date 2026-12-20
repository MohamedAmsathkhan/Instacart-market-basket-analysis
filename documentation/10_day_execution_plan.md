# 10-Day Development Plan — Instacart Market Basket Analysis

A structured, milestone-driven SQL portfolio roadmap designed to reflect real-world Data Analyst workflows using **PostgreSQL 17+** and **pgAdmin 4**.

---

## Roadmap Overview

| Day | Milestone | SQL Folder | Key Deliverables |
| :---: | :--- | :--- | :--- |
| **Day 1** | Database Architecture and Setup | `sql/01_database_setup/` | Database creation, `instacart` schema, 6 normalized tables, PK/FK/CHECK constraints, catalog comments, indexing script, verification script, ER architecture doc |
| **Day 2** | Data Import and Data Cleaning | `sql/02_data_import_cleaning/` | Bulk import of all 6 CSVs (`\copy` / `COPY`), row count reconciliation, NULL checks, duplicate detection, PK/FK integrity audit, outlier checks, cleaning log |
| **Day 3** | Exploratory Data Analysis (EDA) | `sql/03_exploratory_analysis/` | Total customers, orders, products, departments, aisles, `eval_set` split, order & product distributions, overall dataset KPI summary |
| **Day 4** | Customer Behaviour Analysis | `sql/04_customer_analysis/` | Orders per customer, frequency distribution, customer segmentation (e.g., New / Occasional / Regular / Loyal), high-frequency buyers, ordering interval patterns |
| **Day 5** | Product Performance Analysis | `sql/05_product_analysis/` | Most & least purchased products, top departments and aisles, product popularity tiers, product reorder performance, department-wise SKU breakdown |
| **Day 6** | Order Trend Analysis | `sql/06_order_analysis/` | Orders by day of week and hour, peak demand windows, average/median basket size, products per order distribution, days-since-prior-order intervals |
| **Day 7** | Reorder and Customer Retention Analysis | `sql/07_reorder_analysis/` | Overall reorder rate, top reordered products, first-time vs. repeat purchase mix, customer reorder propensity, retention cohort/indicator metrics |
| **Day 8** | Advanced SQL Analytics | `sql/08_advanced_sql/` | Production queries using `INNER`/`LEFT`/`RIGHT`/`SELF JOIN`, subqueries, CTEs, Recursive CTEs, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `CASE WHEN`, `UNION`, aggregates, views, materialized views, and stored functions |
| **Day 9** | Market Basket Analysis | `sql/09_market_basket_analysis/` | Co-occurrence product pairs, pairwise frequency, Support, Confidence, Lift calculations, basket combination analysis, cross-selling opportunity ranking |
| **Day 10** | Final Business Insights and Documentation | `sql/10_business_insights/` | Consolidated findings, executive summary, actionable business recommendations, final SQL & architecture docs, full script validation, polished GitHub README |

---

## Daily Contribution & Quality Workflow

For each development day:
1. Work strictly on the assigned day's milestone.
2. Write clean, well-commented, PostgreSQL-compatible SQL scripts with clear business context.
3. Execute and validate all queries against PostgreSQL 17 before committing.
4. Update documentation, `PROJECT_PROGRESS.md`, and `README.md` as appropriate.
5. Never fabricate metrics or commit raw CSVs/credentials.
6. Create a clean, descriptive Git commit (e.g., `Day 1: Initialize database architecture and schema.`).
7. Push to GitHub once the remote repository is configured.

