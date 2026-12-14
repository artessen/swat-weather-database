"""SWAT+ writers: observed weather files and weather generator (WGN) statistics.

Formats follow the SWAT+ input documentation and, where it is silent, the SWAT+
source (swat-model/swatplus: cli_pmeas.f90, cli_wgnread.f90, cli_initwgn.f90) and
the SWAT+ Editor import code (swat-model/swatplus-editor: import_weather.py):

- Observed files, one per station and variable (<name>.pcp, .tmp, .slr, .hmd, .wnd):
  line 1 a title, line 2 the header 'nbyr tstep lat lon elev', line 3 those values
  (nbyr = last year - first year + 1, tstep = 0 for daily), then 'year jday value'
  ('year jday max min' for temperature). SWAT+ stores each line by year and Julian day
  and leaves days that are not in the file at 0, so gaps are filled with -99 here.
  Entry files pcp.cli ... wnd.cli: title, 'filename', file names sorted
  case-insensitively, as the Editor writes them.
- weather-sta.cli: one weather station per database station, linking its WGN and
  observed files ('sim' where a variable is not observed). Needed only when the
  SWAT+ text inputs are edited without the Editor.
- WGN statistics: the SWAT2012 WGEN statistics under the SWAT+ names, as the
  Editor's one-CSV or two-CSV import layouts or as weather-wgn.cli. pcp_ave is the
  mean monthly total (mm), as SWAT+ uses it (pcpmean = pcpmm / pcpd in
  cli_initwgn.f90). dew_ave holds relative humidity (fraction): SWAT+ reads it as
  relative humidity when all 12 values lie in [0, 1], as dew point otherwise.
"""
import re
from datetime import datetime
from pathlib import Path

import numpy as np
import pandas as pd

from . import __version__
from .database import MISSING, VARIABLES

EXT = {"PCP": "pcp", "TMP": "tmp", "SLR": "slr", "HMD": "hmd", "WND": "wnd"}
DESC = {"PCP": "Precipitation", "TMP": "Temperature", "SLR": "Solar radiation",
        "HMD": "Relative humidity", "WND": "Wind speed"}
WGN_NAMES = {"TMPMX": "tmp_max_ave", "TMPMN": "tmp_min_ave", "TMPSTDMX": "tmp_max_sd",
             "TMPSTDMN": "tmp_min_sd", "PCPMM": "pcp_ave", "PCPSTD": "pcp_sd",
             "PCPSKW": "pcp_skew", "PR_W1_": "wet_dry", "PR_W2_": "wet_wet",
             "PCPD": "pcp_days", "RAINHHMX": "pcp_hhr", "SOLARAV": "slr_ave",
             "DEWPT": "dew_ave", "WNDAV": "wnd_ave"}


def _stamp():
    return f"written by SWAT Weather Database {__version__} on {datetime.now():%Y-%m-%d %H:%M}"


def safe_name(name):
    """SWAT+ reads names as whitespace-separated words: keep letters, digits, _ and ."""
    return re.sub(r"[^A-Za-z0-9_.]", "_", str(name).strip())


def fill_daily(df, cols):
    """One station's records on a continuous daily index, gaps set to -99."""
    d = df.set_index("Date")[cols].sort_index()
    full = pd.date_range(d.index.min(), d.index.max(), freq="D")
    return d.reindex(full).fillna(MISSING)


def write_observed(db, variable, out_dir, verbose=False):
    """SWAT+ observed files and <var>.cli for one variable. Returns (folder, files)."""
    v = variable.upper()
    folder = Path(out_dir)
    folder.mkdir(parents=True, exist_ok=True)
    data = db.weather(v)
    st = db.stations()
    st = st[st["Station Code"].isin(set(data["Station"]))]
    if st.empty:
        raise ValueError(f"No {v} record found. Please review your Stations and {v} database.")
    cols = ["TMPmax", "TMPmin"] if v == "TMP" else [v]
    names = []
    for _, s in st.iterrows():
        d = fill_daily(data[data["Station"] == s["Station Code"]], cols)
        fname = f"{safe_name(s['Station Name'])}.{EXT[v]}"
        names.append(fname)
        nbyr = d.index[-1].year - d.index[0].year + 1
        lines = [f"{fname}: {DESC[v]} data - {_stamp()}",
                 f"{'nbyr':>4}{'tstep':>10}{'lat':>10}{'lon':>10}{'elev':>10}",
                 f"{nbyr:>4}{0:>10}{s['Latitude']:>10.3f}{s['Longitude']:>10.3f}{s['Elevation']:>10.3f}"]
        yr, jd = d.index.year, d.index.dayofyear
        if v == "TMP":
            lines += [f"{y}{j:>5}{a:>11.5f}{b:>12.5f}" for y, j, a, b in zip(yr, jd, d["TMPmax"], d["TMPmin"])]
        else:
            lines += [f"{y}{j:>5}{a:>11.5f}" for y, j, a in zip(yr, jd, d[v])]
        (folder / fname).write_text("\n".join(lines) + "\n")
    names = sorted(names, key=str.lower)
    (folder / f"{EXT[v]}.cli").write_text(
        f"{EXT[v]}.cli: {DESC[v]} file names - {_stamp()}\nfilename\n" + "\n".join(names) + "\n")
    if verbose:
        print(f"{EXT[v]}.cli and {len(names)} {EXT[v]} files written to {folder}")
    return folder, names


