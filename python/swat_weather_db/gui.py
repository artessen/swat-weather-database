"""Tkinter interface mirroring the windows of the Access tool.

Home, Manage Stations Database, Manage Weather Database, Write Data to ArcSWAT Input
Files, SWAT WGEN Statistics, Help and About. Every window has the header buttons
(About, Home, Close), a body and a footer message line, as in the original.
"""
import tkinter as tk
import tkinter.font as tkfont
import webbrowser
from pathlib import Path
from tkinter import filedialog, messagebox, ttk

from . import __version__, swatplus
from .arcswat import write_arcswat
from .database import VARIABLES, WeatherDatabase
from .wgen import compute_wgen, write_wgen

TITLE = "SWAT Weather Database"
DOCS = {
    "SWAT Weather Database Quick Guide (Access version)":
        "https://doi.org/10.13140/RG.2.1.4329.1927",
    "SWAT 2012 Input/Output Documentation":
        "https://swat.tamu.edu/media/69296/swat-io-documentation-2012.pdf",
    "SWAT 2009 Theoretical Documentation":
        "https://swat.tamu.edu/media/99192/swat2009-theory.pdf",
    "SWAT+ Editor documentation (weather and weather generator import)":
        "https://swat-model.github.io/swatplus-editor-documentation/",
    "SWAT+ input documentation (climate files)":
        "https://swatplus.gitbook.io/io-docs/introduction-1/climate/weather-wgn.cli",
    "SWAT documentation page (ArcSWAT, SWAT+ and more)":
        "https://swat.tamu.edu/docs/",
    "SWAT Weather Database Tool, 2017 International SWAT Conference":
        "https://swat.tamu.edu/media/115723/e1-2-essenfelder.pdf",
}


def _short(path):
    """Path for display, with the home folder shown as ~."""
    p, home = Path(path).resolve(), Path.home()
    return "~/" + str(p.relative_to(home)) if p.is_relative_to(home) else str(p)


class App(tk.Tk):
    def __init__(self, db_path=None):
        super().__init__()
        self.title(TITLE)
        self.geometry("820x560")
        self.db = None
        self.frame = None
        style = ttk.Style(self)
        if "clam" in style.theme_names():
            style.theme_use("clam")
        base = tkfont.nametofont("TkDefaultFont")
        size = base.cget("size")                 # negative = pixels, positive = points

        def grow(n):
            return size + n if size > 0 else size - n
        big = base.copy()
        big.configure(size=grow(1))
        title = base.copy()
        title.configure(size=grow(6), weight="bold")
        self._fonts = (big, title)          # keep references alive
        style.configure("Big.TButton", padding=10, font=big)
        style.configure("Title.TLabel", font=title)
        if db_path:
            self.open_db(db_path)
        self.show(HomeWindow)

    # Database...
    def open_db(self, path):
        if self.db:
            self.db.close()
        self.db = WeatherDatabase(path)

    def need_db(self):
        if self.db is None:
            messagebox.showwarning(TITLE, "Open or create a weather database on the Home window first.")
            return False
        return True

    @property
    def out_dir(self):
        return self.db.path.parent

    def show(self, cls, **kw):
        if cls is not HomeWindow and not self.need_db():
            return
        if self.frame:
            self.frame.destroy()
        self.frame = cls(self, **kw)
        self.frame.pack(fill="both", expand=True)


class Window(ttk.Frame):
    """Header (title and About/Home/Close), body, footer message line."""
    heading = ""
    hello = ""

    def __init__(self, app):
        super().__init__(app, padding=8)
        self.app = app
        head = ttk.Frame(self)
        head.pack(fill="x")
        ttk.Label(head, text=self.heading, style="Title.TLabel").pack(side="left")
        for txt, cmd in (("Close", self.close), ("Home", lambda: app.show(HomeWindow)),
                         ("About", lambda: app.show(AboutWindow))):
            ttk.Button(head, text=txt, command=cmd).pack(side="right", padx=2)
        self.tools = ttk.Frame(self)
        self.tools.pack(fill="x", pady=(6, 0))
        ttk.Separator(self).pack(fill="x", pady=6)
        self.body = ttk.Frame(self)
        self.body.pack(fill="both", expand=True)
        self.msg = tk.StringVar(value=self.hello)
        ttk.Separator(self).pack(fill="x", pady=4)
        ttk.Label(self, textvariable=self.msg, foreground="#1f4e79").pack(fill="x")

    def close(self):
        self.app.show(HomeWindow) if not isinstance(self, HomeWindow) else self.app.destroy()

    def say(self, text):
        self.msg.set(text)
        self.update_idletasks()

    def tool(self, text, cmd):
        ttk.Button(self.tools, text=text, command=cmd).pack(side="left", padx=2)


