# Day 2 Data Quality & Import Report — Instacart Market Basket Analysis

**Execution Date**: `2026-12-21`  
**Database Engine**: PostgreSQL 17.12  
**Schema**: `instacart` inside `instacart_db`  
**Total Rows Imported & Audited**: **37,290,032**

---

## 1. Row Count Reconciliation

All 6 source CSV files were imported using `sql/02_data_import_cleaning/01_import_csv_data.sql` (`\copy`, UTF-8, header enabled). Exact counts were verified against line counts measured directly from each CSV file (excluding header row):

| Table | Source CSV | Expected Rows | Actual Rows | Diff | Status |
| :--- | :--- | ---: | ---: | ---: | :---: |
| `instacart.departments` | `departments.csv` | 21 | 21 | 0 | **PASS** |
| `instacart.aisles` | `aisles.csv` | 134 | 134 | 0 | **PASS** |
| `instacart.products` | `products.csv` | 49,688 | 49,688 | 0 | **PASS** |
| `instacart.order_products_train` | `order_products__train.csv` | 1,384,617 | 1,384,617 | 0 | **PASS** |
| `instacart.orders` | `orders.csv` | 3,421,083 | 3,421,083 | 0 | **PASS** |
| `instacart.order_products_prior` | `order_products__prior.csv` | 32,434,489 | 32,434,489 | 0 | **PASS** |
| **Total** | — | **37,290,032** | **37,290,032** | **0** | **PASS** |

### Order Partition Distribution (`orders.eval_set`)

| `eval_set` | Order Count | Share (%) | Line Items Present |
| :--- | ---: | ---: | :--- |
| `prior` | 3,214,874 | 93.97% | Yes (`order_products_prior`: 32,434,489 rows) |
| `train` | 131,209 | 3.84% | Yes (`order_products_train`: 1,384,617 rows) |
| `test` | 75,000 | 2.19% | No (unlabeled Kaggle holdout set) |

---

## 2. NULL & Whitespace Audit

| Table | NULLs Found | Blank / Whitespace Strings | Leading/Trailing Spaces |
| :--- | :--- | ---: | ---: |
| `aisles` | 0 | 0 | 0 |
| `departments` | 0 | 0 | 0 |
| `products` | 0 (incl. FK columns) | 0 | 0 |
| `orders` | **206,209** in `days_since_prior_order` only (6.03%) | 0 | — |
| `order_products_prior` | 0 | — | — |
| `order_products_train` | 0 | — | — |

- **Interpretation of `days_since_prior_order` NULLs**: **100%** of the 206,209 NULL values occur strictly on each customer's first order (`order_number = 1`):
  - `first_order_with_non_null_days` = **0**
  - `repeat_order_with_null_days` = **0**
- **Decision**: Retain genuine `NULL` values (do **not** impute with `0`), because `0` represents a valid same-day repeat order.

---

## 3. Duplicate Record Audit

| Check | Duplicate Groups | Finding |
| :--- | ---: | :--- |
| All 6 Primary Keys (incl. composite PKs) | 0 | Clean |
| Natural key `orders(user_id, order_number)` | 0 | Clean |
| Case-insensitive `aisles.aisle` | 0 | Clean |
| Case-insensitive `departments.department` | 0 | Clean |
| Case-insensitive `products.product_name` | **99** groups (**100** extra rows, **199** SKUs total) | Casing variants (e.g., `BLUEBERRIES` vs `Blueberries`; `Green Tea with Ginseng and Honey` has 3 distinct `product_id`s: `2038`, `5456`, `19814`) |

- **Decision**: **Do not merge or delete** duplicate-name `product_id` rows because they carry distinct PKs referenced by historical line items. Flag them via `is_case_duplicate_name` in `instacart.v_products_qa` and expose `normalized_product_name = LOWER(btrim(product_name))` for name-level analyses when needed.

---

