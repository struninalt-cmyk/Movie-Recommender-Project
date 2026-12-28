# Movie Finder

A movie recommender that learns from a user's ratings and handles brand-new
movies by understanding their plot summaries.

**Status:** in progress. The SQLite database and loader work.

## Setup

Needs Python 3.9 or newer. No other packages yet.

1. Download [ml-latest-small.zip](https://files.grouplens.org/datasets/movielens/ml-latest-small.zip)
   and unzip it so the files are in `data/ml-latest-small/`.
2. Build the database:

   ```
   python load_movielens.py
   ```

3. Look up a movie:

   ```
   python find_movie.py "toy story"
   ```

## Roadmap

- [x] SQLite schema and data loader
- [ ] SQL analysis
- [ ] Popularity baseline and evaluation (Hit@10, MRR)
- [ ] PyTorch recommender
- [ ] Plot embeddings for movies with no ratings
- [ ] FastAPI app and Docker

## Data

Ratings come from [MovieLens](https://grouplens.org/datasets/movielens/):
F. Maxwell Harper and Joseph A. Konstan. 2015. The MovieLens Datasets: History
and Context. ACM Transactions on Interactive Intelligent Systems 5, 4, Article 19.
