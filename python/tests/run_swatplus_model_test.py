"""Level-4 test: run the SWAT+ model on the files this tool writes (docs/SWATPLUS_TEST_PLAN.md).

Usage (from python/):
  python tests/run_swatplus_model_test.py <swatplus executable> <Osu_1hru folder> <work dir>

<Osu_1hru folder> is refdata/Osu_1hru of https://github.com/swat-model/swatplus (one HRU).
The script loads the example data of access/ExInputs into a new database, writes the
SWAT+ observed files, weather-sta.cli and weather-wgn.cli, puts them in two copies of
the project (observed weather; weather generator only), runs SWAT+ for 1979-2010 and
compares the daily and monthly weather that SWAT+ used with the inputs of station 1.
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).parents[1]))
from swat_weather_db import swatplus  # noqa: E402
from swat_weather_db.database import WeatherDatabase  # noqa: E402
from swat_weather_db.wgen import compute_wgen  # noqa: E402

EX = Path(__file__).parents[2] / "access" / "ExInputs"
CLIMATE = ("climate           weather-sta.cli   weather-wgn.cli   null              pcp.cli"
           "           tmp.cli           slr.cli           hmd.cli           wnd.cli           null")


def build(ref, run, files, generated_only):
    shutil.rmtree(run, ignore_errors=True)
    shutil.copytree(ref, run)
    old = [p.split()[0] for p in (run / "weather-sta.cli").read_text().splitlines()[2:] if p.strip()]
    for p in run.iterdir():                                   # old observed weather files
        if p.suffix in (".pcp", ".tmp", ".slr", ".hmd", ".wnd"):
            p.unlink()
    for p in files.iterdir():
        shutil.copy(p, run / p.name)
    st = "329959"
    for p in run.glob("*.con"):                               # link every object to station 1
        t = p.read_text()
        for o in old:
            t = re.sub(rf"\b{o}\b", st.ljust(len(o)), t)
        p.write_text(t)
    cio = run / "file.cio"
    cio.write_text(re.sub(r"(?m)^climate .*$", CLIMATE, cio.read_text()))
    ts = (run / "time.sim").read_text().splitlines()
    ts[2] = "       1      1979      365       2010         0"
    (run / "time.sim").write_text("\n".join(ts) + "\n")
    pr = (run / "print.prt").read_text().splitlines()
    pr[2] = "0" + pr[2][1:]                                    # nyskip 0
    pr = [re.sub(r"^(basin_(wb|pw)\s+)n", r"\1y", ln) for ln in pr]
    (run / "print.prt").write_text("\n".join(pr) + "\n")
    if generated_only:
        sta = (run / "weather-sta.cli").read_text().splitlines()
        rows = [ln.split() for ln in sta[2:]]
        for r in rows:
            r[2:7] = ["sim"] * 5
        (run / "weather-sta.cli").write_text("\n".join(sta[:2] + ["  ".join(r) for r in rows]) + "\n")


def read_out(f):
    head = open(f).readlines()[1].split()
    d = pd.read_csv(f, sep=r"\s+", skiprows=3, header=None)
    d.columns = head[:d.shape[1]]
    d.index = pd.to_datetime(dict(year=d.yr, month=d.mon, day=d.day))
    return d


def observed(v, col):
    d = pd.read_csv(EX / f"{v}.csv")
    d = d[d.Station == 1]
    return pd.Series(d[col].values, index=pd.to_datetime(d.Date))


def main(exe, ref, work):
    exe, ref, work = Path(exe).resolve(), Path(ref), Path(work)
    work.mkdir(parents=True, exist_ok=True)
    # Writing... tool outputs from the example data
    db = WeatherDatabase(work / "example.sqlite")
    db.import_stations(EX / "stations.csv")
    for v in ("hmd", "pcp", "slr", "tmp", "wnd"):
        db.import_weather(v, EX / f"{v}.csv")
    files = work / "tool_files"
    shutil.rmtree(files, ignore_errors=True)
    for v in ("PCP", "TMP", "SLR", "HMD", "WND"):
        swatplus.write_observed(db, v, files)
    swatplus.write_stations_cli(db, files)
    swatplus.write_wgn(compute_wgen(db), files / "weather-wgn.cli", "cli")
    pairs = (("PCP", "wb", "precip", "pcp", "PCP"), ("TMPmax", "pw", "tmx", "tmp", "TMPmax"),
             ("TMPmin", "pw", "tmn", "tmp", "TMPmin"), ("SLR", "pw", "solarad", "slr", "SLR"),
             ("WND", "pw", "wndspd", "wnd", "WND"), ("HMD", "pw", "rhum", "hmd", "HMD"))
    ok = True
    for name, gen in (("observed", False), ("generated", True)):
        run = work / f"run_{name}"
        build(ref, run, files, gen)
        r = subprocess.run([str(exe)], cwd=run, capture_output=True, text=True)
        good = r.returncode == 0 and "successfully completed" in r.stdout
        print(f"\n== {name} weather: SWAT+ {'completed' if good else 'FAILED'}")
        ok &= good
        out = {"wb": read_out(run / "basin_wb_day.txt"), "pw": read_out(run / "basin_pw_day.txt")}
        for lab, f, col, v, c in pairs:
            m, o = out[f][col], observed(v, c).reindex(out[f].index)
            if not gen:
                valid = o != -99
                err = (m[valid] - o[valid]).abs().max()
                filled = (m[~valid] == -99).sum() + (m[~valid].isna()).sum()
                ok &= err < 0.01 and filled == 0
                print(f"{lab:7s} {valid.sum()} days, max |SWAT+ - input| = {err:.4f}; "
                      f"{(~valid).sum()} days at -99 generated by SWAT+")
            else:
                o = o[o != -99]
                agg = (lambda s: s.groupby([s.index.year, s.index.month]).sum().groupby(level=1).mean()) \
                    if lab == "PCP" else (lambda s: s.groupby(s.index.month).mean())
                ms, mo = agg(m), agg(o)
                print(f"{lab:7s} annual mean of monthly values: SWAT+ {ms.mean():.3f}, observed {mo.mean():.3f} "
                      f"({(ms.mean() / mo.mean() - 1) * 100:+.1f} %); largest monthly difference "
                      f"{(ms - mo).abs().max():.2f}")
    print("\nPASS" if ok else "\nFAIL")
    return ok


if __name__ == "__main__":
    sys.exit(0 if main(*sys.argv[1:4]) else 1)