class HomeWindow(Window):
    heading = TITLE
    hello = "Hello! Please open a weather database and select an operation."

    def __init__(self, app):
        super().__init__(app)
        db = ttk.LabelFrame(self.body, text="Weather database (SQLite)", padding=6)
        db.pack(fill="x", pady=4)
        self.path = tk.StringVar(value=_short(app.db.path) if app.db else "(none)")
        ttk.Label(db, textvariable=self.path).pack(side="left", fill="x", expand=True)
        ttk.Button(db, text="New...", command=self.new_db).pack(side="right", padx=2)
        ttk.Button(db, text="Open...", command=self.open_db).pack(side="right", padx=2)
        grid = ttk.Frame(self.body)
        grid.pack(expand=True)
        buttons = (("Manage Stations Database", StationsWindow),
                   ("Manage Weather Database", WeatherWindow),
                   ("Weather Input Files (ArcSWAT / SWAT+)", ArcSWATWindow),
                   ("SWAT WGEN Statistics", WGENWindow),
                   ("Help", HelpWindow))
        for k, (txt, cls) in enumerate(buttons):
            ttk.Button(grid, text=txt, style="Big.TButton", width=40,
                       command=lambda c=cls: app.show(c)).grid(row=k, column=0, pady=4)
        ttk.Button(grid, text="Exit", style="Big.TButton", width=40,
                   command=app.destroy).grid(row=len(buttons), column=0, pady=(14, 4))
        self.refresh()

    def refresh(self):
        if self.app.db:
            n = {t: self.app.db.count(t) for t in ("stations",) + VARIABLES}
            self.say("Database open: " + ", ".join(f"{k} {v:,}" for k, v in n.items()))

    def open_db(self):
        p = filedialog.askopenfilename(title="Open weather database",
                                       filetypes=[("SQLite database", "*.sqlite *.db"), ("All", "*")])
        if p:
            self.app.open_db(p)
            self.path.set(_short(p))
            self.refresh()

    def new_db(self):
        p = filedialog.asksaveasfilename(title="Create weather database", defaultextension=".sqlite",
                                         initialfile="WeatherDatabase.sqlite",
                                         filetypes=[("SQLite database", "*.sqlite")])
        if p:
            self.app.open_db(p)
            self.path.set(_short(p))
            self.refresh()


class TableView(ttk.Frame):
    """Read-only grid of a DataFrame (first max_rows rows)."""

    def __init__(self, master, df, max_rows=5000):
        super().__init__(master)
        cols = list(df.columns)
        tv = ttk.Treeview(self, columns=cols, show="headings")
        for c in cols:
            tv.heading(c, text=c)
            tv.column(c, width=110, anchor="w")
        for row in df.head(max_rows).itertuples(index=False):
            tv.insert("", "end", values=[x.strftime("%m/%d/%Y") if hasattr(x, "strftime")
                                         else "" if x is None or x != x else x for x in row])
        ys = ttk.Scrollbar(self, orient="vertical", command=tv.yview)
        xs = ttk.Scrollbar(self, orient="horizontal", command=tv.xview)
        tv.configure(yscrollcommand=ys.set, xscrollcommand=xs.set)
        tv.grid(row=0, column=0, sticky="nsew")
        ys.grid(row=0, column=1, sticky="ns")
        xs.grid(row=1, column=0, sticky="ew")
        self.rowconfigure(0, weight=1)
        self.columnconfigure(0, weight=1)


