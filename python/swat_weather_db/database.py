"""SQLite storage for the SWAT Weather Database (replaces WeatherDatabase_be.accdb).

The schema mirrors the Access back-end: one stations table and five daily weather
tables keyed on (Date, Station), with Station referencing the station code. Import
adds new records only, update overwrites matching records only, delete empties a
table, exactly as the buttons of the Access forms did.
"""
import csv
import sqlite3
from datetime import date, datetime
from pathlib import Path

import pandas as pd

VARIABLES = ("HMD", "PCP", "SLR", "TMP", "WND")
VALUE_FIELDS = {"HMD": ("HMD",), "PCP": ("PCP",), "SLR": ("SLR",),
                "TMP": ("TMPmax", "TMPmin"), "WND": ("WND",)}
STATION_FIELDS = ("Station Code", "Station Name", "Latitude", "Longitude", "Elevation",
                  "Station Description", "Other Information")
MISSING = -99.0

_SCHEMA = """
CREATE TABLE IF NOT EXISTS tblStations (
    "Station Code" TEXT PRIMARY KEY NOT NULL,
    "Station Name" TEXT NOT NULL,
    "Latitude" REAL NOT NULL,
    "Longitude" REAL NOT NULL,
    "Elevation" REAL NOT NULL,
    "Station Description" TEXT,
    "Other Information" TEXT
);
""" + "".join(f"""
CREATE TABLE IF NOT EXISTS {v} (
    "Date" TEXT NOT NULL,
    "Station" TEXT NOT NULL REFERENCES tblStations("Station Code"),
    {", ".join(f'"{f}" REAL NOT NULL' for f in VALUE_FIELDS[v])},
    PRIMARY KEY ("Date", "Station")
);
""" for v in VARIABLES)


def parse_date(text):
    """Dates as in the Access tool (U.S. mm/dd/yyyy); ISO yyyy-mm-dd is also accepted."""
    text = str(text).strip().split(" ")[0]
    for fmt in ("%m/%d/%Y", "%Y-%m-%d", "%m/%d/%y"):
        try:
            return datetime.strptime(text, fmt).date()
        except ValueError:
            pass
    raise ValueError(f"unrecognised date: {text!r} (expected mm/dd/yyyy)")


