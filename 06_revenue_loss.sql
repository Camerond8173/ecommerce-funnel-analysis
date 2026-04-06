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
),

session_values AS (
  SELECT
    session_id,
    MAX(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS has_cart,
    MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS has_purchase,
    SUM(CASE WHEN event_type = 'cart' THEN price ELSE 0 END) AS cart_value,
    SUM(CASE WHEN event_type = 'purchase' THEN price ELSE 0 END) AS purchase_value
  FROM sessionized
  GROUP BY session_id
)

SELECT
  COUNT(*) AS total_sessions,
  SUM(CASE WHEN has_cart = 1 AND has_purchase = 0 THEN 1 ELSE 0 END) AS abandoned_cart_sessions,
  SUM(CASE WHEN has_cart = 1 AND has_purchase = 0 THEN cart_value ELSE 0 END) AS estimated_abandoned_revenue,
  SUM(purchase_value) AS actual_revenue
FROM session_values;