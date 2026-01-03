# duckdb-sql-playground

A **local-first SQL playground** built with **DuckDB** to practice SQL on a realistic dataset.

This project lets you:

- Load Parquet files into DuckDB
- Define clean, typed views using versioned SQL files
- Run SQL queries from the terminal or a notebook
- Explore data using pandas, Polars, or pure SQL

No external database. No cloud setup. Just DuckDB.

---

## Project Structure

> Note: `data/parquet/` and `db/playground.duckdb` are intentionally gitignored.

```text
duckdb-sql-playground/
├── data/
│   ├── README.md
│   └── parquet/              # parquet files (gitignored)
├── db/
│   └── playground.duckdb     # generated DuckDB database (gitignored)
├── sql/
│   ├── 00_schemas.sql
│   ├── views/                # one SQL file per clean view
│   └── queries/              # Pure SQL Queries for metrics, KPIs, etc.
├── src/
│   ├── __init__.py
│   ├── config.py             # paths & configuration
│   ├── utils.py              # small helpers
│   ├── setup_db.py           # builds the DuckDB database
│   └── run_sql.py            # SQL playground (CLI)
├── notebooks/
│   └── 00_connect_and_explore.ipynb
├── requirements.txt
├── .gitignore
└── README.md
```


## Requirements

- Python 3.9+
- DuckDB
- pandas / polars (optional, for analysis)

Install dependencies:

    pip install -r requirements.txt

---

## Local Setup

### 1) Create and activate a virtual environment

    python3 -m venv .venv
    source .venv/bin/activate
    pip install -r requirements.txt

---

### 2) Add the dataset

Place your Parquet files under:

    data/parquet/

Expected files (example):

- `PRODUCT_MASTER.parquet`
- `STORE_MASTER.parquet`
- `USER_MASTER.parquet`
- `FACT_OPERATION_TABLE.fixed.parquet`
- `FACT_ORDER_TABLE.fixed.parquet`

These files are intentionally gitignored.

---

### 3) Build / rebuild the DuckDB database

From the project root:

    python -m src.setup_db

This script will:

- Create `db/playground.duckdb`
- Create schemas: `raw`, `clean`, `mart`
- Load raw tables from Parquet
- Create clean views from `sql/views/*.sql`

You can run this command as many times as you want (it is **idempotent**).

---

## SQL Playground (CLI)

Run SQL directly from the terminal:

    python -m src.run_sql "SHOW TABLES FROM clean"

Example:

    python -m src.run_sql "SELECT COUNT(*) FROM clean.fact_order_table"

This is useful for quick checks and pure SQL practice.

---

## Notebook Exploration

Open:

    notebooks/00_connect_and_explore.ipynb

Inside the notebook:

- A DuckDB connection is already defined
- Helper functions allow running:
  - SQL strings
  - SQL files (e.g. KPIs under `sql/metrics/`)

This notebook is intended for:

- SQL exploration
- Data analysis with pandas / polars
- Plots and experimentation

---

## Queries, metrics & KPIs (SQL-only)

Store important queries as pure SQL files under:

    sql/queries/

Example usage from the notebook:

    qf("../sql/queries/sample_query.sql")

This keeps business logic **versioned, readable, and reusable**.

---

## Docker (Optional)

This project can also be run fully inside Docker.

Docker will:

- Build the DuckDB database
- Create raw tables and clean views
- Start a notebook server inside the container

### Build and run

From the project root:

    docker compose up --build

After startup, the logs will show a URL similar to:

    http://127.0.0.1:8888

Use the following token when prompted:

    duckdb

### Running SQL inside Docker

You can execute SQL commands using the CLI inside the container:

    docker compose exec playground python -m src.run_sql "SHOW TABLES FROM clean"

Example:

    docker compose exec playground python -m src.run_sql "SELECT COUNT(*) FROM clean.fact_order_table"

The DuckDB database is persisted locally via a mounted volume (`db/`).

---

## Design Principles

- Raw tables are immutable
- Clean views handle typing and normalization
- SQL lives in `.sql` files, not embedded in Python
- DuckDB is the single source of truth
- The project is local-first and simple by design

---

## Roadmap

- [x] Local DuckDB playground
- [x] Clean view layer via SQL files
- [x] Notebook exploration
- [x] CLI SQL playground
- [x] Dockerized environment
- [ ] Analytics marts
- [ ] Query examples & SQL challenges

---

## Getting Started (TL;DR)

    python -m src.setup_db
    python -m src.run_sql "SHOW TABLES FROM clean"

Or using Docker:

    docker compose up --build

---

## License

MIT (or add your preferred license)