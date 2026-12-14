"""Regression tests of the Python port against the Access tool."""
from pathlib import Path

import numpy as np
import pandas as pd
import pytest

from swat_weather_db.arcswat import write_arcswat
from swat_weather_db.database import WeatherDatabase
from swat_weather_db.wgen import COLUMNS, compute_wgen

EX = Path(__file__).parents[2] / "access" / "ExInputs"
REF = Path(__file__).parent / "reference_WGEN_v0.16.csv"


@pytest.fixture(scope="module")
def db(tmp_path_factory):
    d = WeatherDatabase(tmp_path_factory.mktemp("db") / "w.sqlite")
    d.import_stations(EX / "stations.csv")
    for v in ("hmd", "pcp", "slr", "tmp", "wnd"):
        d.import_weather(v, EX / f"{v}.csv")
    yield d
    d.close()


def test_wgen_matches_access_output(db):
    # WGEN.csv was written by the Access tool from the example inputs; its CSV export
    # truncates numbers to two decimals, so compare the truncated Python values.
    w = compute_wgen(db).set_index("STATION")
    ref = pd.read_csv(REF, dtype={"STATION": str}).set_index("STATION").loc[w.index]
    assert list(ref.columns) == COLUMNS[1:]
    py = np.trunc(w.astype(float) * 100) / 100
    diff = (py - ref.astype(float)).abs().max()
    assert (diff < 1e-9).all(), diff[diff >= 1e-9]


def test_import_rules(db, tmp_path):
    f = tmp_path / "pcp.csv"
    f.write_text("Date,Station,PCP\n1/1/1979,1,555\n1/1/1979,99,1\n")
    written, refused = db.import_weather("PCP", f)            # existing pair: not overwritten
    assert (written, refused) == (0, 1)                        # unknown station: refused
    written, _ = db.import_weather("PCP", f, update=True)     # update overwrites it
    assert written == 1
    p = db.weather("PCP")
    assert p.loc[(p.Station == "1") & (p.Date == "1979-01-01"), "PCP"].item() == 555


def test_arcswat_2012_format(db, tmp_path):
    folder, n = write_arcswat(db, "TMP", tmp_path, "2012")
    assert n == 2
    st = (folder / "StTMP.txt").read_text().splitlines()
    assert st[0] == "ID,NAME,LAT,LONG,ELEVATION" and st[1] == "1,329959_TMP,32.94,-95.93,141"
    lines = (folder / "329959_TMP.txt").read_text().splitlines()
    assert lines[0] == "19790101" and lines[1] == "-2.269,-6.37" and len(lines) == 1 + 11688
