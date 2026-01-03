from pathlib import Path

def read_sql_file(path: Path) -> str:
    return path.read_text(encoding="utf-8")
