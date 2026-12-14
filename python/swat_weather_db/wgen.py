"""SWAT WGEN (weather generator) statistics, a line-by-line port of the Access queries.

Each statistic reproduces one query of WeatherDatabase.accdb v0.18.03 (see
access/src/queries.sql); the query name is given in the comment. Conventions kept
from the original:
- missing values (-99) are excluded, every variable separately;
- a wet day has PCP > 0;
- standard deviations are sample standard deviations (Access StDev, n - 1);
- PR_W1 = (days wet after a dry day) / (dry days) and PR_W2 = (days wet after a wet
  day) / (wet days), where both counts are over days whose previous day is also on
  record, and the denominators count the current day (qryWGEN_Aux_07/08);
- RAINHHMX = mean over years of (monthly maximum daily rain) / 3, RAIN_YRS = 10;
- DEWPT holds the mean relative humidity (fraction), which SWAT accepts in its place;
- a weather table with no records at all gives zeros for its statistics (the
  qryNoDataFix workaround of v0.17.12).
"""
from pathlib import Path

import numpy as np
import pandas as pd

from .database import MISSING

STATS = ("TMPMX", "TMPMN", "TMPSTDMX", "TMPSTDMN", "PCPMM", "PCPSTD", "PCPSKW",
         "PR_W1_", "PR_W2_", "PCPD", "RAINHHMX", "SOLARAV", "DEWPT", "WNDAV")
RAIN_YRS = 10
COLUMNS = ["STATION", "WLATITUDE", "WLONGITUDE", "WELEV", "RAIN_YRS"] + \
          [f"{s}{m}" for s in STATS for m in range(1, 13)]


def _monthly(df, col, how):
    d = df[df[col] != MISSING]
    g = d.groupby(["Station", d["Date"].dt.month])[col]
    return g.mean() if how == "mean" else g.std(ddof=1)


def _precip(pcp):
    """PCPMM, PCPSTD, PCPSKW, PR_W1, PR_W2, PCPD, RAINHHMX by (Station, month)."""
    d = pcp[pcp["PCP"] != MISSING].copy()                       # qryWGEN_Aux_01_PCP
    d["Year"], d["Month"] = d["Date"].dt.year, d["Date"].dt.month
    d["wet"] = d["PCP"] > 0
    ym = d.groupby(["Station", "Year", "Month"]).agg(           # qryWGEN_Aux_03_GroupYearPCP
        TotalPCP=("PCP", "sum"), MaxPCP=("PCP", "max"), PCPD=("wet", "sum"))
    by_m = ym.groupby(level=["Station", "Month"])
    out = pd.DataFrame({
        "PCPMM": by_m["TotalPCP"].mean(),                       # qryWGEN_05_PCPMM
        "PCPD": by_m["PCPD"].mean(),                            # qryWGEN_10_PCPD
        "RAINHHMX": (ym["MaxPCP"] / 3).groupby(level=["Station", "Month"]).mean(),  # qryWGEN_11
    })
    g = d.groupby(["Station", "Month"])["PCP"]                  # qryWGEN_Aux_04_GroupMonthPCP
    out["PCPDM"], out["PCPSTD"] = g.mean(), g.std(ddof=1)       # qryWGEN_06_PCPSTD
    dev = d["PCP"] - d.join(out["PCPDM"], on=["Station", "Month"])["PCPDM"]  # Aux_05
    agg = pd.DataFrame({"Station": d["Station"], "Month": d["Month"], "dev3": dev ** 3})
    gs = agg.groupby(["Station", "Month"])["dev3"]
    n = gs.count()
    out["PCPSKW"] = n * gs.sum() / ((n - 1) * (n - 2) * out["PCPSTD"] ** 3)  # Aux_06, qryWGEN_07
    prev = d[["Station", "Date", "wet"]].copy()                 # qryWGEN_Aux_02_PCP_day-1
    prev["Date"] = prev["Date"] + pd.Timedelta(days=1)
    pair = d.merge(prev, on=["Station", "Date"], suffixes=("", "_y"))  # qryWGEN_Aux_07 (inner join)
    pair["wd"] = pair["wet"] & ~pair["wet_y"]
    pair["ww"] = pair["wet"] & pair["wet_y"]
    s = pair.groupby(["Station", "Month"])[["wet", "wd", "ww"]].sum()
    s["dry"] = pair.groupby(["Station", "Month"]).size() - s["wet"]
    out["PR_W1_"] = np.where(s["dry"] == 0, 0.0, s["wd"] / s["dry"].replace(0, np.nan))  # Aux_08
    out["PR_W2_"] = np.where(s["wet"] == 0, 0.0, s["ww"] / s["wet"].replace(0, np.nan))
    return out.drop(columns="PCPDM")


