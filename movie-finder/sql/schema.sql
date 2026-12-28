-- Movie Finder database schema (SQLite)

CREATE TABLE movies (
    movie_id INTEGER PRIMARY KEY,       -- MovieLens movieId
    title    TEXT NOT NULL,             -- title without the year
    year     INTEGER,                   -- NULL when MovieLens has no year
    imdb_id  TEXT,                      -- e.g. 'tt0114709'; used later to match plots
    tmdb_id  INTEGER
);

CREATE TABLE genres (
    genre_id INTEGER PRIMARY KEY,
    name     TEXT NOT NULL UNIQUE
);

-- A movie has many genres and a genre has many movies, so the pairs get a table.
CREATE TABLE movie_genres (
    movie_id INTEGER NOT NULL REFERENCES movies(movie_id),
    genre_id INTEGER NOT NULL REFERENCES genres(genre_id),
    PRIMARY KEY (movie_id, genre_id)
);

-- MovieLens users are anonymous. People who sign up in the app get a username.
CREATE TABLE users (
    user_id  INTEGER PRIMARY KEY,
    username TEXT UNIQUE,
    source   TEXT NOT NULL CHECK (source IN ('movielens', 'app'))
);

CREATE TABLE ratings (
    user_id  INTEGER NOT NULL REFERENCES users(user_id),
    movie_id INTEGER NOT NULL REFERENCES movies(movie_id),
    rating   REAL    NOT NULL CHECK (rating BETWEEN 0.5 AND 5.0),
    rated_at INTEGER NOT NULL,          -- Unix timestamp, in seconds
    PRIMARY KEY (user_id, movie_id)     -- one rating per user per movie
);

-- Empty for now; filled before Day 6.
CREATE TABLE plots (
    movie_id INTEGER PRIMARY KEY REFERENCES movies(movie_id),
    summary  TEXT NOT NULL,
    source   TEXT NOT NULL              -- where the text came from, for attribution
);

-- The primary key already makes lookups by user fast. This does the same by movie.
CREATE INDEX idx_ratings_movie ON ratings(movie_id);
CREATE INDEX idx_movie_genres_genre ON movie_genres(genre_id);
