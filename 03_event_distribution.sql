SELECT
    event_type,
    COUNT(*) AS total_events,
    COUNT(*) * 1.0 / (SELECT COUNT(*) FROM events) AS pct
FROM events
GROUP BY event_type
ORDER BY total_events DESC;