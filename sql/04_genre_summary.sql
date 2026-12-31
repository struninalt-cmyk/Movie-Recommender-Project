--Question: How many ratings does each genre have and what average rating does it hold for its movies
--Concepts: JOIN, GROUP BY, ORDER BY
SELECT g.name,
       COUNT(*) AS num_ratings,
       ROUND(AVG(r.rating), 2) AS avg_rating
FROM ratings r
JOIN movie_genres mg ON r.movie_id = mg.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
GROUP BY g.genre_id
ORDER BY avg_rating DESC