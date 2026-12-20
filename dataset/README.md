# Dataset Directory — Kaggle Instacart Market Basket Analysis

Raw CSV files are intentionally excluded from Git via `.gitignore` because `order_products__prior.csv` (~551 MB) and `orders.csv` (~104 MB) exceed GitHub's file-size limits.

## Source

- **Dataset**: Instacart Market Basket Analysis (Kaggle)
- **URL**: https://www.kaggle.com/datasets/yasserh/instacart-online-grocery-basket-analysis-dataset (original competition: https://www.kaggle.com/c/instacart-market-basket-analysis/data)

## Verified Local Files

The following 6 CSV files are present locally in `dataset/` and ready for **Day 2 (Data Import and Data Cleaning)**:

| File Name | Size (Bytes) | Approx. Size | Columns |
| :--- | ---: | ---: | :--- |
| `aisles.csv` | 2,603 | 2.5 KB | `aisle_id`, `aisle` |
| `departments.csv` | 270 | 0.3 KB | `department_id`, `department` |
| `products.csv` | 2,166,953 | 2.1 MB | `product_id`, `product_name`, `aisle_id`, `department_id` |
| `orders.csv` | 108,968,645 | 103.9 MB | `order_id`, `user_id`, `eval_set`, `order_number`, `order_dow`, `order_hour_of_day`, `days_since_prior_order` |
| `order_products__prior.csv` | 577,550,706 | 550.8 MB | `order_id`, `product_id`, `add_to_cart_order`, `reordered` |
| `order_products__train.csv` | 24,680,147 | 23.5 MB | `order_id`, `product_id`, `add_to_cart_order`, `reordered` |

> **Note on Row Counts**: Exact row counts and data quality profiles will be validated and documented on **Day 2** after importing the CSV files into PostgreSQL.

## Local Setup

Place all 6 CSV files directly inside this `dataset/` directory before running the Day 2 import scripts.

