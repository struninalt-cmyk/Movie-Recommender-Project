WITH movie_stats AS (
    SELECT m.movie_id,
           m.title,
           ROUND(AVG(r.rating), 2) AS avg_rating,
           COUNT(*) AS num_ratings
    FROM ratings r
    JOIN movies m ON m.movie_id = r.movie_id
    GROUP BY m.movie_id
    HAVING COUNT(*) >= 50
),
ranked AS (

    SELECT g.name AS genre,
           ms.title,
           ms.avg_rating,
           ms.num_ratings,
           RANK() OVER (PARTITION BY g.genre_id ORDER BY ms.avg_rating DESC, ms.num_ratings DESC) AS genre_rank
    FROM movie_stats ms
    JOIN movie_genres mg ON mg.movie_id = ms.movie_id
    JOIN genres g ON g.genre_id = mg.genre_id
)

SELECT *
FROM ranked r
WHERE genre_rank <= 3
ORDER BY r.genre, r.genre_rank;