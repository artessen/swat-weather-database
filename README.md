# SWAT Weather Database Tool

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25184936.svg)](https://doi.org/10.5281/zenodo.25184936)

A tool to store daily weather data for SWAT and SWAT+ projects, write the weather input files and compute the weather generator statistics (WGEN in SWAT, WGN in SWAT+) of many stations in one run.

The repository holds the original Microsoft Access tool (release v0.18.03, 2018), the source extracted from it, and a Python version with the same windows and the same calculations that runs on Windows, macOS and Linux and also writes SWAT+ inputs.

## Which version to use

| Your model | Use | Output |
|---|---|---|
| SWAT+ (with the SWAT+ Editor) | Python version, target **SWAT+** | Observed weather in SWAT+ format (`<station>.pcp` … `.wnd` and `pcp.cli` … `wnd.cli`), and WGN statistics as the Editor's one-CSV or two-CSV import files |
| SWAT+ (editing the text inputs directly) | Python version, target **SWAT+**, Weather Data **ALL**, and WGN target `weather-wgn.cli` | As above, plus `weather-sta.cli` and `weather-wgn.cli` |
| SWAT 2012 / ArcSWAT | Python version, target **ArcSWAT 2012** | `St<VAR>.txt` and station `.txt` files, WGEN table for the `userwgn` database |
| SWAT 2009 / ArcSWAT 2009 | Python version, target **ArcSWAT 2009** | As above, in the 2009 layout |
| Windows with Microsoft Access, reproducing earlier work | Access tool in `access/` | ArcSWAT files and WGEN table, as in the original releases |

The Python version reproduces the WGEN statistics of the Access tool exactly (see the tests) and writes the ArcSWAT files in the same layout, so the Access tool is only needed if you prefer to keep working in Access.

## Contents

| Path | Contents |
|---|---|
| `access/` | Original Access tool v0.18.03 (Home window below): `WeatherDatabase.accdb` (interface), `Tables/WeatherDatabase_be.accdb` (data), `Documentation/` (Quick Guide, version history), `ExInputs/` (example data for two stations, 1979-2010) |
| `access/src/` | VBA modules and forms (`vba/`) and the SQL of all 59 queries (`queries.sql`) extracted from `WeatherDatabase.accdb`, for reading the logic without Access |
| `python/` | Python version (`swat_weather_db` package) and its tests |
| `docs/img/` | Screenshots of the Python and Access interfaces |
| `docs/SWATPLUS_PLAN.md` | Why SWAT+ needs this tool, the SWAT+ formats and the design of the SWAT+ writers |
| `docs/SWATPLUS_TEST_PLAN.md` | How the SWAT+ outputs are and will be tested |

<p align="center"><img src="docs/img/access_home.png" alt="Home window of the original Access tool" width="420"></p>
<p align="center"><em>The original Access tool (from the Quick Guide).</em></p>

## Python version

Requirements: Python 3.9 or later with `pandas` and `numpy` (Tkinter comes with Python), and `openpyxl` for `.xlsx` export.

```bash
cd python
pip install .[xlsx]
swat-weather-db
```

or without installing: `python -m swat_weather_db [database.sqlite]` from the `python/` folder.

The windows follow the Access tool:

| Home | Manage Weather Database |
|---|---|
| ![Home window](docs/img/home.png) | ![Manage Weather Database window](docs/img/weather.png) |
| **Weather Input Files (target SWAT+)** | **WGEN Statistics (target SWAT+ Editor)** |
| ![Weather Input Files window](docs/img/input_files.png) | ![WGEN Statistics window](docs/img/wgen.png) |


- **Home**: open or create a weather database, then go to the other windows.
- **Manage Stations Database**: import new stations or update existing ones from `.csv`/`.txt`, export to `.csv`/`.xlsx`, delete all.
- **Manage Weather Database**: for HMD, PCP, SLR, TMP or WND, view all records or one station, import, update, export, delete all.
- **Weather Input Files (ArcSWAT / SWAT+)**: for one variable or ALL, write the ArcSWAT 2009 or 2012 files (`St<VAR>.txt` and one `<Station Name>_<VAR>.txt` per station, in a `<VAR>` folder) or the SWAT+ files (in a `swatplus_weather` folder).
- **SWAT WGEN Statistics**: compute the statistics of all stations and save them as the SWAT 2012 WGEN table (`.csv`, `.txt`, `.xlsx`), the SWAT+ Editor one-CSV or two-CSV import files, or `weather-wgn.cli`.
- **Help** and **About**.

### Input data

Same as the Access tool (see the Quick Guide in `access/Documentation/`):

- Stations: `Station Code, Station Name, Latitude, Longitude, Elevation, Station Description, Other Information`. The code is unique; the name is used in the output files.
- Weather: `Date, Station, <value>` with dates as `mm/dd/yyyy` (ISO `yyyy-mm-dd` is also accepted) and `Station` equal to a station code. Value columns are `HMD` (relative humidity, fraction), `PCP` (mm), `SLR` (MJ/m²/day), `TMPmax, TMPmin` (°C) and `WND` (m/s). Missing values are `-99`.
- Import adds new records only, update overwrites existing records only, and records of unknown stations are refused.

### Differences from the Access version

- Data are kept in one SQLite file instead of the Access back-end.
- Export to the old `.xls` format is not offered (`.csv`, `.txt` and `.xlsx` are).
- WGEN values are written at full precision. The Access text export truncated them to two decimals.
- The WGEN statistics are otherwise the same: the test suite reproduces the WGEN table that the Access tool wrote for the example data, value for value.

## SWAT+ outputs

- **Observed weather.** One file per station and variable named after the station (`<Station Name>.pcp`, `.tmp`, `.slr`, `.hmd`, `.wnd`; characters other than letters, digits, `_` and `.` become `_`), and the entry files `pcp.cli` … `wnd.cli`. Import them in the SWAT+ Editor with *Weather Stations > Import > SWAT+ format*. Missing days are written as `-99`, because SWAT+ reads by year and day of year and would otherwise take a day that is not in the file as 0.
- **Weather generator.** In the Editor, *Weather Generator > Import from One CSV File* (`WGN_swatplus.csv`) or *Import from Two CSV Files* (`WGN_swatplus_stations.csv`, `WGN_swatplus_monthly.csv`). Import the weather generator first, then the observed weather.
- **Variable names.** The SWAT 2012 statistics are written under the SWAT+ names: `TMPMX` → `tmp_max_ave`, `TMPSTDMX` → `tmp_max_sd`, `PCPMM` → `pcp_ave` (mean monthly total, as the SWAT+ code uses it), `PR_W1_` → `wet_dry`, `PR_W2_` → `wet_wet`, `PCPD` → `pcp_days`, `RAINHHMX` → `pcp_hhr`, `SOLARAV` → `slr_ave`, `DEWPT` → `dew_ave`, `WNDAV` → `wnd_ave`, `RAIN_YRS` → `rain_yrs`.
- **Relative humidity.** Store `HMD` as a fraction (0-1). SWAT+ reads `dew_ave` as relative humidity only when all 12 monthly values lie between 0 and 1, and as dew point otherwise. The tool warns when `HMD` holds values above 1.
- The Editor reads empty WGN values as 0: the tool warns when a statistic could not be computed for a station-month.
- **Tested with SWAT+ 62.0.1:** run on the tool's files, SWAT+ reproduces every observed day and generates the days at -99, and the weather generated from the tool's WGN statistics matches the observed monthly means (see `docs/test_runs/`). Generated wind speed is about 10 % below `wnd_ave` in SWAT+ itself (its wind generator has a mean of 0.8975 × `wnd_ave`). Import into the SWAT+ Editor is still to be tested (Windows only).

## WGEN statistics

Computed per station and calendar month, excluding `-99` values, as in the Access queries:

- `TMPMX`, `TMPMN`, `TMPSTDMX`, `TMPSTDMN`: mean and sample standard deviation of daily maximum and minimum temperature.
- `PCPMM`: mean monthly total precipitation. `PCPSTD`, `PCPSKW`: sample standard deviation and skew coefficient of daily precipitation. `PCPD`: mean number of wet days (PCP > 0).
- `PR_W1_`, `PR_W2_`: probability of a wet day after a dry day and after a wet day, from consecutive days that are both on record.
- `RAINHHMX`: mean over years of one third of the maximum daily rainfall of the month, and `RAIN_YRS` = 10. Replace both if you have sub-daily records.
- `SOLARAV`, `WNDAV`: mean daily solar radiation and wind speed. `DEWPT`: mean relative humidity (fraction), which SWAT accepts in place of dew point.
- A weather table with no data at all gives zeros for its statistics, with a warning.

## Future developments

- **SWAT+ Editor import test.** Import the SWAT+ observed files and the WGN one-CSV and two-CSV files into the SWAT+ Editor and check stations, links and values (level 3 of `docs/SWATPLUS_TEST_PLAN.md`). The Editor is released for Windows only, so this needs a Windows machine.
- **Remaining SWAT+ model tests.** Compare the Editor path with the `weather-wgn.cli` text-input path, and run the edge cases: relative humidity stored in percent, a station with one variable missing, a short record, and station names with spaces or hyphens (level 4, steps 3 and 4, of the test plan).
- **`pcp_hhr` / `RAINHHMX` from sub-daily rain** when a station has it, keeping the 1/3-of-daily-maximum estimate otherwise, with `rain_yrs` / `RAIN_YRS` set to the number of years actually used.
- **`dew_ave` / `DEWPT` as dew point** in °C from temperature and relative humidity (Magnus formula), as an option beside the relative humidity fraction.
- **Conventional `wet_dry` / `PR_W1`** with the dry days preceding a day on record as denominator, as an option beside the Access definition.
- **Minimum record length warning**, for example fewer than 10 years per station and month.
- **Sub-daily (hourly) precipitation files** for SWAT+ (`tstep` > 0).
- **Next release** to carry the README screenshots and the interface fixes made after v1.1.0.

Optional changes to the statistics would be switchable, so that results stay reproducible with the Access version.

## How to cite

Please cite the Quick Guide for the method and the tool, and the software release for the exact code version you used.

**Method and tool (report):**

> Essenfelder, A. H. (2016). *SWAT Weather Database: A Quick Guide* (Version v.0.16.07). Technical Report, Lecce, Italy, 14 p. https://doi.org/10.13140/RG.2.1.4329.1927

**Code version (software):**

> Hrast Essenfelder, A. (2026). *SWAT Weather Database* (Version v1.1.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25184936

Each release has its own DOI on Zenodo: cite the one of the release you used. The concept DOI https://doi.org/10.5281/zenodo.25184935 always resolves to the latest release.

```bibtex
@techreport{Essenfelder2016SWATWeatherDatabase,
  author      = {Essenfelder, Arthur H.},
  title       = {{SWAT Weather Database}: A Quick Guide},
  institution = {Technical Report},
  address     = {Lecce, Italy},
  year        = {2016},
  month       = jul,
  note        = {Version v.0.16.07, 14 p.},
  doi         = {10.13140/RG.2.1.4329.1927}
}

@software{HrastEssenfelder2026SWATWeatherDatabase,
  author    = {Hrast Essenfelder, Arthur},
  title     = {{SWAT Weather Database}},
  version   = {v1.1.0},
  year      = {2026},
  publisher = {Zenodo},
  doi       = {10.5281/zenodo.25184936},
  url       = {https://github.com/artessen/swat-weather-database}
}
```

The tool was also presented at the 2017 International SWAT Conference:

> Essenfelder, A. H. (2017). SWAT Weather Database Tool: a support system for the long-term analysis of climate scenarios with SWAT. 2017 International SWAT Conference, 28-30 June 2017, Warsaw, Poland. https://swat.tamu.edu/media/115723/e1-2-essenfelder.pdf

## Licence

MIT, see `LICENSE`.
