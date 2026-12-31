-- Question: Which movies with at least 50 ratings have the highest average?
-- Concepts: JOIN, GROUP BY, HAVING
-- Finding:  Cool Hand Luke and Fight Club both average 4.27, but from 57 and 218 ratings. The average alone hides how much evidence is behind each score.


SELECT m.title,
       
       ROUND(AVG(r.rating), 2) AS avg_rating,
       
       COUNT(*) AS num_ratings
FROM ratings r
JOIN movies m ON m.movie_id = r.movie_id
GROUP BY m.movie_id
HAVING COUNT(*) >= 50
ORDER BY avg_rating DESC, num_ratings DESC
LIMIT 10;