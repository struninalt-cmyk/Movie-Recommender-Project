-- Question: What percentage of all ratings does each rating make?
-- Concepts: GROUP BY
-- Finding: Ratings of 4 and up make up ~47% of the total, while those below 2 make up only~ 14%, so users mostly rate movies they like.

SELECT rating,
        COUNT(*) AS num_ratings,
        ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ratings), 2) AS pct_of_all_ratings
FROM ratings
GROUP BY rating
ORDER BY rating 