class WeatherDatabase:
    """A SWAT Weather Database stored in one SQLite file."""

    def __init__(self, path):
        self.path = Path(path)
        self.con = sqlite3.connect(self.path)
        self.con.execute("PRAGMA foreign_keys = ON")
        self.con.executescript(_SCHEMA)
        self.con.commit()

    def close(self):
        self.con.close()

    # Reading...
    def count(self, table):
        return self.con.execute(f'SELECT COUNT(*) FROM "{self._table(table)}"').fetchone()[0]

    def stations(self):
        return pd.read_sql_query('SELECT * FROM tblStations ORDER BY "Station Code"', self.con)

    def weather(self, variable, station_name=None):
        """Daily records of one variable ordered by Date and Station (qryFilter<VAR>).
        With station_name, only that station (the 'view by station' button)."""
        v = self._var(variable)
        sql = f'SELECT w.* FROM {v} w'
        par = ()
        if station_name:
            sql += ' JOIN tblStations s ON s."Station Code" = w.Station WHERE s."Station Name" = ?'
            par = (station_name,)
        df = pd.read_sql_query(sql, self.con, params=par)
        df["Date"] = pd.to_datetime(df["Date"])
        return df.sort_values(["Date", "Station"], kind="stable").reset_index(drop=True)

    # Writing...
    def import_stations(self, path, header=True, update=False):
        """Import (new codes only) or update (existing codes only) stations from .csv/.txt.
        Returns the number of records written."""
        rows = self._read_delimited(path, header, STATION_FIELDS)
        recs = []
        for r in rows:
            rec = [str(r[0]).strip(), str(r[1]).strip(), float(r[2]), float(r[3]), float(r[4]),
                   (r[5] or None) if len(r) > 5 else None, (r[6] or None) if len(r) > 6 else None]
            recs.append(rec)
        before = self.con.total_changes
        cur = self.con.cursor()
        if update:
            cur.executemany('UPDATE tblStations SET "Station Name"=?, "Latitude"=?, "Longitude"=?, '
                            '"Elevation"=?, "Station Description"=?, "Other Information"=? '
                            'WHERE "Station Code"=?', [r[1:] + [r[0]] for r in recs])
        else:
            cur.executemany('INSERT OR IGNORE INTO tblStations VALUES (?,?,?,?,?,?,?)', recs)
        self.con.commit()
        return self.con.total_changes - before

    def import_weather(self, variable, path, header=True, update=False):
        """Import (new Date-Station pairs only) or update (existing pairs only) daily data.
        Records whose station is not in the stations table are refused, as in Access.
        Returns (written, refused)."""
        v = self._var(variable)
        fields = ("Date", "Station") + VALUE_FIELDS[v]
        rows = self._read_delimited(path, header, fields)
        codes = set(self.stations()["Station Code"])
        recs, refused = [], 0
        for r in rows:
            st = str(r[1]).strip()
            if st not in codes:
                refused += 1
                continue
            recs.append([parse_date(r[0]).isoformat(), st] + [float(x) for x in r[2:2 + len(fields) - 2]])
        before = self.con.total_changes
        cur = self.con.cursor()
        if update:
            sets = ", ".join(f'"{f}"=?' for f in VALUE_FIELDS[v])
            cur.executemany(f'UPDATE {v} SET {sets} WHERE "Date"=? AND "Station"=?',
                            [r[2:] + r[:2] for r in recs])
        else:
            ph = ",".join("?" * len(fields))
            cur.executemany(f"INSERT OR IGNORE INTO {v} VALUES ({ph})", recs)
        self.con.commit()
        return self.con.total_changes - before, refused

    def delete_all(self, table):
        t = self._table(table)
        if t == "tblStations":
            for v in VARIABLES:
                if self.count(v):
                    raise ValueError(f"table {v} still references stations: delete it first")
        self.con.execute(f'DELETE FROM "{t}"')
        self.con.commit()

    def export(self, table, path):
        """Export a table to .csv or .xlsx (the Access .xls format is not supported)."""
        t = self._table(table)
        df = self.stations() if t == "tblStations" else self.weather(t)
        if "Date" in df:
            df["Date"] = df["Date"].dt.strftime("%m/%d/%Y")
        path = Path(path)
        if path.suffix.lower() == ".xlsx":
            df.to_excel(path, index=False)
        elif path.suffix.lower() in (".csv", ".txt"):
            df.to_csv(path, index=False)
        else:
            raise ValueError("export format must be .csv, .txt or .xlsx")
        return len(df)

    # Helpers...
    @staticmethod
    def _var(variable):
        v = str(variable).upper()
        if v not in VARIABLES:
            raise ValueError(f"weather data must be one of {VARIABLES}")
        return v

    def _table(self, table):
        return "tblStations" if str(table).lower() in ("stations", "tblstations") else self._var(table)

    @staticmethod
    def _read_delimited(path, header, fields):
        with open(path, newline="", encoding="utf-8-sig") as f:
            sample = f.read(4096)
            f.seek(0)
            try:
                dialect = csv.Sniffer().sniff(sample, delimiters=",;\t")
            except csv.Error:
                dialect = csv.excel
            rows = [r for r in csv.reader(f, dialect) if any(c.strip() for c in r)]
        if header and rows:
            head = [h.strip() for h in rows[0]]
            rows = rows[1:]
            if set(fields[:2]) <= set(head):     # map by column name, else by position
                idx = [head.index(fl) if fl in head else None for fl in fields]
                rows = [[r[i] if i is not None and i < len(r) else "" for i in idx] for r in rows]
        return rows


def to_date(d):
    return d if isinstance(d, date) else parse_date(d)
