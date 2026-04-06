WITH base AS (
    SELECT
        user_id,
        event_time,
        event_type,
        product_id,
        category_id,
        category_code,
        brand,
        price,
        user_session,
        LAG(event_time) OVER (
            PARTITION BY user_id
            ORDER BY event_time
        ) AS previous_event_time
    FROM events
),
session_flags AS (
    SELECT *,
        CASE
            WHEN previous_event_time IS NULL THEN 1
            WHEN (strftime('%s', event_time) - strftime('%s', previous_event_time)) / 60 > 30 THEN 1
            ELSE 0
        END AS new_session_flag
    FROM base
),
session_numbered AS (
    SELECT *,
        SUM(new_session_flag) OVER (
            PARTITION BY user_id
            ORDER BY event_time
        ) AS session_number
    FROM session_flags
),
final_sessions AS (
    SELECT *,
        user_id || '_' || session_number AS derived_session_id
    FROM session_numbered
)

SELECT
    derived_session_id,
    COUNT(*) AS events_in_session
FROM final_sessions
GROUP BY derived_session_id
ORDER BY events_in_session DESC
LIMIT 20;