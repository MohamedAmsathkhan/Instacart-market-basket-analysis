# Project Progress Tracker — Instacart Market Basket Analysis

Last Updated: `2026-12-20`

---

## Summary

- **Current Status**: Day 1 Complete — Pushing to GitHub (`main`)
- **Completed Days**: Day 1 (1 / 10)
- **Pending Days**: Day 2, Day 3, Day 4, Day 5, Day 6, Day 7, Day 8, Day 9, Day 10
- **Next Development Task**: **Day 2 — Data Import and Data Cleaning** (import all 6 CSV files, validate row counts, NULLs, duplicates, PK/FK integrity, and document cleaning decisions)

---

## Milestone Status Table

|       Day       | Milestone                                 | Status    | Validation Status         | Git Commit                      | Notes                                                                                                  |
| :--------------: | :---------------------------------------- | :-------- | :------------------------ | :------------------------------ | :----------------------------------------------------------------------------------------------------- |
| **Day 1** | Database Architecture and Setup           | Completed (Push In Progress) | Passed (PostgreSQL 17.12) | *Recorded after push* | Schema, 6 tables, PK/FK/CHECK constraints, 7 secondary indexes, verification script, and architecture doc validated |
| **Day 2** | Data Import and Data Cleaning             | Pending   | Not Started               | —                              | All 6 source CSVs verified locally in `dataset/`                                                     |
| **Day 3** | Exploratory Data Analysis (EDA)           | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 4** | Customer Behaviour Analysis               | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 5** | Product Performance Analysis              | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 6** | Order Trend Analysis                      | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 7** | Reorder and Customer Retention Analysis   | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 8** | Advanced SQL Analytics                    | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 9** | Market Basket Analysis                    | Pending   | Not Started               | —                              | —                                                                                                     |
| **Day 10** | Final Business Insights and Documentation | Pending   | Not Started               | —                              | —                                                                                                     |

---

## Day 1 Details — Database Architecture and Setup

### Files Created

- `.gitignore`
- `README.md`
- `PROJECT_PROGRESS.md`
- `dataset/README.md`
- `documentation/10_day_execution_plan.md`
- `project_architecture/database_architecture.md`
- `sql/01_database_setup/01_create_database.sql`
- `sql/01_database_setup/02_create_schema_and_tables.sql`
- `sql/01_database_setup/03_create_indexes.sql`
- `sql/01_database_setup/04_verify_schema.sql`
- `.gitkeep` placeholders in `sql/02_*` through `sql/10_*` and `business_insights/`

### SQL Scripts & Queries Completed

- `01_create_database.sql`: Creates `instacart_db` (`UTF8`, `template0`) with database comment.
- `02_create_schema_and_tables.sql`: Creates `instacart` schema and 6 normalized tables (`aisles`, `departments`, `products`, `orders`, `order_products_prior`, `order_products_train`) with PKs, composite PKs, 6 FKs (`ON UPDATE RESTRICT ON DELETE RESTRICT`), domain `CHECK` constraints, and table/column comments.
- `03_create_indexes.sql`: Creates 7 secondary B-tree indexes covering FKs and key analytical dimensions, plus `ANALYZE` statements.
- `04_verify_schema.sql`: 5 metadata validation queries verifying schema, tables/comments, columns/types, PK/FK/CHECK constraints, and indexes.

### Git & Remote Status

- Local Git repository initialized on branch `main`.
- `.gitignore` verified via `git status --ignored`: all 6 raw CSV files in `dataset/` are properly excluded.
- Remote `origin`: `https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git`.
- Day 1 commit message: `Day 1: Initialize database architecture and schema.`
- Push status: In progress (commit hash and remote verification recorded after push completes).