## 4. Referential Integrity, Sequence Continuity & Domain Checks

| Audit Check | Violations | Result |
| :--- | ---: | :---: |
| Foreign key orphans (all 6 FK relationships) | 0 | **PASS** |
| `eval_set` cross-table alignment (`prior` / `train`) | 0 | **PASS** |
| Empty `prior` or `train` orders (0 line items) | 0 | **PASS** |
| Overlapping `order_id`s between `prior` and `train` | 0 | **PASS** |
| `days_since_prior_order` non-integer decimals | 0 | **PASS** |
| `order_number` sequence gaps per `user_id` | 0 | **PASS** |
| `add_to_cart_order` sequence gaps per `order_id` | 0 | **PASS** |
| `reordered = 1` on customer's first order (`order_number = 1`) | 0 | **PASS** |
| Aisles / departments with 0 products | 0 | **PASS** |

### Observed Domain Boundaries
- `orders.order_number`: `1` to `100` (capped at 100 in Kaggle dataset)
- `orders.order_dow`: `0` to `6`
- `orders.order_hour_of_day`: `0` to `23`
- `orders.days_since_prior_order`: `0.0` to `30.0` (**369,323** orders sit exactly at `30.0`, indicating right-censoring for "30+ days")
- `order_products_prior.add_to_cart_order`: `1` to `145` (max prior basket = 145 items)
- `order_products_train.add_to_cart_order`: `1` to `80` (max train basket = 80 items)
- `reordered`: strictly `0` or `1`

---

## 5. Additional Data Quality Findings & Cleaning Decisions

| Finding | Count | Cleaning / Modeling Decision |
| :--- | :--- | :--- |
| Placeholder category `missing` (`department_id = 21`, `aisle_id = 100`) | **1,258** SKUs | Keep in raw tables for full order reconciliation; flag with `is_placeholder_category = TRUE` in `instacart.v_products_qa` so Days 5 & 8 can report both all-catalog and labeled-category views. |
| Placeholder category `other` (`department_id = 2`, `aisle_id = 6`) | **548** SKUs | Same as above (combined **1,806** placeholder SKUs). |
| Products never ordered in `prior` | **11** SKUs | Retain in catalog; note denominator differences when computing product purchase rates. |
| Products never ordered in `prior` **or** `train` | **3** SKUs (`3630` Protein Granola Apple Crisp, `7045` Unpeeled Apricot Halves in Heavy Syrup, `46625` Single Barrel Kentucky Straight Bourbon Whiskey) | Retain for catalog completeness; verify zero-sales reporting with `LEFT JOIN` on Day 5. |
| `days_since_prior_order` right-censored at `30.0` days | **369,323** orders | Keep `NUMERIC(5,1)` in base table; explicitly caveat the 30-day cap when interpreting ordering intervals in Day 6. |

### QA View Summary (`instacart.v_products_qa`)
- Total catalog products: **49,688**
- Flagged `is_case_duplicate_name`: **199** SKUs (99 groups)
- Flagged `is_placeholder_category`: **1,806** SKUs (`missing`: 1,258; `other`: 548)
- Unflagged clean products: **47,689** SKUs (6 SKUs carry both flags)

---

## 6. Bulk-Load Performance Note

For the local PostgreSQL 17.12 validation run, temporarily dropping and re-adding the PK/FK constraints on `order_products_prior` and `order_products_train` around `\copy`, followed by `03_create_indexes.sql` (`ANALYZE`), loaded and fully validated all **37.29M** rows in ~3 minutes total:
- Import (`01_import_csv_data.sql`): ~51 s
- Re-add & validate `order_products_prior` PK + 2 FKs: ~33 s
- Re-add & validate `order_products_train` PK + 2 FKs: ~4 s
- Create 7 secondary indexes + `ANALYZE` (`03_create_indexes.sql`): ~21 s
- Full validation suite (`02`, `03`, `04`): ~64 s
