# Ecommerce Funnel Analysis (SQL + Python)

## Business Problem
An ecommerce company wants to understand where users drop off in the funnel, how sessions behave, and how much revenue is lost due to abandonment.

## Dataset
Kaggle ecommerce events dataset (~20M rows)
Fields include:
- event_time
- event_type (view, cart, purchase)
- user_id
- product_id
- price

## Tools Used
- SQL (SQLite)
- Python (data loading)
- DB Browser for SQLite
- VS Code

## What I Built
- Loaded raw event data into SQLite using Python
- Created event-level schema
- Built sessionization logic using time gaps (30-minute rule)
- Created session-level funnel table
- Measured session depth and behavior
- Estimated revenue loss from abandoned carts

## SQL Techniques
- CTEs
- LAG() window function
- SUM() OVER (window functions)
- CASE WHEN logic
- Aggregations and grouping
- Timestamp calculations

## Key Findings
- Only a small percentage of sessions convert to purchase
- Large drop-off between cart and purchase
- Significant revenue is lost from abandoned carts
- Session behavior varies widely (short vs deep sessions)

## Business Recommendations
- Improve checkout flow to reduce cart abandonment
- Retarget users with abandoned carts
- Optimize product pages to increase cart rate
- Reduce friction in late-stage funnel

## How to Run
1. Run `scripts/load_db.py` to load data into SQLite
2. Execute SQL files in `sql/` folder