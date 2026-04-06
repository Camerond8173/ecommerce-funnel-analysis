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
),

sessionized AS (
  SELECT *,
    user_id || '_' || session_number AS session_id
  FROM session_numbered
)

SELECT
  session_id,
  MIN(event_time) AS session_start,
  MAX(event_time) AS session_end,
  COUNT(*) AS event_count,
  MAX(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS has_view,
  MAX(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS has_cart,
  MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS has_purchase,
  SUM(CASE WHEN event_type = 'purchase' THEN price ELSE 0 END) AS session_revenue
FROM sessionized
GROUP BY session_id
LIMIT 100;