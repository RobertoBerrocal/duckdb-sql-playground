import sys
import duckdb
from src.config import DB_PATH

def main():
    if len(sys.argv) < 2:
        print(
            "Usage:\n"
            "  python -m src.run_sql \"SELECT * FROM clean.fact_order_table LIMIT 5\""
        )
        return

    sql = sys.argv[1]

    con = duckdb.connect(DB_PATH)
    df = con.execute(sql).fetchdf()
    print(df)
    con.close()

if __name__ == "__main__":
    main()
