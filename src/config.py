from pathlib import Path

BASE_DIR = Path(__file__).resolve().parents[1]

DATA_DIR = BASE_DIR / "data" / "parquet"
DB_DIR = BASE_DIR / "db"
DB_PATH = DB_DIR / "playground.duckdb"

SQL_DIR = BASE_DIR / "sql"
VIEWS_DIR = SQL_DIR / "views"
