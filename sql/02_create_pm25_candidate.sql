-- Primary PM2.5 candidate cohort, 2020-2025.
-- The AQS annual summary files have a `Year` column (no `Date Local`), so filter on Year directly.
-- Replace YOUR_PROJECT and YOUR_DATASET.
CREATE OR REPLACE TABLE `YOUR_PROJECT.YOUR_DATASET.pm25_primary_candidate_2020_2025` AS
SELECT *
FROM `YOUR_PROJECT.YOUR_DATASET.combined_raw_2020_2026`
WHERE `Parameter Code` = 88101
  AND `Sample Duration` = '24 HOUR'
  AND `Metric Used` = 'Daily Mean'
  AND `Pollutant Standard` = 'PM25 24-hour 2024'
  AND `Event Type` IN ('No Events', 'Events Included')
  AND `Year` BETWEEN 2020 AND 2025;
-- If `Year` was loaded as STRING, use SAFE_CAST(`Year` AS INT64) BETWEEN 2020 AND 2025.