class _DataWindow(Window):
    """Shared import/update/export/delete logic for stations and weather windows."""

    def table(self):
        raise NotImplementedError

    def show_table(self, df):
        if hasattr(self, "view"):
            self.view.destroy()
        self.view = TableView(self.body, df)
        self.view.pack(fill="both", expand=True)

    def export(self, ext):
        t = self.table()
        if not t:
            return
        p = filedialog.asksaveasfilename(defaultextension=ext, initialdir=self.app.out_dir,
                                         initialfile=f"{t}{ext}", filetypes=[(ext, f"*{ext}")])
        if p:
            self.say("Exporting the selected database.")
            n = self.app.db.export(t, p)
            self.say(f"Done! {n:,} records exported to {p}")

    def load(self, update):
        t = self.table()
        if not t:
            return
        p = filedialog.askopenfilename(title="Please select the path and the file to be used as input",
                                       filetypes=[("Text files", "*.csv *.txt"), ("All", "*")])
        if not p:
            return
        header = messagebox.askyesno("Attention!", "Does the selected file has header on the first row?")
        self.say(("Updating" if update else "Importing") + " the selected database. This might take a while.")
        try:
            if t == "stations":
                n, refused = self.app.db.import_stations(p, header, update), 0
            else:
                n, refused = self.app.db.import_weather(t, p, header, update)
        except Exception as e:                         # noqa: BLE001 (reported to the user)
            self.say(f"Error: {e}")
            messagebox.showerror("Error message!", str(e))
            return
        extra = f", {refused:,} records refused (station code not in the stations table)" if refused else ""
        self.say(f"Done! {n:,} records {'updated' if update else 'imported'}{extra}.")

    def delete(self):
        t = self.table()
        if t and messagebox.askyesno("Attention!", f"Delete ALL records of {t}? This cannot be undone."):
            try:
                self.app.db.delete_all(t)
                self.say(f"Deleting the selected database. Done: {t} is empty.")
            except ValueError as e:
                messagebox.showerror("Error message!", str(e))


class StationsWindow(_DataWindow):
    heading = "Manage Stations Database"
    hello = "Hello! Please select what operation would you like to perform with the stored station database."

    def __init__(self, app):
        super().__init__(app)
        for txt, cmd in (("Export .xlsx", lambda: self.export(".xlsx")),
                         ("Export .csv", lambda: self.export(".csv")),
                         ("Import stations", lambda: self.load(False)),
                         ("Update stations", lambda: self.load(True)),
                         ("Delete all", self.delete)):
            self.tool(txt, cmd)
        self.show_table(app.db.stations())

    def table(self):
        return "stations"

    def load(self, update):
        super().load(update)
        self.show_table(self.app.db.stations())

    def delete(self):
        super().delete()
        self.show_table(self.app.db.stations())


class WeatherWindow(_DataWindow):
    heading = "Manage Weather Database"
    hello = "Hello! Please select the desired Weather Data."

    def __init__(self, app):
        super().__init__(app)
        ttk.Label(self.tools, text="Weather Data:").pack(side="left")
        self.var = ttk.Combobox(self.tools, values=VARIABLES, width=6, state="readonly")
        self.var.pack(side="left", padx=(2, 10))
        for txt, cmd in (("View", self.view_all), ("View by station", self.view_station),
                         ("Export .xlsx", lambda: self.export(".xlsx")),
                         ("Export .csv", lambda: self.export(".csv")),
                         ("Import", lambda: self.load(False)), ("Update", lambda: self.load(True)),
                         ("Delete all", self.delete)):
            self.tool(txt, cmd)

    def table(self):
        if not self.var.get():
            messagebox.showwarning(TITLE, "Please select the desired Weather Data.")
        return self.var.get()

    def view_all(self):
        if self.table():
            self.say("Opening the selected database.")
            df = self.app.db.weather(self.var.get())
            self.show_table(df)
            self.say(f"{len(df):,} records" + (" (first 5,000 shown)" if len(df) > 5000 else ""))

    def view_station(self):
        if not self.table():
            return
        win = tk.Toplevel(self)
        win.title("Station Name")
        ttk.Label(win, text="Station Name (blank for all stations):").pack(padx=8, pady=6)
        names = [""] + sorted(self.app.db.stations()["Station Name"].astype(str))
        cb = ttk.Combobox(win, values=names)
        cb.pack(padx=8)

        def ok():
            name = cb.get().strip() or None
            win.destroy()
            df = self.app.db.weather(self.var.get(), name)
            self.show_table(df)
            self.say(f"{len(df):,} records" + (f" for station {name}" if name else ""))
        ttk.Button(win, text="OK", command=ok).pack(pady=8)


TARGETS = ("ArcSWAT 2012", "ArcSWAT 2009", "SWAT+")
WGEN_TARGETS = {"SWAT 2012 WGEN table (ArcSWAT)": "swat2012",
                "SWAT+ Editor, one CSV file": "one_csv",
                "SWAT+ Editor, two CSV files": "two_csv",
                "SWAT+ weather-wgn.cli (text input)": "cli"}