def compute_wgen(db, verbose=False):
    """WGEN table (one row per station, SWAT2012 userwgn columns) from a WeatherDatabase."""
    st = db.stations().set_index("Station Code")
    parts = {}
    empty = {v: db.count(v) == 0 for v in ("HMD", "PCP", "SLR", "TMP", "WND")}
    if not empty["TMP"]:
        tmp = db.weather("TMP")
        parts["TMPMX"] = _monthly(tmp, "TMPmax", "mean")         # qryWGEN_01
        parts["TMPMN"] = _monthly(tmp, "TMPmin", "mean")         # qryWGEN_02
        parts["TMPSTDMX"] = _monthly(tmp, "TMPmax", "std")       # qryWGEN_03
        parts["TMPSTDMN"] = _monthly(tmp, "TMPmin", "std")       # qryWGEN_04
    if not empty["PCP"]:
        p = _precip(db.weather("PCP"))
        for c in p.columns:
            parts[c] = p[c]
    if not empty["SLR"]:
        parts["SOLARAV"] = _monthly(db.weather("SLR"), "SLR", "mean")   # qryWGEN_12
    if not empty["HMD"]:
        parts["DEWPT"] = _monthly(db.weather("HMD"), "HMD", "mean")     # qryWGEN_13
    if not empty["WND"]:
        parts["WNDAV"] = _monthly(db.weather("WND"), "WND", "mean")     # qryWGEN_14
    out = pd.DataFrame(index=st.index)
    out["STATION"] = st["Station Name"]
    out["WLATITUDE"], out["WLONGITUDE"], out["WELEV"] = st["Latitude"], st["Longitude"], st["Elevation"]
    out["RAIN_YRS"] = RAIN_YRS
    zero_vars = {"TMP": STATS[:4], "PCP": STATS[4:11], "SLR": ("SOLARAV",),
                 "HMD": ("DEWPT",), "WND": ("WNDAV",)}
    zeros = {s for v, ss in zero_vars.items() if empty[v] for s in ss}
    cols = {}
    for s in STATS:
        for m in range(1, 13):
            if s in zeros:
                cols[f"{s}{m}"] = pd.Series(0.0, index=out.index)
            else:
                ser = parts[s]
                ser = ser[ser.index.get_level_values(1) == m].droplevel(1)
                cols[f"{s}{m}"] = ser.reindex(out.index).astype(float)
    out = pd.concat([out, pd.DataFrame(cols, index=out.index)], axis=1)
    if verbose:
        miss = int(out[COLUMNS[5:]].isna().sum().sum())
        print(f"WGEN statistics for {len(out)} stations, {miss} missing values")
        for v in (k for k, e in empty.items() if e):
            print(f"Warning! Table {v} has no data. WGEN Statistics for this variable set to zero.")
    return out[COLUMNS].reset_index(drop=True)


def write_wgen(df, path):
    """Write the WGEN table as .csv, .txt (comma separated) or .xlsx."""
    path = Path(path)
    if path.suffix.lower() == ".xlsx":
        df.to_excel(path, index=False, sheet_name="WGEN")
    elif path.suffix.lower() in (".csv", ".txt"):
        df.to_csv(path, index=False, float_format="%.15g")
    else:
        raise ValueError("WGEN output must be .csv, .txt or .xlsx")
    return path
