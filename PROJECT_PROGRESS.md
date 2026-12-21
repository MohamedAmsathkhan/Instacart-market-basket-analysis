# Project Progress Tracker — Instacart Market Basket Analysis

Last Updated: `2026-12-21`

---

## Summary

- **Current Status**: Day 2 Complete — Pushing to GitHub (`main`)
- **Completed Days**: Day 1, Day 2 (2 / 10)
- **Pending Days**: Day 3, Day 4, Day 5, Day 6, Day 7, Day 8, Day 9, Day 10
- **Next Development Task**: **Day 3 — Exploratory Data Analysis (EDA)** (total customers, orders, products, departments, aisles, order/product distributions, overall dataset statistics)

---

## Milestone Status Table

| Day | Milestone | Status | Validation Status | Git Commit | Notes |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **Day 1** | Database Architecture and Setup | Completed (Pushed) | Passed (PostgreSQL 17.12) | `4959460` | Schema, 6 tables, PK/FK/CHECK constraints, 7 secondary indexes, verification script, and architecture doc pushed to `origin/main` |
| **Day 2** | Data Import and Data Cleaning | Completed (Push In Progress) | Passed (PostgreSQL 17.12, 37,290,032 rows) | *Recorded after push* | All 6 CSVs imported & reconciled, NULL/duplicate/FK/domain checks passed, `v_products_qa` view & quality report created |
| **Day 3** | Exploratory Data Analysis (EDA) | Pending | Not Started | — | — |
| **Day 4** | Customer Behaviour Analysis | Pending | Not Started | — | — |
| **Day 5** | Product Performance Analysis | Pending | Not Started | — | — |
| **Day 6** | Order Trend Analysis | Pending | Not Started | — | — |
| **Day 7** | Reorder and Customer Retention Analysis | Pending | Not Started | — | — |
| **Day 8** | Advanced SQL Analytics | Pending | Not Started | — | — |
| **Day 9** | Market Basket Analysis | Pending | Not Started | — | — |
| **Day 10** | Final Business Insights and Documentation | Pending | Not Started | — | — |

---

## Day 1 Details — Database Architecture and Setup

- **Commit**: `49594603b05055930d794c770875722ce29ac3a1` (`4959460`) — `Day 1: Initialize database architecture and schema.`
- **Push Status**: Verified on `origin/main` (`https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git`).
- **Artifacts**: 4 DDL/verification scripts in `sql/01_database_setup/`, `project_architecture/database_architecture.md`, `documentation/10_day_execution_plan.md`, `dataset/README.md`, `README.md`, `.gitignore`.

---

## Day 2 Details — Data Import and Data Cleaning

### Files Created / Updated
- `sql/02_data_import_cleaning/01_import_csv_data.sql`
- `sql/02_data_import_cleaning/02_row_count_validation.sql`
- `sql/02_data_import_cleaning/03_null_and_duplicate_checks.sql`
- `sql/02_data_import_cleaning/04_key_integrity_and_quality_checks.sql`
- `sql/02_data_import_cleaning/05_cleaning_and_qa_views.sql`
- `documentation/day_02_data_quality_report.md`
- `README.md` (updated milestone progress & folder tree)
- `PROJECT_PROGRESS.md` (this file)
- Removed `sql/02_data_import_cleaning/.gitkeep` (replaced by Day 2 SQL scripts)

### Validation Highlights (PostgreSQL 17.12 — Full Dataset)
- **Row counts**: 37,290,032 / 37,290,032 rows matched across all 6 tables (`PASS`, diff = `0`).
- **NULLs**: Only `orders.days_since_prior_order` has NULLs (**206,209** rows, 6.03%), 100% aligned with `order_number = 1`.
- **Duplicates**: 0 PK/FK/natural-key duplicates; **99** case-variant duplicate `product_name` groups (100 extra rows, 199 SKUs) preserved and flagged in `instacart.v_products_qa`.
- **Integrity**: 0 FK orphans, 0 `eval_set` misclassifications, 0 empty `prior`/`train` orders, 0 sequence gaps, 0 first-order reorder anomalies.
- **Additional flags**: `missing` (1,258 SKUs) and `other` (548 SKUs) placeholder categories flagged; 3 never-ordered SKUs documented; 30-day cap on `days_since_prior_order` (369,323 orders) noted.

### Git & Remote Status
- Remote `origin`: `https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git` (branch `main`).
- Day 2 commit message: `Day 2: Add dataset import and data quality validation.`
