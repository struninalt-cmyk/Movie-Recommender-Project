"""Run a .sql file against the movie database and print the results.

Usage:
    python run_sql.py sql/01_most_active_users.sql
"""

import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MAX_ROWS = 40


def format_value(value):
    if value is None:
        return "NULL"
    if isinstance(value, float):
        return f"{value:.2f}"
    return str(value)


def print_table(headers, rows):
    table = [headers] + [[format_value(v) for v in row] for row in rows]
    widths = [max(len(row[i]) for row in table) for i in range(len(headers))]
    for i, row in enumerate(table):
        print("  ".join(cell.ljust(width) for cell, width in zip(row, widths)).rstrip())
        if i == 0:
            print("  ".join("-" * width for width in widths))


def main():
    if len(sys.argv) != 2:
        raise SystemExit("Usage: python run_sql.py sql/01_most_active_users.sql")
    sql_file = Path(sys.argv[1])
    if not sql_file.exists():
        raise SystemExit(f"Can't find {sql_file}. Are you in the project folder?")
    db = ROOT / "movies.db"
    if not db.exists():
        raise SystemExit("No database yet. Run: python load_movielens.py")

    # Some titles have characters a Windows terminal can't always show.
    sys.stdout.reconfigure(errors="replace")

    # Open read-only, so a mistake in a query can't change the data.
    conn = sqlite3.connect(f"{db.as_uri()}?mode=ro", uri=True)
    try:
        cursor = conn.execute(sql_file.read_text(encoding="utf-8"))
        if cursor.description is None:
            raise SystemExit("The file has no SELECT query to run.")
        headers = [column[0] for column in cursor.description]
        rows = cursor.fetchall()
    except sqlite3.Error as error:
        raise SystemExit(f"SQL error: {error}")
    finally:
        conn.close()

    print_table(headers, rows[:MAX_ROWS])
    if len(rows) > MAX_ROWS:
        print(f"... showing {MAX_ROWS} of {len(rows):,} rows")
    else:
        print(f"({len(rows)} rows)")


if __name__ == "__main__":
    main()
