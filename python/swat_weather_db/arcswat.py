"""ArcSWAT input .txt weather files (port of mdlConsolidateSWATWeatherDatabase).

For one weather variable, writes in <out_dir>/<VAR>/:
- St<VAR>.txt, the station table, comma separated with a header:
  SWAT 2012: ID,NAME,LAT,LONG,ELEVATION; SWAT 2009: ID,NAME,XPR,YPR,ELEVATION;
- <Station Name>_<VAR>.txt per station:
  SWAT 2012: first line the start date yyyymmdd, then one value per line
  (TMP: max,min); SWAT 2009: header DATE,<VAR> (TMP: DATE,MAX,MIN), then date,value.
Only stations with records for the variable are written. Records are written in date
order as stored, without filling gaps, as in the Access tool: fill missing days with
-99 before importing if the series has holes.
"""
from pathlib import Path

VERSIONS = ("2009", "2012")


def _num(x):
    return f"{float(x):.15g}"


def write_arcswat(db, variable, out_dir, swat_version="2012", verbose=False):
    v = variable.upper()
    if str(swat_version) not in VERSIONS:
        raise ValueError("SWAT version must be 2009 or 2012")
    folder = Path(out_dir) / v
    folder.mkdir(parents=True, exist_ok=True)
    data = db.weather(v)
    st = db.stations()
    st = st[st["Station Code"].isin(set(data["Station"]))].sort_values("Station Code")
    if st.empty:
        raise ValueError(f"No {v} record found. Please review your Stations and {v} database.")
    # Writing... station table
    lines = (["ID,NAME,LAT,LONG,ELEVATION"] if str(swat_version) == "2012"
             else ["ID,NAME,XPR,YPR,ELEVATION"])
    for _, s in st.iterrows():
        name = f"{s['Station Name']}_{v}"
        a, b = ((s["Latitude"], s["Longitude"]) if str(swat_version) == "2012"
                else (s["Longitude"], s["Latitude"]))
        lines.append(f"{s['Station Code']},{name},{_num(a)},{_num(b)},{_num(s['Elevation'])}")
    (folder / f"St{v}.txt").write_text("\n".join(lines) + "\n")
    # Writing... one file per station
    cols = ["TMPmax", "TMPmin"] if v == "TMP" else [v]
    for _, s in st.iterrows():
        d = data[data["Station"] == s["Station Code"]].sort_values("Date")
        vals = [",".join(_num(x) for x in row) for row in d[cols].itertuples(index=False)]
        if str(swat_version) == "2012":
            out = [d["Date"].iloc[0].strftime("%Y%m%d")] + vals
        else:
            head = "DATE,MAX,MIN" if v == "TMP" else f"DATE,{v}"
            dates = [f"{t.month}/{t.day}/{t.year}" for t in d["Date"]]
            out = [head] + [f"{t},{x}" for t, x in zip(dates, vals)]
        (folder / f"{s['Station Name']}_{v}.txt").write_text("\n".join(out) + "\n")
    if verbose:
        print(f"1 summary stations file named 'St{v}' and {len(st)} weather station data files")
    return folder, len(st)
