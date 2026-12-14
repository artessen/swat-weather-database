"""Tests of the SWAT+ writers, read back the way SWAT+ and the SWAT+ Editor read them."""
from pathlib import Path

import numpy as np
import pandas as pd
import pytest

from swat_weather_db import swatplus
from swat_weather_db.database import WeatherDatabase
from swat_weather_db.wgen import compute_wgen

EX = Path(__file__).parents[2] / "access" / "ExInputs"


@pytest.fixture(scope="module")
def db(tmp_path_factory):
    d = WeatherDatabase(tmp_path_factory.mktemp("db") / "w.sqlite")
    d.import_stations(EX / "stations.csv")
    for v in ("hmd", "pcp", "slr", "tmp", "wnd"):
        d.import_weather(v, EX / f"{v}.csv")
    yield d
    d.close()


def read_observed(path):
    """Free-format read as in cli_pmeas.f90: title, header, station line, year jday values."""
    lines = Path(path).read_text().splitlines()
    nbyr, tstep, lat, lon, elev = lines[2].split()
    data = np.array([[float(x) for x in ln.split()] for ln in lines[3:]])
    return int(nbyr), int(tstep), float(lat), float(lon), float(elev), data


def test_observed_files(db, tmp_path):
    folder, names = swatplus.write_observed(db, "TMP", tmp_path)
    cli = (folder / "tmp.cli").read_text().splitlines()
    assert cli[1] == "filename" and cli[2:] == sorted(names, key=str.lower)
    nbyr, tstep, lat, lon, elev, d = read_observed(folder / "329959.tmp")
    assert (nbyr, tstep, lat, lon, elev) == (32, 0, 32.94, -95.93, 141.0)
    assert d.shape == (11688, 4)
    assert d[0].tolist() == [1979, 1, -2.269, -6.37]
    leap = d[d[:, 0] == 1980]
    assert len(leap) == 366 and leap[-1, 1] == 366
    assert len(np.unique(d[:, 0])) <= nbyr                     # arrays are sized by nbyr


def test_gaps_filled_with_missing(tmp_path):
    d = WeatherDatabase(tmp_path / "g.sqlite")
    (tmp_path / "s.csv").write_text("Station Code,Station Name,Latitude,Longitude,Elevation\nA,st A,1,2,3\n")
    (tmp_path / "p.csv").write_text("Date,Station,PCP\n12/30/2000,A,1\n01/02/2001,A,2\n")
    d.import_stations(tmp_path / "s.csv")
    d.import_weather("PCP", tmp_path / "p.csv")
    folder, names = swatplus.write_observed(d, "PCP", tmp_path / "out")
    assert names == ["st_A.pcp"]
    nbyr, *_, data = read_observed(folder / "st_A.pcp")
    assert nbyr == 2
    assert data.tolist() == [[2000, 365, 1], [2000, 366, -99], [2001, 1, -99], [2001, 2, 2]]


def test_wgn_layouts(db, tmp_path):
    w = compute_wgen(db)
    (one,) = swatplus.write_wgn(w, tmp_path / "wgn.csv", "one_csv")
    t = pd.read_csv(one)
    assert t.shape == (2, 5 + 14 * 12)
    assert list(t.columns[:7]) == ["name", "lat", "lon", "elev", "rain_yrs", "tmp_max_ave1", "tmp_min_ave1"]
    row = t.iloc[0].tolist()                                   # positional read, as the Editor does
    idx = 5 + 14 * 1 + 4                                       # month 2, pcp_ave
    assert row[idx] == pytest.approx(w.loc[0, "PCPMM2"], rel=1e-5)
    s, m = swatplus.write_wgn(w, tmp_path / "wgn.csv", "two_csv")
    assert list(pd.read_csv(s).columns) == ["id", "name", "lat", "lon", "elev", "rain_yrs"]
    mm = pd.read_csv(m)
    assert list(mm.columns[:4]) == ["id", "wgn_id", "month", "tmp_max_ave"] and len(mm) == 24
    (cli,) = swatplus.write_wgn(w, tmp_path / "weather-wgn.cli", "cli")
    lines = cli.read_text().splitlines()
    name, lat, lon, elev, yrs = lines[1].split()                # as cli_wgnread.f90
    assert (name, int(yrs)) == ("329959", 10)
    jan = [float(x) for x in lines[3].split()]
    assert len(jan) == 14 and jan[0] == pytest.approx(w.loc[0, "TMPMX1"], abs=1e-5)
    assert len(lines) == 1 + 2 * 14


def test_stations_cli(db, tmp_path):
    p = swatplus.write_stations_cli(db, tmp_path)
    rows = [ln.split() for ln in p.read_text().splitlines()[2:]]
    assert rows[0] == ["329959", "329959", "329959.pcp", "329959.tmp", "329959.slr",
                       "329959.hmd", "329959.wnd", "null", "null"]


def test_checks(db):
    w = compute_wgen(db)
    assert all("HMD has values above 1" not in x for x in swatplus.check_for_swatplus(db, w))
