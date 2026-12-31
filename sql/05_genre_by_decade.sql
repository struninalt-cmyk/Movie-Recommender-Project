SELECT g.name,
       m.year / 10 * 10 AS decade,
       COUNT(*) AS num_movies
FROM movies m
JOIN movie_genres mg ON mg.movie_id = m.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
WHERE m.year IS NOT NULL
GROUP BY g.name, decade
ORDER BY g.name, decade

