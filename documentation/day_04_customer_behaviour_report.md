# Day 4 Customer Behaviour Analysis Report — Instacart Market Basket Analysis

**Execution Date**: `2026-12-25`  
**Database Engine**: PostgreSQL 17.12 (`instacart_db`, schema `instacart`)  
**SQL Scripts**: `sql/04_customer_analysis/01`–`04`

---

## 1. Customer Ordering Frequency & Pareto Concentration

Across all **206,209** customers:
- **Avg / Median orders per customer (all `eval_set`s)**: **16.59** / **10** (prior avg: **15.59**)
- **Avg / Median prior items per customer**: **157.29** / **83**
- **Mean of customer-level average order intervals**: **15.45** days *(note: higher than the order-weighted mean of 11.11 days because infrequent shoppers contribute fewer rows!)*
- **Overall prior reorder rate**: **58.97%**

### Top-Buyer Concentration
| Threshold | Customers | Orders Captured | Share of All Orders |
| :--- | ---: | ---: | ---: |
| **Top 1%** | 2,063 | 201,883 | **5.90%** |
| **Top 5%** | 10,311 | 731,804 | **21.39%** |
| **Top 10%** (Decile 1) | 20,621 | 1,183,855 | **34.60%** (36.20% of items) |
| **Top 20%** (Deciles 1–2) | 41,242 | 1,798,450 | **52.57%** (55.48% of items) |

- By contrast, the bottom 40% of customers (Deciles 7–10, 4–8 orders) generate just **13.42%** of total orders and **10.78%** of prior line items.

---

## 2. Five-Tier Customer Frequency Segmentation

| Segment | Customers | % Users | Orders | % Orders | % Prior Items | Avg Basket | Reorder % | Avg Interval | Avg Unique SKUs |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **1. Casual (4–9)** | 95,481 | 46.30% | 573,144 | 16.75% | 14.38% | 9.77 | 31.92% | 19.07 d | 33.26 |
| **2. Regular (10–19)** | 56,797 | 27.54% | 774,533 | 22.64% | 22.23% | 10.04 | 49.35% | 15.31 d | 64.30 |
| **3. Frequent (20–39)** | 35,151 | 17.05% | 960,413 | **28.07%** | **29.42%** | 10.31 | 62.55% | 10.82 d | 101.66 |
| **4. Loyal (40–59)** | 11,888 | 5.77% | 569,696 | 16.65% | 18.28% | **10.63** | 71.79% | 7.15 d | 140.69 |
| **5. Power Buyer (60–100)** | 6,892 | 3.34% | 543,297 | 15.88% | 15.70% | 9.49 | **75.75%** | **4.44 d** | **179.16** |

- **Key Pattern**: Reorder rate climbs steadily from **31.92%** (Casual) to **75.75%** (Power Buyer), while intervals shrink **4.3×** (from **19.07** to **4.44** days). Power Buyers have slightly smaller baskets (**9.49** items) than Loyal buyers (**10.63** items) because their rapid 4.4-day cycle drives frequent top-up trips.

### Behavioral Archetypes (Repeat Prior Orders, `order_number >= 2`)
| Archetype | Customers | % Users | Avg Repeat Orders | Avg Basket | Reorder % |
| :--- | ---: | ---: | ---: | ---: | ---: |
| **Explorer (<30% reordered)** | 42,827 | 20.77% | 4.68 | 8.38 | 20.68% |
| **Balanced (30–59.9%)** | 93,505 | **45.34%** | 10.82 | 9.59 | 48.15% |
| **Habit-Driven (60–79.9%)** | 55,359 | 26.85% | 23.69 | 10.53 | 70.39% |
| **Routine Loyal (80%+)** | 14,518 | 7.04% | **33.46** | **10.64** | **84.92%** |

- Routine Loyal customers place **7.1×** more repeat orders than Explorers and build **27%** larger baskets (**10.64** vs. **8.38** items).

---

## 3. Frequent Customers & 100-Order Cap Cohort

- **Top Volume Customer**: `user_id = 201268` (**100** orders, **3,725** prior items, **37.63** items/order, **87.92%** reordered, every **3.34** days, top department `dairy eggs`).
- **Large-Basket Outlier**: `user_id = 129928` (#2 overall with **3,638** prior items in just **65** orders — **56.84** items/order, top department `snacks` with 1,188 items), suggesting household bulk or office-pantry purchasing.
- **Top Departments Among Top 20 Buyers**: `dairy eggs` (7), `produce` (6), `snacks` (5), `beverages` (2).

### 100-Order Cap Cohort vs. Non-Capped Base
| Cohort | Users | % Users | % Orders | % Prior Items | Avg Basket | Reorder % | Avg Interval |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **100-Order Cap** | 1,374 | 0.67% | **4.02%** | 3.61% | 8.62 | **77.44%** | **2.85 d** |
| **Non-Capped (4–99)** | 204,835 | 99.33% | 95.98% | 96.39% | 10.15 | 58.28% | 15.53 d |

---

## 4. Ordering Intervals, Consistency & Weekend Shift

### Cadence Segments (User Mean `days_since_prior_order`, 30d Cap)
| Cadence Segment | Customers | % Users | Avg Total Orders | Avg Basket | Mean Interval | Avg StdDev |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| **Weekly or Faster (≤7d)** | 24,471 | 11.87% | **40.55** | 9.63 | 5.26 d | **3.58 d** |
| **Bi-Weekly (7.1–14d)** | 69,579 | **33.74%** | 20.35 | **10.45** | 10.58 d | 7.02 d |
| **Tri-Weekly (14.1–21d)** | 64,353 | 31.21% | 10.83 | 10.19 | 17.42 d | 9.27 d |
| **Monthly / Infrequent (>21d)** | 47,806 | 23.18% | 6.60 | 9.70 | 25.09 d | 6.20 d |

- **Interval Regularity**: **42.44%** of customers are very/moderately consistent (`stddev <= 7d`), averaging **20–23** orders. **40.95%** are variable (`7.1–10d`), and **16.61%** are highly irregular (`>10d`, averaging **9.31** orders).
- **Weekend-to-Weekday Habit Shift**:
  - Casual buyers place **33.03%** of orders on weekends (**31.25%** are *mostly-weekend* buyers).
  - Power Buyers place only **24.76%** on weekends (**4.05%** mostly weekend) — high-frequency shoppers shift from weekend stock-up trips to **weekday routine replenishment**.
