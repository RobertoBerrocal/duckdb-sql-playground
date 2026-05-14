import argparse
import sys

import duckdb

from src.config import DB_PATH


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run SQL against the local DuckDB playground.")
    parser.add_argument("query", nargs="?", help="SQL query to run.")
    parser.add_argument("-f", "--file", help="Path to a .sql file to execute.")
    parser.add_argument(
        "--format",
        choices=("table", "csv", "json"),
        default="table",
        help="Output format for result sets.",
    )
    parser.add_argument(
        "--read-only",
        action="store_true",
        help="Open the DuckDB database in read-only mode.",
    )
    args = parser.parse_args(argv)

    if bool(args.query) == bool(args.file):
        parser.error("Provide exactly one SQL query or --file path.")

    return args


def read_sql(args: argparse.Namespace) -> str:
    if args.file:
        with open(args.file, encoding="utf-8") as file:
            return file.read()

    return args.query


def print_result(df, output_format: str) -> None:
    if output_format == "csv":
        print(df.to_csv(index=False), end="")
    elif output_format == "json":
        print(df.to_json(orient="records", indent=2))
    else:
        print(df)


def main():
    args = parse_args(sys.argv[1:])

    if not DB_PATH.exists():
        raise FileNotFoundError(
            f"Missing DuckDB database: {DB_PATH}. Run `python -m src.setup_db` first."
        )

    sql = read_sql(args)

    con = duckdb.connect(DB_PATH, read_only=args.read_only)
    try:
        result = con.execute(sql)
        if result.description is not None:
            print_result(result.fetchdf(), args.format)
    finally:
        con.close()


if __name__ == "__main__":
    main()