def write_stations_cli(db, out_dir, wgn=True):
    """weather-sta.cli linking each station to its WGN and observed files."""
    folder = Path(out_dir)
    st = db.stations()
    have = {v: set(db.weather(v)["Station"]) if db.count(v) else set() for v in VARIABLES}
    w = [27] * 9
    head = ["name", "wgn", "pcp", "tmp", "slr", "hmd", "wnd", "wnd_dir", "atmo_dep"]
    lines = [f"weather-sta.cli: {_stamp()}", f"{head[0]:<{w[0]}}" + "".join(f"{h:>{n}}" for h, n in zip(head[1:], w[1:]))]
    for _, s in st.iterrows():
        n = safe_name(s["Station Name"])
        row = [n, n if wgn else "null"]
        row += [f"{n}.{EXT[v]}" if s["Station Code"] in have[v] else "sim" for v in ("PCP", "TMP", "SLR", "HMD", "WND")]
        row += ["null", "null"]
        lines.append(f"{row[0]:<{w[0]}}" + "".join(f"{x:>{k}}" for x, k in zip(row[1:], w[1:])))
    (folder / "weather-sta.cli").write_text("\n".join(lines) + "\n")
    return folder / "weather-sta.cli"


def wgn_table(wgen):
    """SWAT2012 WGEN table (compute_wgen) to long SWAT+ form: stations and monthly rows."""
    stations = pd.DataFrame({"id": np.arange(1, len(wgen) + 1),
                             "name": wgen["STATION"].map(safe_name),
                             "lat": wgen["WLATITUDE"], "lon": wgen["WLONGITUDE"],
                             "elev": wgen["WELEV"], "rain_yrs": wgen["RAIN_YRS"]})
    rows = []
    for k, (_, r) in enumerate(wgen.iterrows(), start=1):
        for m in range(1, 13):
            rec = {"wgn_id": k, "month": m}
            rec.update({new: r[f"{old}{m}"] for old, new in WGN_NAMES.items()})
            rows.append(rec)
    monthly = pd.DataFrame(rows)
    monthly.insert(0, "id", np.arange(1, len(monthly) + 1))
    return stations, monthly


def write_wgn(wgen, path, layout="one_csv"):
    """Write WGN statistics for SWAT+.

    layout: 'one_csv' (Editor 'Import from One CSV File'), 'two_csv' (Editor 'Import
    from Two CSV Files': <path stem>_stations.csv and <path stem>_monthly.csv) or
    'cli' (weather-wgn.cli text input). Returns the list of files written.
    """
    path = Path(path)
    stations, monthly = wgn_table(wgen)
    if layout == "two_csv":
        p1 = path.with_name(f"{path.stem}_stations.csv")
        p2 = path.with_name(f"{path.stem}_monthly.csv")
        stations.to_csv(p1, index=False, float_format="%.6g")
        monthly.to_csv(p2, index=False, float_format="%.6g")
        return [p1, p2]
    if layout == "one_csv":
        cols = {"name": stations["name"], "lat": stations["lat"], "lon": stations["lon"],
                "elev": stations["elev"], "rain_yrs": stations["rain_yrs"]}
        for m in range(1, 13):               # month-major, as the Editor reads it
            mm = monthly[monthly["month"] == m].set_index("wgn_id")
            for new in WGN_NAMES.values():
                cols[f"{new}{m}"] = mm[new].reindex(stations["id"]).values
        pd.DataFrame(cols).to_csv(path, index=False, float_format="%.6g")
        return [path]
    if layout == "cli":
        out = [f"weather-wgn.cli: {_stamp()}"]
        head = "".join(f"{n:>14}" for n in WGN_NAMES.values())
        for _, s in stations.iterrows():
            out.append(f"{s['name']:<25}{s['lat']:>14.5f}{s['lon']:>14.5f}{s['elev']:>14.5f}{int(s['rain_yrs']):>10}")
            out.append(head)
            mm = monthly[monthly["wgn_id"] == s["id"]].sort_values("month")
            for _, r in mm.iterrows():
                out.append("".join(f"{r[n]:>14.5f}" for n in WGN_NAMES.values()))
        path.write_text("\n".join(out) + "\n")
        return [path]
    raise ValueError("layout must be 'one_csv', 'two_csv' or 'cli'")


def check_for_swatplus(db, wgen=None):
    """Warnings that matter for SWAT+ inputs (list of strings)."""
    warn = []
    if db.count("HMD"):
        h = db.weather("HMD")["HMD"]
        if (h[h != MISSING] > 1).any():
            warn.append("HMD has values above 1: SWAT+ expects relative humidity as a fraction "
                        "(0-1), and dew_ave would be read as dew point.")
    for v in VARIABLES:
        if db.count(v):
            d = db.weather(v)
            n = d.groupby("Station")["Date"].agg(lambda x: (x.max() - x.min()).days + 1 - x.nunique())
            if (n > 0).any():
                warn.append(f"{v}: {int(n.sum())} missing days in total will be written as -99.")
    if wgen is not None and wgen.iloc[:, 5:].isna().any().any():
        warn.append("Some WGN values could not be computed (not enough records); the Editor "
                    "reads empty values as 0. Check them before importing.")
    return warn
