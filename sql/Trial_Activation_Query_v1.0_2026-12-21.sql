-- Trial_Activation_Query v1.0 | 2026-12-21
-- Target data extension: Trial_Activation_Entry | Data action: Update
-- Finds trial users with 5+ feature uses in the last 14 days, opted in, and not already in the target.
SELECT
    u.user_id AS user_id,
    u.full_name AS full_name,
    u.email AS email,
    u.primary_use_case AS primary_use_case,
    GETDATE() AS log_date,
    COUNT(e.usage_id) AS feature_events_14d
FROM User_Register u
INNER JOIN Usage_Register e ON u.user_id = e.user_id
LEFT JOIN Trial_Activation_Entry t ON u.user_id = t.user_id
WHERE e.usage_date >= DATEADD(day, -14, GETDATE())
  AND u.email_consent = 'Yes'
  AND t.user_id IS NULL
GROUP BY u.user_id, u.full_name, u.email, u.primary_use_case
HAVING COUNT(e.usage_id) >= 5
