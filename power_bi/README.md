# Power BI report

The Power BI report for this project is complete for the 2020–2025 analysis. The `.pbix` file is not included in this repository; screenshots of every page are in [`../figure/`](../figure/).

## Pages

| Page | Screenshot |
|---|---|
| Executive overview | `figure/09_powerbi_executive_overview.png` |
| Annual trends | `figure/10_powerbi_annual_trend_dashboard.png` |
| State comparison | `figure/11_powerbi_state_comparison_dashboard.png` |
| Spatial hotspot analysis (LISA map) | `figure/12_powerbi_lisa_cluster_map.png` |

## Summary tables imported

- `pm25_annual_dashboard_summary`
- `pm25_state_year_dashboard_summary` and `pm25_state_year_dashboard_summary_named`
- `pm25_site_6yr_summary`
- `pm25_lisa_spatial_dashboard`

Only these compact summary tables are loaded, not the raw EPA data.

## Site Key and relationship

`Site Key` is created in the site summary and LISA tables and used for a one-to-one, single-direction relationship. Validate uniqueness before creating the relationship.

```dax
Site Key =
COMBINEVALUES(
    "|",
    FORMAT([State Code], "0"),
    FORMAT([County Code], "0"),
    FORMAT([Site Num], "0")
)
```

## Measures

```dax
Overall Average PM25 = AVERAGE(pm25_site_6yr_summary[six_year_average_pm25])
Total Monitoring Sites = COUNTROWS(pm25_site_6yr_summary)
Highest Annual Average = MAX(pm25_annual_dashboard_summary[average_pm25])
Lowest Annual Average = MIN(pm25_annual_dashboard_summary[average_pm25])
```

## Notes

- The cluster map and donut show the 333 connected sites tested for LISA; the three isolated sites are not part of that test.
- State averages are equal-site averages, not population- or area-weighted; some states have very few sites.
