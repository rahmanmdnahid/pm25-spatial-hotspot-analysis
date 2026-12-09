-- One row per physical site present in all six years. Includes Latitude/Longitude,
-- which python/spatial_analysis_template.py requires.
CREATE OR REPLACE TABLE `YOUR_PROJECT.YOUR_DATASET.pm25_site_6yr_summary` AS
SELECT
  `State Code`, `County Code`, `Site Num`,
  ANY_VALUE(Latitude)  AS Latitude,
  ANY_VALUE(Longitude) AS Longitude,
  COUNT(DISTINCT Year) AS years_present,
  AVG(site_average_pm25)        AS six_year_average_pm25,
  STDDEV_POP(site_average_pm25) AS annual_std_deviation,
  MIN(site_average_pm25)        AS minimum_annual_pm25,
  MAX(site_average_pm25)        AS maximum_annual_pm25
FROM `YOUR_PROJECT.YOUR_DATASET.pm25_site_level_2020_2025`
GROUP BY `State Code`, `County Code`, `Site Num`
HAVING COUNT(DISTINCT Year) = 6;
