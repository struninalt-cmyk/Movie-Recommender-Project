"""Look up a movie's genres and average rating.

Usage:
    python find_movie.py "toy story"
"""

import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).parent


def main():
    if len(sys.argv) != 2:
        raise SystemExit('Usage: python find_movie.py "toy story"')
    if not (ROOT / "movies.db").exists():
        raise SystemExit("No database yet. Run: python load_movielens.py")

    conn = sqlite3.connect(ROOT / "movies.db")
    query = (ROOT / "sql" / "day1_check.sql").read_text(encoding="utf-8")
    rows = conn.execute(query, {"title": sys.argv[1]}).fetchall()
    conn.close()

    if not rows:
        print("No matching movies.")
    for title, year, genres, avg_rating, num_ratings in rows:
        print(f"{title} ({year or 'year unknown'})")
        print(f"  {genres or 'no genres listed'}")
        print(f"  {avg_rating} from {num_ratings} ratings" if num_ratings else "  no ratings")


if __name__ == "__main__":
    main()
