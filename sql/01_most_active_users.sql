-- Question: Who are the most active users, and how much of the data is theirs?
-- Concepts: GROUP BY, aggregate functions, scalar subquery
-- Finding:  (The 10 most active users are under 2% of all users but gave about 16% of all ratings, so a few people have an outsized influence on the data.)

SELECT user_id,
       COUNT(*)              AS num_ratings,
       ROUND(AVG(rating), 2) AS avg_rating,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ratings), 2) AS pct_of_all_ratings
FROM ratings
GROUP BY user_id
ORDER BY num_ratings DESC
LIMIT 10;
