-- State/jurisdiction x year: average of physical-site annual averages (equal weight per site).
CREATE OR REPLACE TABLE `YOUR_PROJECT.YOUR_DATASET.pm25_state_year_dashboard_summary` AS
SELECT
  Year,
  `State Code` AS state_code,
  COUNT(*) AS monitoring_sites,
  AVG(site_average_pm25) AS average_pm25
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_site_level_2020_2025`
GROUP BY Year, state_code
ORDER BY Year, state_code;
