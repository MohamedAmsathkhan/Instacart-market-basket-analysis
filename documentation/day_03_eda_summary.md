# Day 3 Exploratory Data Analysis (EDA) Summary — Instacart Market Basket Analysis

**Execution Date**: `2026-12-23`  
**Database Engine**: PostgreSQL 17.12 (`instacart_db`, schema `instacart`)  
**SQL Scripts**: `sql/03_exploratory_analysis/01`–`04`

---

## 1. Headline Dataset KPIs

| Metric | Value |
| :--- | ---: |
| Total Customers (distinct `user_id`) | **206,209** |
| Total Orders (all `eval_set`s) | **3,421,083** |
| — `prior` orders | 3,214,874 (93.97%) |
| — `train` orders | 131,209 (3.84%) |
| — `test` orders (unlabeled holdout) | 75,000 (2.19%) |
| Avg Orders per Customer (all `eval_set`s) | **16.59** |
| Total Catalog Products (SKUs) | **49,688** |
| Total Aisles | **134** |
| Total Departments | **21** |
| Prior Line Items | **32,434,489** |
| Train Line Items | **1,384,617** |
| Combined Line Items (`prior` + `train`) | **33,819,106** |
| Unique SKUs Ordered (`prior` / `train`) | **49,677** (99.98%) / **39,123** (78.74%) |
| Avg Basket Size (`prior` / `train`) | **10.09** / **10.55** items |
| Reorder Rate (`prior` / `train`) | **58.97%** / **59.86%** |
| Ordering Interval (Mean / Median, 30d cap) | **11.11** / **7.0** days |

- **Mutually Exclusive Evaluation Cohorts**: **131,209** customers (**63.63%**) are assigned to `train`, and **75,000** (**36.37%**) to `test` — zero overlap between `train` and `test` users.

---

## 2. Order & Customer Frequency Distribution

- **Orders per Customer**: Min = **4** (dataset includes only users with ≥4 orders), P25 = **6**, Median = **10**, Mean = **16.59**, StdDev = **16.65**, P75 = **20**, P90 = **38**, P95 = **52**, P99 = **89**, Max = **100** (cap).

| Order Count Bucket | Customers | Share of Customers | Orders | Share of Orders |
| :--- | ---: | ---: | ---: | ---: |
| 4–9 orders | 95,481 | 46.30% | 573,144 | 16.75% |
| 10–19 orders | 56,797 | 27.54% | 774,533 | 22.64% |
| 20–39 orders | 35,151 | 17.05% | 960,413 | 28.07% |
| 40–59 orders | 11,888 | 5.77% | 569,696 | 16.65% |
| 60–99 orders | 5,518 | 2.68% | 405,897 | 11.86% |
| 100 orders (cap) | 1,374 | 0.67% | 137,400 | 4.02% |

- **Key Takeaway**: Strong right-skew — customers with **40+ orders** are only **9.12%** of the base yet generate **32.53%** of total orders.

### Temporal Snapshot (Quick EDA)
- **By Day of Week (`order_dow`)**: Sunday (**600,905**, **17.56%**) and Monday (**587,478**, **17.17%**) account for **34.73%** of weekly volume. Thursday is the lowest (**426,339**, **12.46%**).
- **By 4-Hour Block**: **86.28%** of all orders are placed between **08:00 and 19:59** (`08–11`: 29.50%, `12–15`: 32.67%, `16–19`: 24.11%). Late night (`00–03`) accounts for just **1.41%**.
- **Ordering Interval (`days_since_prior_order`, 3,214,874 repeat orders)**: Min **0.0**, P25 **4**, Median **7**, Mean **11.11**, P75 **15**, P90 **30**, Max **30.0** (**11.49%** hit the 30-day right-censoring cap).

---

## 3. Product Catalog Distribution

- **Department Breadth**: The catalog skews heavily toward long-tail packaged goods by **SKU count** — `personal care` (**6,563** SKUs, 13.21%), `snacks` (**6,264**, 12.61%), `pantry` (**5,371**, 10.81%), `beverages` (**4,365**, 8.78%), and `frozen` (**4,007**, 8.06%) make up **53.47%** of all SKUs. By contrast, `produce` holds only **1,684** SKUs (**3.39%**) — setting up a compelling SKU-breadth vs. sales-volume comparison on Day 5.
- **Aisle Breadth (134 aisles)**: Min **12**, P25 **179.75**, Median **305.5**, Mean **370.81**, P75 **497.5**, P90 **778.5**, Max **1,258**.
  - Largest aisle by SKU count is the placeholder **`missing`** aisle (**1,258** SKUs, 2.53%), followed by `candy chocolate` (**1,246**, 2.51%) and `ice cream ice` (**1,091**, 2.20%).
  - Smallest aisles are `bulk dried fruits vegetables` (**12**) and `bulk grains rice dried goods` (**26**).
- **11 SKUs not ordered in `prior`**: Concentrated in `missing` (3), `beverages` (2), `household` (2), `snacks` (1), `pantry` (1), `dairy eggs` (1), and `breakfast` (1).

---

## 4. Basket Size, Reorder Mix & Sparsity

### Basket Size (`prior` vs. `train`)
| Split | Orders | Min | P25 | Median | Mean | StdDev | P75 | P90 | P95 | P99 | Max |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `prior` | 3,214,874 | 1 | 5 | 8 | 10.09 | 7.53 | 14 | 20 | 25 | 35 | 145 |
| `train` | 131,209 | 1 | 5 | 9 | 10.55 | 7.93 | 14 | 21 | 26 | 37 | 80 |

- In `prior`, **57.41%** of orders contain 2–10 items, while large stock-up orders (**21+ items**) represent just **9.43%** of orders yet carry **25.33%** of all line items.

### First-Time vs. Reordered Line Items
- **`prior`**: **19,126,536** reordered (**58.97%**) vs. **13,307,953** first-time (**41.03%**).
- **`train`**: **828,824** reordered (**59.86%**) vs. **555,793** first-time (**40.14%**).

### Demand Skew & Customer Breadth (`prior`)
- **Orders per SKU**: Min **0**, P25 **17**, Median **60**, Mean **652.76** (10.9× the median!), P75 **260**, P90 **1,021**, P99 **9,930.17**, Max **472,565**.
- **Distinct SKUs per Customer**: Min **1**, P25 **25**, Median **48**, Mean **64.54**, P75 **86**, P90 **139**, Max **726** (mean total line items per customer: **157.29**).

---

## 5. Query Tuning Note (PostgreSQL 17)
During validation on 32.4M `order_products_prior` rows under constrained RAM, two queries were optimized to avoid large in-memory `TupleSort` allocations:
- `01_dataset_overview_kpis.sql`: replaced `COUNT(DISTINCT product_id)` with `GROUP BY product_id` subqueries so PostgreSQL can leverage `HashAggregate` / index scans.
- `04_basket_and_dataset_statistics.sql`: deduplicated `(user_id, product_id)` in a CTE before counting distinct products per customer.
