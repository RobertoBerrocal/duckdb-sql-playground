import sys

import duckdb

from src.config import DATA_DIR, DB_PATH, SQL_DIR, VIEWS_DIR
from src.utils import read_sql_file

PARQUET_FILES = {
    "product_master": "PRODUCT_MASTER.parquet",
    "store_master": "STORE_MASTER.parquet",
    "user_master": "USER_MASTER.parquet",
    "fact_operation_table": "FACT_OPERATION_TABLE.fixed.parquet",
    "fact_order_table": "FACT_ORDER_TABLE.fixed.parquet",
}

def main():
    DB_PATH.parent.mkdir(exist_ok=True)
    con = None

    try:
        con = duckdb.connect(DB_PATH)
    except duckdb.IOException:
        print(
            "\nDuckDB database is locked.\n"
            "Close any open notebooks or Python sessions using the database\n"
            "and try running this command again.\n"
        )
        sys.exit(1)

    try:
        con.execute("PRAGMA threads=4")
        con.execute("PRAGMA memory_limit='2GB'")
        con.execute("BEGIN TRANSACTION")

        # 1) Schemas
        con.execute(read_sql_file(SQL_DIR / "00_schemas.sql"))

        # 2) Raw tables
        for table, filename in PARQUET_FILES.items():
            parquet_path = DATA_DIR / filename
            if not parquet_path.exists():
                raise FileNotFoundError(f"Missing parquet file: {parquet_path}")

            con.execute(f"DROP TABLE IF EXISTS raw.{table}")
            con.execute(f"""
                CREATE TABLE raw.{table} AS
                SELECT * FROM read_parquet('{parquet_path.as_posix()}');
            """)

        print("Raw tables created")

        # 3) Clean views
        view_files = sorted(VIEWS_DIR.glob("*.sql"))
        for view in view_files:
            con.execute(read_sql_file(view))

        con.execute("COMMIT")
        print("Clean views created")
        print(con.execute("SHOW TABLES FROM clean").fetchdf())
    except Exception:
        con.execute("ROLLBACK")
        raise
    finally:
        if con is not None:
            con.close()


if __name__ == "__main__":
    main()
