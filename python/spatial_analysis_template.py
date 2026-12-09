"""Spatial analysis starter template. Validate projection/distance method before use."""
from pathlib import Path
import pandas as pd
import numpy as np

INPUT = Path("data/pm25_site_6yr_summary.csv")
OUT = Path("outputs")
OUT.mkdir(exist_ok=True)

df = pd.read_csv(INPUT)
required = {"State Code","County Code","Site Num","Latitude","Longitude","six_year_average_pm25"}
missing = required - set(df.columns)
if missing:
    raise ValueError(f"Missing columns: {sorted(missing)}")

df["site_key"] = (df["State Code"].astype(str) + "|" +
                  df["County Code"].astype(str) + "|" +
                  df["Site Num"].astype(str))
if df.site_key.duplicated().any():
    raise ValueError("Duplicate physical site keys.")
df = df.dropna(subset=["Latitude","Longitude","six_year_average_pm25"]).copy()
if not df.Latitude.between(-90,90).all() or not df.Longitude.between(-180,180).all():
    raise ValueError("Invalid coordinates.")

import geopandas as gpd
from libpysal.weights import DistanceBand
from esda.moran import Moran, Moran_Local
from statsmodels.stats.multitest import multipletests

gdf = gpd.GeoDataFrame(df, geometry=gpd.points_from_xy(df.Longitude, df.Latitude), crs="EPSG:4326")
# IMPORTANT: This projection is illustrative only. For a nationwide analysis
# spanning Alaska, Hawaii, and CONUS, use a documented geodesic distance method
# or appropriate regional strategy and reconcile with the original validated run.
projected = gdf.to_crs("EPSG:5070")
coords = np.column_stack([projected.geometry.x, projected.geometry.y])
w_all = DistanceBand(coords, threshold=300_000, binary=True, silence_warnings=True)
connected = [i for i, ns in w_all.neighbors.items() if len(ns) > 0]
isolated = [i for i, ns in w_all.neighbors.items() if len(ns) == 0]
w = w_all.subset(connected)
w.transform = "R"
y = projected.iloc[connected]["six_year_average_pm25"].to_numpy()

mi = Moran(y, w, permutations=9999)
print("Connected:", len(connected), "Isolated:", len(isolated))
print("Moran I:", mi.I, "Expected:", mi.EI, "Z:", mi.z_norm, "p:", mi.p_sim)

local = Moran_Local(y, w, permutations=9999)
qmap = {1:"High-High", 2:"Low-High", 3:"Low-Low", 4:"High-Low"}
out = projected.iloc[connected][["site_key","State Code","County Code","Site Num",
                                  "Latitude","Longitude","six_year_average_pm25"]].copy()
out["local_morans_i"] = local.Is
out["p_value"] = local.p_sim
out["quadrant"] = pd.Series(local.q, index=out.index).map(qmap)
out["p_value_fdr"] = multipletests(out.p_value, alpha=.05, method="fdr_bh")[1]
out["significant"] = out.p_value_fdr <= .05
out["final_cluster"] = np.where(out.significant, out.quadrant, "Not Significant")
out.to_csv(OUT / "lisa_results_recomputed.csv", index=False)
projected.iloc[isolated].drop(columns="geometry").to_csv(OUT / "isolated_sites.csv", index=False)
print(out.final_cluster.value_counts())
