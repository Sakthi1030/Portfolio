-- One simulated group, one week. Works with SQL Server or a Fabric SQL endpoint.
-- Inputs are daily totals for the same group, in kilograms of fresh feed.
-- The roster is the reference list of expected dates. NULL means unknown.
WITH roster AS (
    SELECT 'A' AS herd, '2026-12-07' AS day_key, 200 AS cows
    UNION ALL SELECT 'A', '2026-12-08', 200
    UNION ALL SELECT 'A', '2026-12-09', 200
    UNION ALL SELECT 'A', '2026-12-10', 200
    UNION ALL SELECT 'A', '2026-12-11', 200
    UNION ALL SELECT 'A', '2026-12-12', 200
    UNION ALL SELECT 'A', '2026-12-13', 200
), feed AS (
    SELECT 'A' AS herd, '2026-12-07' AS day_key, 8200 AS kg
    UNION ALL SELECT 'A', '2026-12-08', 9400
    UNION ALL SELECT 'A', '2026-12-09', 8600
    UNION ALL SELECT 'A', '2026-12-10', 9800
    UNION ALL SELECT 'A', '2026-12-11', 9200
    UNION ALL SELECT 'A', '2026-12-12', 8800
    -- Sunday deliberately missing. Try adding a record here.
), daily_feed AS (
    -- Reject duplicate daily totals instead of double counting.
    SELECT herd, day_key,
           CASE WHEN COUNT(*) = 1 THEN MAX(kg) END AS kg
    FROM feed
    GROUP BY herd, day_key
), coverage AS (
    SELECT r.herd, COUNT(*) AS expected_days, COUNT(f.kg) AS matched_days,
           SUM(f.kg) AS recorded_kg, SUM(r.cows) AS all_cow_days,
           SUM(CASE WHEN f.kg IS NOT NULL THEN r.cows END) AS matched_cow_days
    FROM roster AS r
    LEFT JOIN daily_feed AS f
      ON f.herd = r.herd AND f.day_key = r.day_key
    GROUP BY r.herd
)
SELECT herd, expected_days, matched_days, recorded_kg,
       -- For comparison only. This treats the missing day as zero.
       ROUND(1.0 * recorded_kg / NULLIF(all_cow_days, 0), 1) AS misleading_kg,
       ROUND(1.0 * recorded_kg / NULLIF(matched_cow_days, 0), 1) AS matched_kg,
       CASE WHEN matched_days = 7 AND expected_days = 7
            THEN ROUND(1.0 * recorded_kg / NULLIF(all_cow_days, 0), 1)
       END AS weekly_kg
FROM coverage;
