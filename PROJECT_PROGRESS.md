# Project Progress Tracker — Instacart Market Basket Analysis

Last Updated: `2026-12-25`

---

## Summary

- **Current Status**: Day 4 Complete — Pushing to GitHub (`main`)
- **Completed Days**: Day 1, Day 2, Day 3, Day 4 (4 / 10)
- **Pending Days**: Day 5, Day 6, Day 7, Day 8, Day 9, Day 10
- **Next Development Task**: **Day 5 — Product Performance Analysis** (most/least purchased products, top departments & aisles, product popularity, reorder performance, department-wise SKU analysis)

---

## Milestone Status Table

| Day | Milestone | Status | Validation Status | Git Commit | Notes |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **Day 1** | Database Architecture and Setup | Completed (Pushed) | Passed (PostgreSQL 17.12) | `4959460` | Schema, 6 tables, PK/FK/CHECK constraints, 7 secondary indexes, verification script, and architecture doc pushed |
| **Day 2** | Data Import and Data Cleaning | Completed (Pushed) | Passed (PostgreSQL 17.12, 37,290,032 rows) | `6f79a5f` | All 6 CSVs imported & reconciled, NULL/duplicate/FK/domain checks passed, `v_products_qa` view & quality report pushed |
| **Day 3** | Exploratory Data Analysis (EDA) | Completed (Pushed) | Passed (PostgreSQL 17.12, full dataset) | `bd2588c` | 4 EDA SQL scripts + summary report covering KPIs, distributions, catalog breadth & demand skew pushed |
| **Day 4** | Customer Behaviour Analysis | Completed (Push In Progress) | Passed (PostgreSQL 17.12, full dataset) | *Recorded after push* | 4 customer SQL scripts + report covering Pareto skew, 5-tier segmentation, buyer archetypes, top buyers & cadence |
| **Day 5** | Product Performance Analysis | Pending | Not Started | — | — |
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

---

## Day 4 Details — Customer Behaviour Analysis

### Files Created / Updated
- `sql/04_customer_analysis/01_customer_ordering_frequency.sql`
- `sql/04_customer_analysis/02_customer_segmentation.sql`
- `sql/04_customer_analysis/03_frequent_customers_profile.sql`
- `sql/04_customer_analysis/04_customer_ordering_intervals.sql`
- `documentation/day_04_customer_behaviour_report.md`
- `README.md` (updated milestone progress & folder tree)
- `PROJECT_PROGRESS.md` (this file)
- Removed `sql/04_customer_analysis/.gitkeep` (replaced by Day 4 SQL scripts)

### Key Verified Findings (PostgreSQL 17.12)
- **Pareto Skew**: Top 20% of customers generate **52.57%** of orders (**55.48%** of items); top 10% generate **34.60%** of orders.
- **5-Tier Segmentation**: Casual (4–9) = 46.30% of users / 16.75% of orders / 31.92% reorder rate; Power Buyers (60–100) = 3.34% of users / 15.88% of orders / 75.75% reorder rate / 4.44d interval.
- **Archetypes**: Routine Loyal (80%+ reordered) place **33.46** avg repeat orders (**7.1×** Explorers) with **10.64**-item baskets.
- **100-Order Cap**: 1,374 users (0.67%) drive **4.02%** of orders, shopping every **2.85** days (77.44% reorder rate).
- **Weekend Shift**: Weekend order share drops from **33.03%** (Casual) to **24.76%** (Power Buyer) as shoppers build weekday replenishment habits.

### Git & Remote Status
- Remote `origin`: `https://github.com/MohamedAmsathkhan/Instacart-market-basket-analysis.git` (branch `main`).
- Day 4 commit message: `Day 4: Complete customer behaviour analysis.`
