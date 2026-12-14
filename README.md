# SWAT Weather Database

A tool to store daily weather data for SWAT projects, write the ArcSWAT input `.txt` weather files and compute the SWAT weather generator (WGEN) statistics of many stations in one run.

The repository holds the original Microsoft Access tool (release v0.18.03, 2018), the source extracted from it, and a Python version with the same windows and the same calculations that runs on Windows, macOS and Linux.

## Contents

| Path | Contents |
|---|---|
| `access/` | Original Access tool v0.18.03: `WeatherDatabase.accdb` (interface), `Tables/WeatherDatabase_be.accdb` (data), `Documentation/` (Quick Guide, version history), `ExInputs/` (example data for two stations, 1979-2010) |
| `access/src/` | VBA modules and forms (`vba/`) and the SQL of all 59 queries (`queries.sql`) extracted from `WeatherDatabase.accdb`, for reading the logic without Access |
| `python/` | Python version (`swat_weather_db` package) and its tests |
| `docs/SWATPLUS_PLAN.md` | Whether SWAT+ needs a similar tool, and a plan for a SWAT+ version |

## Python version

Requirements: Python 3.9 or later with `pandas` and `numpy` (Tkinter comes with Python), and `openpyxl` for `.xlsx` export.

```bash
cd python
pip install .[xlsx]
swat-weather-db
```

or without installing: `python -m swat_weather_db [database.sqlite]` from the `python/` folder.

The windows follow the Access tool:

- **Home**: open or create a weather database, then go to the other windows.
- **Manage Stations Database**: import new stations or update existing ones from `.csv`/`.txt`, export to `.csv`/`.xlsx`, delete all.
- **Manage Weather Database**: for HMD, PCP, SLR, TMP or WND, view all records or one station, import, update, export, delete all.
- **ArcSWAT Input .txt Weather Files**: write `St<VAR>.txt` and one `<Station Name>_<VAR>.txt` per station in the SWAT 2009 or 2012 layout.
- **SWAT WGEN Statistics**: compute the WGEN table of all stations and save it as `.csv`, `.txt` or `.xlsx`.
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

## WGEN statistics

Computed per station and calendar month, excluding `-99` values, as in the Access queries:

- `TMPMX`, `TMPMN`, `TMPSTDMX`, `TMPSTDMN`: mean and sample standard deviation of daily maximum and minimum temperature.
- `PCPMM`: mean monthly total precipitation. `PCPSTD`, `PCPSKW`: sample standard deviation and skew coefficient of daily precipitation. `PCPD`: mean number of wet days (PCP > 0).
- `PR_W1_`, `PR_W2_`: probability of a wet day after a dry day and after a wet day, from consecutive days that are both on record.
- `RAINHHMX`: mean over years of one third of the maximum daily rainfall of the month, and `RAIN_YRS` = 10. Replace both if you have sub-daily records.
- `SOLARAV`, `WNDAV`: mean daily solar radiation and wind speed. `DEWPT`: mean relative humidity (fraction), which SWAT accepts in place of dew point.
- A weather table with no data at all gives zeros for its statistics, with a warning.

## Citation

Essenfelder, A. H. (2016). SWAT Weather Database: A Quick Guide. doi:10.13140/RG.2.1.4329.1927

Essenfelder, A. H. (2017). SWAT Weather Database Tool: a support system for the long-term analysis of climate scenarios with SWAT. 2017 International SWAT Conference, Warsaw, Poland. https://swat.tamu.edu/media/115723/e1-2-essenfelder.pdf

## Licence

MIT, see `LICENSE`.
