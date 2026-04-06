WITH base AS (
  SELECT
    user_id,
    event_time,
    event_type,
    price,

    LAG(event_time) OVER (
      PARTITION BY user_id ORDER BY event_time
    ) AS prev_time

  FROM events
),

session_flag AS (
  SELECT *,
    CASE
      WHEN prev_time IS NULL THEN 1
      WHEN (strftime('%s', event_time) - strftime('%s', prev_time)) / 60 > 30 THEN 1
      ELSE 0
    END AS new_session
  FROM base
),

session_numbered AS (
  SELECT *,
    SUM(new_session) OVER (
      PARTITION BY user_id ORDER BY event_time
    ) AS session_number
  FROM session_flag
)

SELECT *,
  user_id || '_' || session_number AS session_id
FROM session_numbered
LIMIT 100;