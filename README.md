# duckdb-sql-playground

A **local-first SQL playground** built with **DuckDB** to practice SQL using a realistic e-commerce dataset.

This project is designed to cover **intermediate to advanced SQL use cases**, including data modeling, aggregation logic, and analytical queries — all without relying on external databases or cloud services.

No external database. No cloud setup. Just DuckDB.

---

## Dataset

This project uses a public e-commerce dataset available on Kaggle.

**Source:**
    TODO: add the original Kaggle dataset URL.

The dataset contains:

- Order-level and SKU-level transactional data
- Store and product master data
- Time-based fields suitable for temporal analysis
- Realistic cardinalities for practicing joins and aggregations

Raw Parquet files are intentionally gitignored and must be downloaded manually.

---

## What can you practice with this project

This dataset and setup allow you to practice **a wide range of SQL topics**, from intermediate to advanced:

- Multi-table joins with different granularities
- Aggregations and groupings across multiple dimensions
- Common Table Expressions (CTEs)
- Deduplication and pre-aggregation strategies
- Window functions (RANK, DENSE_RANK, LAG, running totals)
- Share-of-total and contribution analysis
- Time-based analysis (monthly trends, MoM, YoY)
- Conditional aggregations with CASE statements
- SQL-first analytics workflows using DuckDB

---

## Project Structure

    duckdb-sql-playground/
    ├── data/
    │   └── parquet/              # parquet files (gitignored)
    ├── db/
    │   └── playground.duckdb     # generated DuckDB database (gitignored)
    ├── sql/
    │   ├── 00_schemas.sql
    │   ├── views/                # clean, typed views
    │   └── queries/              # advanced SQL queries / KPIs
    ├── src/
    │   ├── setup_db.py           # builds the DuckDB database
    │   └── run_sql.py            # SQL playground (CLI)
    ├── notebooks/
    │   └── 00_connect_and_explore.ipynb
    └── requirements.txt

---

## Local Setup

    python3 -m venv .venv
    source .venv/bin/activate
    pip install -r requirements.txt
    python -m src.setup_db

This command:

- creates the DuckDB database
- loads raw tables from Parquet
- creates clean views from SQL files

---

## SQL Playground

Run SQL directly from the terminal:

    python -m src.run_sql "SHOW TABLES FROM clean"

Run a `.sql` file:

    python -m src.run_sql --file sql/queries/orders_queries.sql --read-only

Return machine-readable output:

    python -m src.run_sql "SELECT COUNT(*) AS orders FROM clean.fact_order_table" --format json --read-only

Or explore interactively using the notebook:

    notebooks/00_connect_and_explore.ipynb

---

## Docker (optional)

Docker support is optional and intended for a fully reproducible environment.

### Run

    docker compose up --build

Then open:

    http://localhost:8888

Token (from docker-compose.yml):

    duckdb

### Run the CLI inside the container

    docker compose exec playground python -m src.run_sql "SHOW TABLES FROM clean"

    docker compose exec playground python -m src.run_sql "SELECT COUNT(*) FROM clean.fact_order_table"

---

## Design Principles

- Raw tables are immutable
- Clean views handle typing and normalization
- SQL logic lives in `.sql` files, not embedded in Python
- DuckDB is the single source of truth
- The project is intentionally local-first and simple

---

## Roadmap

- [x] Local DuckDB setup
- [x] Clean view layer
- [x] Advanced SQL exploration
- [x] Window functions and ranking logic
- [x] Dockerized environment

---

## License

MIT
