WITH movie_avgs AS (
    Select movie_id,
        ROUND(AVG(rating), 2) AS avg_rating
    From ratings
    GROUP BY movie_id
)

Select user_id, 
    AVG(r.rating - ma.avg_rating) AS avg_below_avg,
    COUNT(*) AS num_ratings
From movie_avgs ma
JOIN ratings r ON r.movie_id = ma.movie_id
GROUP BY r.user_id
ORDER BY avg_below_avg
LIMIT 10;
