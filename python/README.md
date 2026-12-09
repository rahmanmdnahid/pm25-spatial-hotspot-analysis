# Python spatial analysis

`spatial_analysis_template.py` expects `data/pm25_site_6yr_summary.csv` with site identifiers, coordinates, and `six_year_average_pm25`.

Run:
```bash
pip install -r requirements.txt
python python/spatial_analysis_template.py
```

This is a starter template, not the exact original executed notebook. Projection choice materially affects distance calculations. EPSG:5070 is illustrative and is not suitable as an unquestioned nationwide distance solution for Alaska, Hawaii, and CONUS. Reconcile against the validated project results before publishing.
