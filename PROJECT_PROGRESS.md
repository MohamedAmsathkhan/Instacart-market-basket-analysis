# Project Progress Tracker — Instacart Market Basket Analysis

Last Updated: `2026-12-23`

---

## Summary

- **Current Status**: Day 3 Complete — Pushing to GitHub (`main`)
- **Completed Days**: Day 1, Day 2, Day 3 (3 / 10)
- **Pending Days**: Day 4, Day 5, Day 6, Day 7, Day 8, Day 9, Day 10
- **Next Development Task**: **Day 4 — Customer Behaviour Analysis** (ordering frequency, avg orders per customer, purchasing patterns, customer segmentation, frequent buyers, ordering intervals)

---

## Milestone Status Table

| Day | Milestone | Status | Validation Status | Git Commit | Notes |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **Day 1** | Database Architecture and Setup | Completed (Pushed) | Passed (PostgreSQL 17.12) | `4959460` | Schema, 6 tables, PK/FK/CHECK constraints, 7 secondary indexes, verification script, and architecture doc pushed to `origin/main` |
| **Day 2** | Data Import and Data Cleaning | Completed (Pushed) | Passed (PostgreSQL 17.12, 37,290,032 rows) | `6f79a5f` | All 6 CSVs imported & reconciled, NULL/duplicate/FK/domain checks passed, `v_products_qa` view & quality report pushed to `origin/main` |
| **Day 3** | Exploratory Data Analysis (EDA) | Completed (Push In Progress) | Passed (PostgreSQL 17.12, full dataset) | *Recorded after push* | 4 EDA SQL scripts + summary report covering KPIs, order/customer distributions, catalog breadth, basket stats & demand skew |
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
- **Push Status**: Verified on `origin/main`.

---

## Day 2 Details — Data Import and Data Cleaning

- **Commit**: `6f79a5f125a3b1f35cafd3af28c8c3881c032a8e` (`6f79a5f`) — `Day 2: Add dataset import and data quality validation.`
- **Push Status**: Verified on `origin/main`.

---

## Day 3 Details — Exploratory Data Analysis (EDA)

### Files Created / Updated
- `sql/03_exploratory_analysis/01_dataset_overview_kpis.sql`
- `sql/03_exploratory_analysis/02_order_distribution_eda.sql`
- `sql/03_exploratory_analysis/03_product_catalog_distribution.sql`
- `sql/03_exploratory_analysis/04_basket_and_dataset_statistics.sql`
- `documentation/day_03_eda_summary.md`
- `README.md` (updated milestone progress & folder tree)
- `PROJECT_PROGRESS.md` (this file)
- Removed `sql/03_exploratory_analysis/.gitkeep` (replaced by Day 3 SQL scripts)

### Key Verified EDA Findings (PostgreSQL 17.12)
- **Scale**: 206,209 customers, 3,421,083 orders, 33,819,106 combined line items (`prior` + `train`), 49,688 SKUs, 134 aisles, 21 departments.
- **Customer Skew**: 46.30% place 4–9 orders (16.75% of orders); top 9.12% (40+ orders) drive 32.53% of orders; 1,374 users hit the 100-order cap.
- **Timing & Cadence**: Sun/Mon = 34.73% of orders; 86.28% between 08:00–19:59; median interval = 7.0 days (mean 11.11 days, 11.49% at 30d cap).
- **Basket & Reorder**: `prior` mean 10.09 / median 8 items (`train` mean 10.55 / median 9); reorder rate 58.97% (`prior`) and 59.86% (`train`).
- **Product Skew**: Median SKU = 60 prior orders vs. mean 652.76 (max 472,565); avg customer buys 64.54 unique SKUs.

### Git & Remote Status
- Remote `origin`: `https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git` (branch `main`).
- Day 3 commit message: `Day 3: Complete exploratory data analysis.`
