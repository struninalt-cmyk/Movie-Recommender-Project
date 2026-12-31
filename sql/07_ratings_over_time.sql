WITH yearly AS (
    SELECT strftime('%Y', rated_at, 'unixepoch') AS year_,
        COUNT(*) AS num_ratings
    FROM ratings
    GROUP BY year_
)

SELECT year_,
    num_ratings,
    AVG(num_ratings) OVER (
        ORDER BY year_
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3yr
FROM yearly y
GROUP BY year_
ORDER BY year_;