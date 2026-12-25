# Project Progress Tracker — Instacart Market Basket Analysis

Last Updated: `2026-12-25`

---

## Summary

- **Current Status**: Day 5 Complete — Pushing to GitHub (`main`)
- **Completed Days**: Day 1, Day 2, Day 3, Day 4, Day 5 (5 / 10)
- **Pending Days**: Day 6, Day 7, Day 8, Day 9, Day 10
- **Next Development Task**: **Day 6 — Order Trend Analysis** (orders by day of week, orders by hour, peak ordering periods, average basket size, products per order, ordering intervals)

---

## Milestone Status Table

| Day | Milestone | Status | Validation Status | Git Commit | Notes |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **Day 1** | Database Architecture and Setup | Completed (Pushed) | Passed (PostgreSQL 17.12) | `4959460` | Schema, 6 tables, PK/FK/CHECK constraints, 7 secondary indexes, verification script, and architecture doc pushed |
| **Day 2** | Data Import and Data Cleaning | Completed (Pushed) | Passed (PostgreSQL 17.12, 37,290,032 rows) | `6f79a5f` | All 6 CSVs imported & reconciled, NULL/duplicate/FK/domain checks passed, `v_products_qa` view & quality report pushed |
| **Day 3** | Exploratory Data Analysis (EDA) | Completed (Pushed) | Passed (PostgreSQL 17.12, full dataset) | `bd2588c` | 4 EDA SQL scripts + summary report covering KPIs, distributions, catalog breadth & demand skew pushed |
| **Day 4** | Customer Behaviour Analysis | Completed (Pushed) | Passed (PostgreSQL 17.12, full dataset) | `803f20d` | 4 customer SQL scripts + report covering Pareto skew, 5-tier segmentation, buyer archetypes, top buyers & cadence pushed |
| **Day 5** | Product Performance Analysis | Completed (Push In Progress) | Passed (PostgreSQL 17.12, full dataset) | *Recorded after push* | 4 product SQL scripts + report covering top/bottom SKUs, dept/aisle velocity, ABC Pareto, reorder extremes & dept leaders |
| **Day 6** | Order Trend Analysis | Pending | Not Started | — | — |
| **Day 7** | Reorder and Customer Retention Analysis | Pending | Not Started | — | — |
| **Day 8** | Advanced SQL Analytics | Pending | Not Started | — | — |
| **Day 9** | Market Basket Analysis | Pending | Not Started | — | — |
| **Day 10** | Final Business Insights and Documentation | Pending | Not Started | — | — |

---

## Completed Commits Summary

- **Day 1**: `4959460` — `Day 1: Initialize database architecture and schema.` (pushed to `origin/main`)
- **Day 2**: `6f79a5f` — `Day 2: Add dataset import and data quality validation.` (pushed to `origin/main`)
- **Day 3**: `bd2588c` — `Day 3: Complete exploratory data analysis.` (pushed to `origin/main`)
- **Day 4**: `803f20d` — `Day 4: Complete customer behaviour analysis.` (pushed to `origin/main`)

---

## Day 5 Details — Product Performance Analysis

### Files Created / Updated
- `sql/05_product_analysis/01_top_and_bottom_products.sql`
- `sql/05_product_analysis/02_department_and_aisle_performance.sql`
- `sql/05_product_analysis/03_product_popularity_and_pareto.sql`
- `sql/05_product_analysis/04_product_reorders_and_dept_leaders.sql`
- `documentation/day_05_product_performance_report.md`
- `README.md` (updated milestone progress & folder tree)
- `PROJECT_PROGRESS.md` (this file)
- Removed `sql/05_product_analysis/.gitkeep` (replaced by Day 5 SQL scripts)

### Key Verified Findings (PostgreSQL 17.12)
- **Top Products**: 23/25 top SKUs are `produce` (led by `Banana`: 472,565 orders, 84.35% reordered; `Bag of Organic Bananas`: 379,450); 16/25 are Organic.
- **Velocity Skew**: `produce` (3.39% of SKUs) drives **29.23%** of volume (**5,629.0 orders/SKU**); `personal care` (13.21% of SKUs) drives **1.38%** (**68.1 orders/SKU**).
- **ABC Pareto**: Top **1%** of SKUs (`497`) drive **42.80%** of volume; top **10%** (`4,969`) drive **81.44%**; bottom **46.70%** (1–50 orders) drive just **1.37%**.
- **Reorder Extremes (≥1,000 orders)**: Top 20 dominated by `milk`/dairy (up to **86.17%**); bottom 15 are 100% `pantry` spices/baking staples (down to **3.51%**).

### Git & Remote Status
- Remote `origin`: `https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git` (branch `main`).
- Day 5 commit message: `Day 5: Complete product performance analysis.`
