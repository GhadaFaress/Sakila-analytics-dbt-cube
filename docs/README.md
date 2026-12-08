# Sakila Analytics Platform

An end-to-end analytics project on the Sakila DVD rental database: a **dbt** pipeline cleans the raw data into a star schema, **Power BI** dashboards report on it, and **Cube Core** exposes it as a permissioned semantic layer that an AI agent and Power BI query without ever touching the database.

## Architecture

```mermaid
flowchart LR
    A[Raw Sakila<br/>MySQL] --> B[dbt pipeline<br/>silver, intermediate, gold]
    B --> C[analytics schema<br/>facts, dimensions, marts]
    C --> D[Power BI dashboards<br/>direct]
    C --> E[Cube Core<br/>4 views + access rules]
    E -- REST API, user's token --> F[Agent client]
    E -- SQL API, persona login --> G[Power BI via Cube]
```

Only Cube holds database credentials. The agent client and Power BI-through-Cube reach data only through Cube's views, so the permission rules always apply.

## Repository layout

```
dbt_sakila/      dbt project: sources, silver, intermediate, gold
cube_sakila/
  model/cubes/   one private cube per table
  model/views/   four public views with access policies
  cube.js        maps tokens and SQL logins to groups
  docker-compose.yml
  tests/         pytest: Cube numbers and permissions
  agent_client.py
  sql_api_check.py
```

## Stack

MySQL 8 · dbt · Cube Core (Docker) · Python (pytest, requests, PyJWT, psycopg2) · Power BI

## 1. Pipeline (dbt)

The pipeline reads the raw `sakila` schema and builds into a separate `analytics` schema. The raw tables are never changed.

| Layer | Models | Job |
| --- | --- | --- |
| Silver | customers, addresses, films, film categories, inventory, stores, staff, payments, rentals | Cleaning only: select, rename, cast, trim |
| Intermediate | `int_payments_corrected` | Applies the payment correction |
| Gold dimensions | `dim_store`, `dim_film`, `dim_customer`, `dim_staff`, `dim_inventory`, `dim_date` | Business names, Unknown rows, generated calendar |
| Gold facts | `fct_rentals`, `fct_payments` | One row per rental and per payment |
| Gold marts | `mart_customer_loyalty`, `mart_inventory_efficiency`, `mart_daily_revenue_by_store` | Pre-calculated tables for dashboards |

**Business rules**
- Payments on rentals from 14 Feb 2006 that were never returned are capped at the film's rental rate (the data stops that day, so no late fee could exist yet). `original_amount` keeps the raw value.
- The store is always the store that owns the DVD copy.
- `return_status` and `late_days` are calculated once in `fct_rentals`; a late day is $1.

**Reliability:** `dbt build` stops at a failing model and skips everything downstream; tests fail the run on empty tables or negative amounts; gold tables are fully rebuilt, so reruns give the same totals.

## 2. Cube model

| View | Dashboard | Answers |
| --- | --- | --- |
| `sales_analytics` | Business Performance | Revenue by store, category, customer, date |
| `rental_analytics` | Late Fee Income | Rentals, late rate, late fees |
| `customer_loyalty` | Customer Loyalty | Segments, top 20%, late returns |
| `inventory_efficiency` | Inventory Efficiency | Rentals and revenue per copy, demand level |

All cubes are `public: false`; only the views can be queried. Ratios (late rate, rentals per copy) are built as sum-then-divide, so they stay correct under any filter.

## 3. Permissions

| View | admin | store_manager (store 1) | analyst |
| --- | --- | --- | --- |
| `sales_analytics` | all | only their store | all, no `email` |
| `rental_analytics` | all | only their store | all |
| `inventory_efficiency` | all | only their store | all |
| `customer_loyalty` | all | only their home-store customers | all, no `email` |

How it works: the user's token (REST) or SQL login carries a role and store → `cube.js` turns the role into a Cube group → each view's `access_policy` hides columns (`member_level`) or filters rows (`row_level`) for that group.

## Running it

**Prerequisites:** MySQL 8 with the Sakila sample database, Python 3.11+, Docker, dbt with the MySQL adapter.

**Pipeline**
```bash
cd dbt_sakila
dbt build
```

**Cube**
```bash
cd cube_sakila
cp .env.example .env          # fill in your values
docker compose up -d
```
Cube needs a read-only MySQL user:
```sql
CREATE USER 'cube_ro'@'%' IDENTIFIED BY '<password>';
GRANT SELECT ON analytics.* TO 'cube_ro'@'%';
```
REST API on port 4000, SQL API (PostgreSQL protocol) on port 15432. Set `CUBEJS_DEV_MODE=true` only when you want the playground; in dev mode private cubes can be queried.

**Tests**
```bash
pip install pytest requests PyJWT python-dotenv pymysql psycopg2-binary
pytest tests -v
```
21 tests: 6 check Cube's numbers against direct SQL, 15 check permissions (including no token, an expired token and a store manager requesting store 2).

**Agent client**
```bash
python agent_client.py
```
Asks the same questions as all three personas and prints what each one gets, including the blocked requests.

**Power BI through Cube:** PostgreSQL connector, server `localhost:15432`, DirectQuery, user `admin`, `manager1` or `analyst`.

## Findings

- Cube's dev mode allows private cubes to be queried; security must be tested with dev mode off.
- Production mode needs a cache; `CUBEJS_CACHE_AND_QUEUE_DRIVER=memory` works for a single container.
- MySQL returns 0/1 for boolean expressions, which the SQL API could not map for Power BI; flags are modelled as Yes/No text.
- Power BI through Cube works and enforces the rules; the existing dashboards still read the marts directly.

## Before production

- Replace demo personas and shared secrets with the company login (identity provider tokens, directory lookup for SQL logins).
- Run Cube Store, keep secrets in a secret manager.
- Make the facts incremental, handling rows that change after loading (return dates, payment correction).
- Schedule the pipeline in an orchestrator such as Airflow, and move to streaming (CDC into Kafka) where fresher data is needed.

## Data note

Sakila is generated sample data. Rentals come in week-long blocks with gaps, the data ends on 14 Feb 2006, and customer geography is fictional, so the findings describe the dataset, not a real business.
