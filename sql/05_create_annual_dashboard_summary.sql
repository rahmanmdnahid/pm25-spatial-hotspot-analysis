-- Annual metrics across physical-site annual averages. Median is approximate (APPROX_QUANTILES);
-- std_dev is the population standard deviation.
CREATE OR REPLACE TABLE `YOUR_PROJECT.YOUR_DATASET.pm25_annual_dashboard_summary` AS
SELECT
  Year,
  COUNT(*) AS monitoring_sites,
  AVG(site_average_pm25) AS average_pm25,
  APPROX_QUANTILES(site_average_pm25, 100)[OFFSET(50)] AS median_pm25,
  STDDEV_POP(site_average_pm25) AS std_dev,
  MIN(site_average_pm25) AS min_pm25,
  MAX(site_average_pm25) AS max_pm25,
  AVG(observation_percent) AS observation_coverage
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_site_level_2020_2025`
GROUP BY Year
ORDER BY Year;
