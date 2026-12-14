# SWAT+ version: assessment and plan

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

## Is a SWAT+ version worth it?

Yes, at low cost: the database, the import rules and the statistics are unchanged, only the writers are new. The Python port is the right base, since its storage and statistics are already separate from the interface.

## Plan

1. **SWAT+ observed weather writer** (`swatplus.py`). For each variable, write `<name>.pcp`, `.tmp`, `.slr`, `.hmd`, `.wnd`: line 1 a title, line 2 the header `nbyr tstep lat lon elev`, line 3 the values (nbyr = number of calendar years covered, tstep = 0 for daily), then `year jday value` lines (`year jday max min` for temperature). Write the entry files `pcp.cli` … `wnd.cli` (title, header `filename`, one file per line, sorted alphabetically). Fill date gaps with -99, because SWAT+ reads by year and Julian day and a missing day must be explicit. Check the exact field widths against an Editor-written example before release.
2. **SWAT+ WGN writer.** Reuse `compute_wgen` and rename the columns as in the table above. Offer both Editor layouts: one CSV (`name, lat, lon, elev, rain_yrs, tmp_max_ave1 …`) and two CSVs (stations plus monthly rows). Optionally write `weather-wgn.cli` directly for users who edit text inputs without the Editor.
3. **SWAT2012-format export for the Editor.** The existing ArcSWAT 2012 writer already produces this layout. Add the option to name the entry files as the Editor expects (`pcp.txt`, `tmp.txt`, `solar.txt`, `rh.txt`, `wind.txt` instead of `StPCP.txt` …).
4. **Interface.** Add a "Target model" choice (ArcSWAT 2009, ArcSWAT 2012, SWAT+) to the "Write input files" and "WGEN Statistics" windows. Nothing else changes.
5. **Improvements that matter more for SWAT+** (optional, each one switchable so that the Access results stay reproducible):
   - `pcp_hhr` from sub-daily rain when the station has it; the 1/3-of-daily-maximum estimate otherwise, and `rain_yrs` set to the number of years actually used;
   - `dew_ave` as dew point in °C when temperature and relative humidity are both available (Magnus formula), since the SWAT+ range for `dew_ave` (-50 to 25) suggests °C is the expected unit;
   - `wet_dry` with the conventional denominator (dry days preceding), with the Access definition kept as the default for reproducibility;
   - a minimum record length warning (for example fewer than 10 years per station-month).
6. **Tests.** Round trip: write SWAT+ files and the WGN CSV from the example data, import them into a fresh SWAT+ Editor project, and run a one-year simulation. Unit tests for date-gap filling, Julian days in leap years and the column mapping.

## Sources

- SWAT+ Editor documentation, Weather Stations and Weather Generator pages: https://swat-model.github.io/swatplus-editor-documentation/edit-inputs/weather/ and https://swat-model.github.io/swatplus-editor-documentation/edit-inputs/wgn/
- SWAT+ input documentation, `weather-wgn.cli` and the climate data files: https://swatplus.gitbook.io/io-docs/introduction-1/climate/weather-wgn.cli and the `pcp.cli`, `tmp.cli`, `hmd.cli`, `slr.cli`, `wnd.cli` pages in the same section
