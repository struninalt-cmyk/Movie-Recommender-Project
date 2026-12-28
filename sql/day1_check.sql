-- Day 1 "done when": any movie with its genres and average rating.
--
-- Ratings are averaged in a CTE first. Joining movies to genres AND ratings
-- directly would repeat every rating once per genre and inflate num_ratings.

WITH rating_stats AS (
    SELECT movie_id,
           ROUND(AVG(rating), 2) AS avg_rating,
           COUNT(*)              AS num_ratings
    FROM ratings
    GROUP BY movie_id
)
SELECT m.title,
       m.year,
       GROUP_CONCAT(g.name, ', ') AS genres,
       rs.avg_rating,
       rs.num_ratings
FROM movies m
LEFT JOIN rating_stats rs ON rs.movie_id = m.movie_id
LEFT JOIN movie_genres mg ON mg.movie_id = m.movie_id
LEFT JOIN genres g        ON g.genre_id  = mg.genre_id
WHERE m.title LIKE '%' || :title || '%'
GROUP BY m.movie_id
ORDER BY rs.num_ratings DESC
LIMIT 10;
