# SWAT+ version: test plan

The SWAT+ outputs are checked at four levels, from cheap and automatic to a full model run. Levels 1 and 2 run in the test suite (`python -m pytest tests` in `python/`); levels 3 and 4 need the SWAT+ Editor and the SWAT+ executable and are run by hand before a release.

## Level 1: statistics (automatic, done)

The SWAT+ WGN values are the SWAT 2012 WGEN statistics under new names, so they inherit the regression test against the Access tool: `tests/test_port.py` reproduces the WGEN table that Access v0.16 wrote for the example data (2 stations, 1979-2010), all 346 values.

## Level 2: file formats read back as SWAT+ reads them (automatic, done)

`tests/test_swatplus.py` reads every output the way the SWAT+ model or Editor code reads it:

| Output | Check | Reader it imitates |
|---|---|---|
| `<station>.tmp` | title, header, station line `nbyr tstep lat lon elev` (32, 0, 32.94, -95.93, 141), 11,688 data lines, first line `1979 1 -2.269 -6.37`, 366 days in 1980, `nbyr` at least the number of years | `cli_tmeas.f90` (list-directed) |
| `<station>.pcp` with a date gap | gap days present as -99, year boundary and leap day correct (`2000 366`), `nbyr` = 2 | `cli_pmeas.f90` |
| `tmp.cli` | title, `filename`, names sorted case-insensitively | Editor `import_weather.py` |
| WGN one CSV | 2 rows × 173 columns, first columns `name, lat, lon, elev, rain_yrs, tmp_max_ave1, tmp_min_ave1`, value at the Editor's positional index equals the computed statistic | Editor `WgnImport.add_wgn_stations_sf` |
| WGN two CSVs | station columns `id, name, lat, lon, elev, rain_yrs`; monthly columns start `id, wgn_id, month, tmp_max_ave`; 24 monthly rows | Editor `fileio.read_csv_file` (positional, table-field order) |
| `weather-wgn.cli` | station line `name lat lon elev rain_yrs`, then header and 12 lines of 14 values | `cli_wgnread.f90` |
| `weather-sta.cli` | one row per station linking WGN and the five observed files, `null` for `wnd_dir` and `atmo_dep` | `cli_staread.f90` |

## Level 3: import into the SWAT+ Editor (manual, to do on Windows)

The Editor is released for Windows only (v4.1.0), so this level needs a Windows machine.

Set-up: a small SWAT+ project (for example the Editor's Ames or Osu reference project, or a QSWAT+ project on any small watershed), and the example data of `access/ExInputs/` loaded in a new weather database.

1. Write the SWAT+ observed files (target SWAT+, Weather Data ALL) and the WGN one-CSV and two-CSV files.
2. In the Editor, import the WGN one-CSV file. Check that 2 weather generators appear with the expected coordinates, and spot-check January and July `tmp_max_ave`, `pcp_ave`, `wet_dry` and `dew_ave` against the WGEN table. Repeat with the two-CSV files in a copy of the project.
3. Import the observed weather (SWAT+ format) from `swatplus_weather/`. Check that the Editor creates 2 weather stations, links all five variables, reports no warnings in `__warnings.txt`, and sets the simulation period to 1979-2010.
4. Write the inputs from the Editor and compare its `weather-wgn.cli` and one observed file with the files from this tool: values must agree to the printed precision.

Pass criteria: no import error or warning, station count and coordinates right, every spot-checked value within 1e-5.

## Level 4: SWAT+ model run (scripted, done for SWAT+ 62.0.1)

Run with `python tests/run_swatplus_model_test.py <swatplus executable> <refdata/Osu_1hru folder> <work dir>`. Steps 1 and 2 below pass: see `docs/test_runs/2026-12-14_swatplus-62.0.1_Osu_1hru.md`. Step 2 showed that SWAT+ generates wind speed about 10 % below `wnd_ave` (a property of its wind generator), so the wind criterion is to be read against Γ(1.3) × `wnd_ave`. Steps 3 and 4 remain to do.

1. Run SWAT+ for 1979-2010 with the observed weather. Compare basin daily precipitation and maximum and minimum temperature in the daily basin water-balance and weather output with the input series of the station that serves the basin: they must match on every day, and the days set to -99 must be generated values, not 0.
2. Run SWAT+ with weather generated from the WGN statistics only (observed files removed from `weather-sta.cli`, set to `sim`) for 30 years. Compare the simulated monthly means of precipitation, wet days, maximum and minimum temperature, solar radiation and wind speed with the observed monthly means. Expected: monthly precipitation totals within about 10 %, temperatures within about 0.5 °C, wet-day counts within about 1 day. The weather generator is stochastic, so larger deviations in single months are not a failure; a systematic bias across months is.
3. Repeat step 2 with the `weather-wgn.cli` written by this tool placed directly in the TxtInOut folder, to confirm the text-input path gives the same result as the Editor path.
4. Edge cases:
   - relative humidity stored in percent instead of a fraction: the tool must warn, and SWAT+ must then read `dew_ave` as dew point;
   - a station with one variable missing entirely: `weather-sta.cli` must show `sim` for it and the run must generate that variable;
   - a station with fewer than 3 years of data: WGN values computed, and empty values flagged by the tool before import;
   - station names with spaces or hyphens: file names sanitised, and Editor import still links them.

## Reporting

Record each manual run in `docs/test_runs/` with the SWAT+ and Editor versions, the project used, the pass or fail of each check, and the comparison tables of level 4.
