# Day 5 Product Performance Analysis Report — Instacart Market Basket Analysis

**Execution Date**: `2026-12-25`  
**Database Engine**: PostgreSQL 17.12 (`instacart_db`, schema `instacart`)  
**SQL Scripts**: `sql/05_product_analysis/01`–`04` (prior orders: 3,214,874 orders / 32,434,489 line items)

---

## 1. Most & Least Purchased Products

### Top 10 Most Purchased Products
| Rank | Product ID | Product Name | Department | Prior Orders | % of Prior Orders | Reorder % | Avg Cart Pos |
| :---: | ---: | :--- | :--- | ---: | ---: | ---: | ---: |
| 1 | 24852 | Banana | produce | 472,565 | 14.70% | 84.35% | 4.89 |
| 2 | 13176 | Bag of Organic Bananas | produce | 379,450 | 11.80% | 83.26% | 5.10 |
| 3 | 21137 | Organic Strawberries | produce | 264,683 | 8.23% | 77.77% | 7.25 |
| 4 | 21903 | Organic Baby Spinach | produce | 241,921 | 7.53% | 77.25% | 7.43 |
| 5 | 47209 | Organic Hass Avocado | produce | 213,584 | 6.64% | 79.66% | 6.78 |
| 6 | 47766 | Organic Avocado | produce | 176,815 | 5.50% | 75.81% | 6.44 |
| 7 | 47626 | Large Lemon | produce | 152,657 | 4.75% | 69.60% | 7.95 |
| 8 | 16797 | Strawberries | produce | 142,951 | 4.45% | 69.82% | 7.12 |
| 9 | 26209 | Limes | produce | 140,627 | 4.37% | 68.10% | 8.58 |
| 10 | 27845 | Organic Whole Milk | dairy eggs | 137,905 | 4.29% | 83.04% | 5.43 |

- **23 of the top 25** products are in `produce`; only `Organic Whole Milk` (#10) and `Organic Half & Half` (#25, 76,360 orders) represent `dairy eggs`.
- **16 of the top 25** SKUs are **Organic** items.

### Long-Tail & Zero-Order Catalog Summary
- **Zero-order SKUs in `prior`**: **11** (including 3 never ordered in `prior` or `train` — see Day 2).
- **≤5 orders**: **3,182** SKUs | **≤10 orders**: **8,006** SKUs | **≤50 orders**: **23,216** SKUs (**46.72%** of the catalog).

---

## 2. Department & Aisle Performance (SKU Breadth vs. Velocity)

| Department | SKUs | % SKUs | Items Sold | % Volume | Orders / SKU | Reorder % | Placeholder |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | :---: |
| **produce** | 1,684 | 3.39% | 9,479,291 | **29.23%** | **5,629.0** | 64.99% | No |
| **dairy eggs** | 3,449 | 6.94% | 5,414,016 | **16.69%** | 1,569.7 | **67.00%** | No |
| **snacks** | 6,264 | 12.61% | 2,887,550 | 8.90% | 461.0 | 57.42% | No |
| **beverages** | 4,365 | 8.78% | 2,690,129 | 8.29% | 616.3 | 65.35% | No |
| **frozen** | 4,007 | 8.06% | 2,236,432 | 6.90% | 558.1 | 54.19% | No |
| **pantry** | 5,371 | 10.81% | 1,875,577 | 5.78% | 349.2 | 34.67% | No |
| **personal care** | **6,563** | **13.21%** | 447,123 | 1.38% | **68.1** | **32.11%** | No |
| `missing` *(flagged)* | 1,258 | 2.53% | 69,145 | 0.21% | 55.0 | 39.58% | Yes |
| `other` *(flagged)* | 548 | 1.10% | 36,291 | 0.11% | 66.2 | 40.80% | Yes |

- **Velocity Contrast**: `produce` generates **82.6×** more orders per SKU than `personal care` (**5,629.0** vs. **68.1**). Together, `produce` + `dairy eggs` hold just **10.33%** of catalog SKUs yet drive **45.92%** of all items sold.
- **Top 3 Aisles**: `fresh fruits` (**11.23%**, **9,534.5 orders/SKU**), `fresh vegetables` (**10.54%**), and `packaged vegetables fruits` (**5.44%**) — combined **27.21%** of total volume. `milk` has the highest reorder rate among top-20 aisles (**78.14%**).

---

## 3. ABC / Pareto Product Concentration

| Concentration Tier | SKUs | Volume Captured | % of Total Volume |
| :--- | ---: | ---: | ---: |
| **Top 1% SKUs** | 497 | 13,881,668 | **42.80%** |
| **Top 5% SKUs** | 2,485 | 22,656,165 | **69.85%** |
| **Top 10% SKUs** | 4,969 | 26,413,680 | **81.44%** |
| **Top 20% SKUs** | 9,938 | 29,507,456 | **90.98%** |
| **Top 50% SKUs** | 24,844 | 31,902,341 | **98.36%** |

### Popularity Volume Tiers
- **Blockbuster (10,001+ orders)**: **492** SKUs (**0.99%**) → **42.65%** of volume, **67.25%** reorder rate.
- **High (1,001–10,000)**: **4,561** SKUs (**9.18%**) → **39.05%** of volume, **56.18%** reorder rate.
- **Niche / Tail (1–50)**: **23,205** SKUs (**46.70%**) → just **1.37%** of volume, **31.37%** reorder rate.

---

## 4. Reorder Loyalty Extremes & Department Leaders

- **Highest Reorder Rates (≥1,000 prior orders)**: **16 of the top 20** are **`milk` / dairy** SKUs, led by `Half And Half Ultra Pasteurized` (**86.17%**), `Whole Organic Omega 3 Milk` (**86.02%**), and `Organic Lactose Free Whole Milk` (**85.90%**). All top 20 enter the basket early (`avg_cart_position` **2.88–6.95**).
- **Lowest Reorder Rates (≥1,000 prior orders)**: **15 of 15** are slow-depleting **`pantry` spices, seasonings & baking ingredients**, led by `Organic Ground Nutmeg` (**3.51%**), `Cumin Seed` (**5.45%**), and `Ground Ginger` (**5.91%**), added late in the basket (`avg_cart_position` **9.16–10.96**).
- **Department Leaders (`ROW_NUMBER()` top 3 per labeled department)**: Full 57-row breakdown computed in `04_product_reorders_and_dept_leaders.sql` (e.g., `beverages`: `Sparkling Water Grapefruit` 75,886; `deli`: `Original Hummus` 71,314; `bakery`: `100% Whole Wheat Bread` 60,816; `frozen`: `Blueberries` 55,946).
- **Catalog Quality Observation**: `meat seafood` #1 (`Boneless Skinless Chicken Breasts`, 50,281) and #3 (`Boneless Skinless Chicken Breast`, 22,590) are near-identical singular/plural SKU titles — a useful merchandising/taxonomy review item.
