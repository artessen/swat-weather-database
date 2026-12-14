# SWAT+ version: assessment and design

## Does SWAT+ have an equivalent tool?

Not one that does what this tool does. The SWAT+ Editor imports observed weather and weather generator (WGN) statistics, but it does not compute WGN statistics from observed daily data (checked against the Editor and SWAT+ input documentation in December 2026, sources below).

- **Observed weather.** The Editor imports two formats. The SWAT+ format has entry files `pcp.cli`, `tmp.cli`, `slr.cli`, `hmd.cli` and `wnd.cli` listing one file per station. The SWAT2012 format has entry files `pcp.txt`, `tmp.txt`, `solar.txt`, `rh.txt` and `wind.txt` with columns `ID, Name, Latitude, Longitude, Elevation`, and station files that start with the date as `YYYYMMDD`, with `max,min` per line for temperature. Values below -97 are missing (convention -99).
- **Weather generator.** The Editor takes WGN statistics from the global WGN database (`swatplus_wgn.zip` download, with a CFSR-based global table and a USA table), from two CSV files (stations `id, name, lat, lon, elev, rain_yrs`, plus monthly values `id, wgn_id, month, tmp_max_ave, tmp_min_ave, tmp_max_sd, tmp_min_sd, pcp_ave, pcp_sd, pcp_skew, wet_dry, wet_wet, pcp_days, pcp_hhr, slr_ave, dew_ave, wnd_ave`), or from one CSV file with one station per row and the month number appended to each field (`tmp_max_ave1` … `wnd_ave12`). The only option tied to observed data creates weather stations from the observed files, not WGN statistics.
- **Other tools.** The SWAT+ input documentation recommends the "WGN Parameters Estimation Tool" or the "WGN Excel macro" from the SWAT software page for new WGN stations. Both come from the SWAT2012 workflow, do not write the SWAT+ CSV layouts, and the Excel macro needs Microsoft Excel. No Python tool for this was found.

So SWAT+ users with their own station records still have to compute the 14 monthly statistics themselves and reshape them into the Editor's CSV layout. The statistics are the same as in SWAT2012, under new names:

| SWAT2012 (`userwgn`) | SWAT+ (`weather-wgn.cli`, Editor CSV) | Note |
|---|---|---|
| `TMPMX`, `TMPMN` | `tmp_max_ave`, `tmp_min_ave` | |
| `TMPSTDMX`, `TMPSTDMN` | `tmp_max_sd`, `tmp_min_sd` | |
| `PCPMM` | `pcp_ave` | mean monthly total (mm) in both |
| `PCPSTD`, `PCPSKW` | `pcp_sd`, `pcp_skew` | daily precipitation in the month |
| `PR_W1_`, `PR_W2_` | `wet_dry`, `wet_wet` | |
| `PCPD` | `pcp_days` | |
| `RAINHHMX` | `pcp_hhr` | estimated, see below |
| `RAIN_YRS` | `rain_yrs` (`yrs_pcp` in the file) | |
| `SOLARAV` | `slr_ave` | MJ/m²/day |
| `DEWPT` | `dew_ave` | dew point (°C) or relative humidity (fraction) |
| `WNDAV` | `wnd_ave` | m/s |

The observed `.hmd` file in SWAT+ holds relative humidity as a fraction, which is what this tool stores.

## Status (v1.1.0, December 2026)

Implemented in `python/swat_weather_db/swatplus.py` and the GUI:

1. **Observed weather writer.** `<station>.pcp`, `.tmp`, `.slr`, `.hmd`, `.wnd` and `pcp.cli` … `wnd.cli`, in the layout the SWAT+ Editor writes (checked against `refdata/Osu_1hru` of `swat-model/swatplus`). `nbyr` is the number of calendar years covered (last minus first plus one), as the Editor's own SWAT2012 converter computes it: the SWAT+ reader sizes its arrays by `nbyr` (`cli_pmeas.f90`). Date gaps are filled with -99, because the reader stores values by year and day of year and leaves days that are not in the file at 0.
2. **WGN writer.** The WGEN statistics under the SWAT+ names, as the Editor's one-CSV layout (month-major, read by position), its two-CSV layout (stations `id, name, lat, lon, elev, rain_yrs`; monthly `id, wgn_id, month, …`, read by position in table-field order) or `weather-wgn.cli` (station line, header, 12 monthly lines, read list-directed by `cli_wgnread.f90`).
3. **`weather-sta.cli`** for users who edit the text inputs without the Editor, written with Weather Data ALL.
4. **Interface.** A target choice in the "Weather Input Files" window (ArcSWAT 2012, ArcSWAT 2009, SWAT+) and in the "WGEN Statistics" window (SWAT 2012 table, Editor one CSV, Editor two CSVs, `weather-wgn.cli`).

Dropped: a separate "SWAT2012 format for the Editor" writer. The Editor also imports SWAT2012-format folders (entry files `pcp.txt`, `tmp.txt`, `slr.txt` or `solar.txt`, `hmd.txt` or `rh.txt`, `wnd.txt` or `wind.txt`, header `ID,NAME,LAT,LONG,ELEVATION`, consecutive days), but the native SWAT+ format is more direct and keeps the -99 gap filling under this tool's control, so offering both would only add a choice without benefit.

### Points settled from the SWAT+ source rather than the documentation

- `pcp_ave` is the mean monthly total (mm): `cli_initwgn.f90` divides it by `pcp_days` to get the mean rain per wet day and by the days in the month for the mean daily rain. The `refdata/Osu_1hru/weather-wgn.cli` example has values that look like daily means (0.92 mm in January with 9.2 wet days); this disagrees with the code and is worth reporting to the SWAT+ developers, but the tool follows the code.
- `dew_ave` is read as relative humidity when all 12 values lie in [0, 1] (`idewpt` in `cli_initwgn.f90`).
- `rain_yrs` below 1 is reset to 10 by SWAT+, the same default this tool writes.

## Optional improvements (not implemented)

Each would be switchable so that results stay reproducible with the Access version:

- `pcp_hhr` from sub-daily rain when the station has it, the 1/3-of-daily-maximum estimate otherwise, and `rain_yrs` set to the number of years actually used;
- `dew_ave` as dew point in °C from temperature and relative humidity (Magnus formula);
- `wet_dry` with the conventional denominator (dry days preceding a day on record);
- a minimum record length warning (for example fewer than 10 years per station-month);
- sub-daily (hourly) precipitation files (`tstep` > 0).

## Sources

- SWAT+ Editor documentation, Weather Stations and Weather Generator pages: https://swat-model.github.io/swatplus-editor-documentation/edit-inputs/weather/ and https://swat-model.github.io/swatplus-editor-documentation/edit-inputs/wgn/
- SWAT+ input documentation, `weather-wgn.cli` and the climate data files: https://swatplus.gitbook.io/io-docs/introduction-1/climate/weather-wgn.cli and the `pcp.cli`, `tmp.cli`, `hmd.cli`, `slr.cli`, `wnd.cli` pages in the same section
- SWAT+ model source (`src/cli_pmeas.f90`, `src/cli_wgnread.f90`, `src/cli_initwgn.f90`) and reference data (`refdata/Osu_1hru`): https://github.com/swat-model/swatplus
- SWAT+ Editor source (`src/api/actions/import_weather.py`, `src/api/fileio/base.py`): https://github.com/swat-model/swatplus-editor