def _folder_row(frame, row, var):
    ttk.Label(frame, text="Output folder:").grid(row=row, column=0, sticky="e", pady=6)
    ttk.Entry(frame, textvariable=var, width=50).grid(row=row, column=1, padx=6)
    ttk.Button(frame, text="...", width=3, command=lambda: var.set(
        filedialog.askdirectory(initialdir=var.get()) or var.get())).grid(row=row, column=2)


class ArcSWATWindow(Window):
    heading = "Write Weather Input Files"
    hello = "Select the target model and the weather data, then generate the files."

    def __init__(self, app):
        super().__init__(app)
        f = ttk.Frame(self.body)
        f.pack(pady=30)
        ttk.Label(f, text="Target model:").grid(row=0, column=0, sticky="e", pady=6)
        self.ver = ttk.Combobox(f, values=TARGETS, width=14, state="readonly")
        self.ver.grid(row=0, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Weather Data:").grid(row=1, column=0, sticky="e", pady=6)
        self.var = ttk.Combobox(f, values=VARIABLES + ("ALL",), width=8, state="readonly")
        self.var.grid(row=1, column=1, sticky="w", padx=6)
        self.out = tk.StringVar(value=str(app.out_dir))
        _folder_row(f, 2, self.out)
        ttk.Button(f, text="Generate Weather Input Files", style="Big.TButton",
                   command=self.run).grid(row=3, column=0, columnspan=3, pady=20)
        ttk.Label(self.body, justify="left", foreground="#555", text=(
            "ArcSWAT: folder <VAR> with St<VAR>.txt and <Station Name>_<VAR>.txt (as the Access tool).\n"
            "SWAT+: folder swatplus_weather with <Station Name>.pcp/.tmp/.slr/.hmd/.wnd and pcp.cli ... wnd.cli,\n"
            "for the SWAT+ Editor import 'SWAT+ format'. With ALL, weather-sta.cli is also written.")).pack()

    def run(self):
        target, var = self.ver.get(), self.var.get()
        if not target or not var:
            messagebox.showwarning(TITLE, "Please select the target model and the Weather Data.")
            return
        db = self.app.db
        variables = [v for v in VARIABLES if db.count(v)] if var == "ALL" else [var]
        plus = target == "SWAT+"
        folders = [Path(self.out.get()) / ("swatplus_weather" if plus else v) for v in variables]
        existing = sorted({str(p) for p in folders if p.exists()})
        if existing and not messagebox.askyesno(
                "Attention!", "Folder " + ", ".join(existing) + " already exists!\nWould you like to "
                "continue?\nIf so, files with the same names will be overwritten."):
            return
        done = []
        try:
            for v, folder in zip(variables, folders):
                self.say(f"Writing {v}...")
                if plus:
                    _, names = swatplus.write_observed(db, v, folder)
                    done.append(f"{v.lower()}.cli and {len(names)} station files")
                else:
                    _, n = write_arcswat(db, v, self.out.get(), target.split()[-1])
                    done.append(f"St{v}.txt and {n} station files")
            if plus and var == "ALL":
                swatplus.write_stations_cli(db, folders[0])
                done.append("weather-sta.cli")
        except Exception as e:                         # noqa: BLE001
            self.say(str(e))
            messagebox.showerror("Error message!", str(e))
            return
        warn = swatplus.check_for_swatplus(db) if plus else []
        self.say("Done!" + (" " + warn[0] if warn else ""))
        messagebox.showinfo("Success!", "Done!\nFiles created:\n" + "\n".join(done) +
                            ("\n\nWarnings:\n" + "\n".join(warn) if warn else ""))


class WGENWindow(Window):
    heading = "SWAT WGEN Statistics"
    hello = "Calculate the WGEN statistics of all stations from the stored weather data."

    def __init__(self, app):
        super().__init__(app)
        f = ttk.Frame(self.body)
        f.pack(pady=30)
        ttk.Label(f, text="Target:").grid(row=0, column=0, sticky="e", pady=6)
        self.target = ttk.Combobox(f, values=tuple(WGEN_TARGETS), width=36, state="readonly")
        self.target.set(next(iter(WGEN_TARGETS)))
        self.target.grid(row=0, column=1, sticky="w", padx=6)
        self.target.bind("<<ComboboxSelected>>", self._sync)
        ttk.Label(f, text="WGEN File Name:").grid(row=1, column=0, sticky="e", pady=6)
        self.name = tk.StringVar(value="WGEN")
        ttk.Entry(f, textvariable=self.name, width=30).grid(row=1, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Output File Type:").grid(row=2, column=0, sticky="e", pady=6)
        self.ext = ttk.Combobox(f, values=(".csv", ".xlsx", ".txt"), width=8, state="readonly")
        self.ext.set(".csv")
        self.ext.grid(row=2, column=1, sticky="w", padx=6)
        self.out = tk.StringVar(value=str(app.out_dir))
        _folder_row(f, 3, self.out)
        ttk.Button(f, text="Calculate WGEN Data", style="Big.TButton",
                   command=self.run).grid(row=4, column=0, columnspan=3, pady=20)
        ttk.Label(self.body, justify="left", foreground="#555", text=(
            "RAIN_YRS (rain_yrs) is set to 10 for all stations. RAINHHMX (pcp_hhr) is estimated as the mean over\n"
            "years of 1/3 of the maximum daily rainfall of the month. DEWPT (dew_ave) holds the mean relative\n"
            "humidity (fraction), which SWAT and SWAT+ accept in place of dew point.")).pack()

    def _sync(self, _=None):
        mode = WGEN_TARGETS[self.target.get()]
        if mode == "cli":
            self.name.set("weather-wgn")
            self.ext.set(".cli")
            self.ext.configure(state="disabled")
        else:
            default = "WGEN" if mode == "swat2012" else "WGN_swatplus"
            if self.name.get() in ("weather-wgn", "WGEN", "WGN_swatplus"):
                self.name.set(default)
            self.ext.configure(state="readonly" if mode == "swat2012" else "disabled")
            self.ext.set(".csv" if mode != "swat2012" else self.ext.get().replace(".cli", ".csv"))

    def run(self):
        mode = WGEN_TARGETS[self.target.get()]
        ext = ".cli" if mode == "cli" else (self.ext.get() or ".csv") if mode == "swat2012" else ".csv"
        path = Path(self.out.get()) / f"{self.name.get().strip() or 'WGEN'}{ext}"
        targets = ([path.with_name(f"{path.stem}_stations.csv"), path.with_name(f"{path.stem}_monthly.csv")]
                   if mode == "two_csv" else [path])
        if any(p.exists() for p in targets) and not messagebox.askyesno(
                "Attention!", f"File {targets[0]} already exists!\nWould you like to continue and overwrite it?"):
            return
        db = self.app.db
        for v in VARIABLES:
            if db.count(v) == 0:
                messagebox.showwarning("Warning!", f"Warning! Table {v} has no data.\n"
                                                   "WGEN Statistics for this variable will be set to zero.")
        self.say("Calculating the WGEN statistics...")
        try:
            df = compute_wgen(db)
            files = [write_wgen(df, path)] if mode == "swat2012" else swatplus.write_wgn(df, path, mode)
        except Exception as e:                         # noqa: BLE001
            self.say(f"Error: {e}")
            messagebox.showerror("Error message!", str(e))
            return
        warn = swatplus.check_for_swatplus(db, df) if mode != "swat2012" else []
        miss = int(df.iloc[:, 5:].isna().sum().sum())
        note = f" ({miss} values missing: not enough records for some station-months)" if miss else ""
        self.say(f"Done! {', '.join(Path(p).name for p in files)} saved{note}.")
        messagebox.showinfo("Success!", "Done!\nFile created: " + "\n".join(map(str, files)) +
                            ("\n\nWarnings:\n" + "\n".join(warn) if warn else ""))


class HelpWindow(Window):
    heading = "Help"
    hello = "Documents that may be helpful while using the Weather Database (opened in the browser)."

    def __init__(self, app):
        super().__init__(app)
        f = ttk.Frame(self.body)
        f.pack(pady=30)
        for k, (txt, url) in enumerate(DOCS.items()):
            ttk.Button(f, text=txt, width=50, command=lambda u=url: webbrowser.open(u)).grid(row=k, pady=4)


class AboutWindow(Window):
    heading = "About"

    def __init__(self, app):
        super().__init__(app)
        ttk.Label(self.body, justify="left", text=(
            f"{TITLE}, Python version {__version__}\n\n"
            "Stores daily weather data for SWAT and SWAT+ projects, writes the ArcSWAT and SWAT+\n"
            "weather input files and calculates the weather generator statistics of all stations in one run.\n\n"
            "Port of the Microsoft Access tool (v0.18.03) by Arthur Hrast Essenfelder.\n"
            "Citation: Essenfelder, A. H. (2016). SWAT Weather Database: A Quick Guide.\n"
            "doi:10.13140/RG.2.1.4329.1927\n\nLicence: MIT")).pack(pady=30)


def main(db_path=None):
    App(db_path).mainloop()
