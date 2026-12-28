"""Load the MovieLens CSV files into a SQLite database.

Usage:
    python load_movielens.py              # first run
    python load_movielens.py --rebuild    # delete the database and start over
"""

import argparse
import csv
import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).parent
SCHEMA = ROOT / "sql" / "schema.sql"
YEAR_PATTERN = re.compile(r"^(.*)\((\d{4})\)\s*$")


def split_title(raw):
    """'Toy Story (1995)' -> ('Toy Story', 1995). The year is None if missing."""
    match = YEAR_PATTERN.match(raw)
    if match:
        return match.group(1).strip(), int(match.group(2))
    return raw.strip(), None


def read_csv(path):
    with open(path, newline="", encoding="utf-8") as f:
        yield from csv.DictReader(f)


def load_movies(conn, data_dir):
    links = {row["movieId"]: row for row in read_csv(data_dir / "links.csv")}
    genre_ids = {}

    for row in read_csv(data_dir / "movies.csv"):
        movie_id = int(row["movieId"])
        title, year = split_title(row["title"])
        link = links.get(row["movieId"], {})
        imdb_id = f"tt{link['imdbId']}" if link.get("imdbId") else None
        tmdb_id = int(link["tmdbId"]) if link.get("tmdbId") else None
        conn.execute(
            "INSERT INTO movies VALUES (?, ?, ?, ?, ?)",
            (movie_id, title, year, imdb_id, tmdb_id),
        )

        if row["genres"] == "(no genres listed)":
            continue
        for name in row["genres"].split("|"):
            if name not in genre_ids:
                cursor = conn.execute("INSERT INTO genres (name) VALUES (?)", (name,))
                genre_ids[name] = cursor.lastrowid
            conn.execute(
                "INSERT INTO movie_genres VALUES (?, ?)", (movie_id, genre_ids[name])
            )


def load_ratings(conn, data_dir):
    path = data_dir / "ratings.csv"

    user_ids = {int(row["userId"]) for row in read_csv(path)}
    conn.executemany(
        "INSERT INTO users (user_id, source) VALUES (?, 'movielens')",
        ((user_id,) for user_id in sorted(user_ids)),
    )

    conn.executemany(
        "INSERT INTO ratings VALUES (?, ?, ?, ?)",
        (
            (int(r["userId"]), int(r["movieId"]), float(r["rating"]), int(r["timestamp"]))
            for r in read_csv(path)
        ),
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--data", type=Path, default=ROOT / "data" / "ml-latest-small")
    parser.add_argument("--db", type=Path, default=ROOT / "movies.db")
    parser.add_argument("--rebuild", action="store_true", help="delete the old database first")
    args = parser.parse_args()

    for name in ("movies.csv", "links.csv", "ratings.csv"):
        if not (args.data / name).exists():
            raise SystemExit(f"Missing {args.data / name}. See the README for the download step.")

    if args.db.exists():
        if not args.rebuild:
            raise SystemExit(f"{args.db} already exists. Use --rebuild to replace it.")
        args.db.unlink()

    conn = sqlite3.connect(args.db)
    conn.execute("PRAGMA foreign_keys = ON")  # SQLite leaves this off by default
    try:
        conn.executescript(SCHEMA.read_text(encoding="utf-8"))
        with conn:  # one transaction: everything loads, or nothing does
            load_movies(conn, args.data)
            load_ratings(conn, args.data)
        for table in ("movies", "genres", "movie_genres", "users", "ratings"):
            count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
            print(f"{table:<13}{count:>10,}")
    except Exception:
        conn.close()
        args.db.unlink()  # don't leave a half-built database behind
        raise
    conn.close()


if __name__ == "__main__":
    main()
