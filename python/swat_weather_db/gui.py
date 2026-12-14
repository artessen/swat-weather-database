"""Tkinter interface mirroring the windows of the Access tool.

Home, Manage Stations Database, Manage Weather Database, Write Data to ArcSWAT Input
Files, SWAT WGEN Statistics, Help and About. Every window has the header buttons
(About, Home, Close), a body and a footer message line, as in the original.
"""
import tkinter as tk
import webbrowser
from pathlib import Path
from tkinter import filedialog, messagebox, ttk

from . import __version__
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
    "SWAT documentation page (ArcSWAT, SWAT+ and more)":
        "https://swat.tamu.edu/docs/",
    "SWAT Weather Database Tool, 2017 International SWAT Conference":
        "https://swat.tamu.edu/media/115723/e1-2-essenfelder.pdf",
}


class App(tk.Tk):
    def __init__(self, db_path=None):
        super().__init__()
        self.title(TITLE)
        self.geometry("820x560")
        self.db = None
        self.frame = None
        style = ttk.Style(self)
        style.configure("Big.TButton", padding=10, font=("TkDefaultFont", 11))
        style.configure("Title.TLabel", font=("TkDefaultFont", 16, "bold"))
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
        self.path = tk.StringVar(value=str(app.db.path) if app.db else "(none)")
        ttk.Label(db, textvariable=self.path).pack(side="left", fill="x", expand=True)
        ttk.Button(db, text="New...", command=self.new_db).pack(side="right", padx=2)
        ttk.Button(db, text="Open...", command=self.open_db).pack(side="right", padx=2)
        grid = ttk.Frame(self.body)
        grid.pack(expand=True)
        buttons = (("Manage Stations Database", StationsWindow),
                   ("Manage Weather Database", WeatherWindow),
                   ("ArcSWAT Input .txt Weather Files", ArcSWATWindow),
                   ("SWAT WGEN Statistics", WGENWindow),
                   ("Help", HelpWindow))
        for k, (txt, cls) in enumerate(buttons):
            ttk.Button(grid, text=txt, style="Big.TButton", width=34,
                       command=lambda c=cls: app.show(c)).grid(row=k, column=0, pady=4)
        ttk.Button(grid, text="Exit", style="Big.TButton", width=34,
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
            self.path.set(p)
            self.refresh()

    def new_db(self):
        p = filedialog.asksaveasfilename(title="Create weather database", defaultextension=".sqlite",
                                         initialfile="WeatherDatabase.sqlite",
                                         filetypes=[("SQLite database", "*.sqlite")])
        if p:
            self.app.open_db(p)
            self.path.set(p)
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
            tv.insert("", "end", values=[x.strftime("%m/%d/%Y") if hasattr(x, "strftime") else x for x in row])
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


class ArcSWATWindow(Window):
    heading = "Write Data to ArcSWAT Input Files"
    hello = "Select the SWAT version and the weather data, then generate the files."

    def __init__(self, app):
        super().__init__(app)
        f = ttk.Frame(self.body)
        f.pack(pady=30)
        ttk.Label(f, text="SWAT Version:").grid(row=0, column=0, sticky="e", pady=6)
        self.ver = ttk.Combobox(f, values=("2009", "2012"), width=8, state="readonly")
        self.ver.grid(row=0, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Weather Data:").grid(row=1, column=0, sticky="e", pady=6)
        self.var = ttk.Combobox(f, values=VARIABLES, width=8, state="readonly")
        self.var.grid(row=1, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Output folder:").grid(row=2, column=0, sticky="e", pady=6)
        self.out = tk.StringVar(value=str(app.out_dir))
        ttk.Entry(f, textvariable=self.out, width=50).grid(row=2, column=1, padx=6)
        ttk.Button(f, text="...", width=3, command=lambda: self.out.set(
            filedialog.askdirectory(initialdir=self.out.get()) or self.out.get())).grid(row=2, column=2)
        ttk.Button(f, text="Generate ArcSWAT .txt Files", style="Big.TButton",
                   command=self.run).grid(row=3, column=0, columnspan=3, pady=20)

    def run(self):
        ver, var = self.ver.get(), self.var.get()
        if not ver or not var:
            messagebox.showwarning(TITLE, "Please select the SWAT Version and the Weather Data.")
            return
        folder = Path(self.out.get()) / var
        if folder.exists() and not messagebox.askyesno(
                "Attention!", f"Folder {folder} already exists!\nWould you like to continue?\n"
                              "If so, any file inside this folder will be completely overwritten."):
            return
        try:
            folder, n = write_arcswat(self.app.db, var, self.out.get(), ver)
        except Exception as e:                         # noqa: BLE001
            self.say(str(e))
            messagebox.showerror("Error message!", str(e))
            return
        self.say("Done!")
        messagebox.showinfo("Success!", f"Done!\nFiles created:\n1 summary stations file named "
                                        f"'St{var}' and\n{n} weather station data files.")


class WGENWindow(Window):
    heading = "SWAT WGEN Statistics"
    hello = "Calculate the WGEN statistics of all stations from the stored weather data."

    def __init__(self, app):
        super().__init__(app)
        f = ttk.Frame(self.body)
        f.pack(pady=30)
        ttk.Label(f, text="WGEN File Name:").grid(row=0, column=0, sticky="e", pady=6)
        self.name = tk.StringVar(value="WGEN")
        ttk.Entry(f, textvariable=self.name, width=30).grid(row=0, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Output File Type:").grid(row=1, column=0, sticky="e", pady=6)
        self.ext = ttk.Combobox(f, values=(".csv", ".xlsx", ".txt"), width=8, state="readonly")
        self.ext.set(".csv")
        self.ext.grid(row=1, column=1, sticky="w", padx=6)
        ttk.Label(f, text="Output folder:").grid(row=2, column=0, sticky="e", pady=6)
        self.out = tk.StringVar(value=str(app.out_dir))
        ttk.Entry(f, textvariable=self.out, width=50).grid(row=2, column=1, padx=6)
        ttk.Button(f, text="...", width=3, command=lambda: self.out.set(
            filedialog.askdirectory(initialdir=self.out.get()) or self.out.get())).grid(row=2, column=2)
        ttk.Button(f, text="Calculate WGEN Data", style="Big.TButton",
                   command=self.run).grid(row=3, column=0, columnspan=3, pady=20)
        ttk.Label(self.body, justify="left", foreground="#555", text=(
            "RAIN_YRS is set to 10 for all stations. RAINHHMX is estimated as the mean over years of "
            "1/3 of the\nmaximum daily rainfall of the month. DEWPT holds the mean relative humidity "
            "(fraction), which SWAT accepts.")).pack()

    def run(self):
        path = Path(self.out.get()) / f"{self.name.get().strip() or 'WGEN'}{self.ext.get() or '.csv'}"
        if path.exists() and not messagebox.askyesno(
                "Attention!", f"File {path} already exists!\nWould you like to continue and overwrite it?"):
            return
        db = self.app.db
        for v in VARIABLES:
            if db.count(v) == 0:
                messagebox.showwarning("Warning!", f"Warning! Table {v} has no data.\n"
                                                   "WGEN Statistics for this variable will be set to zero.")
        self.say("Calculating the WGEN statistics...")
        try:
            df = compute_wgen(db)
            write_wgen(df, path)
        except Exception as e:                         # noqa: BLE001
            self.say(f"Error: {e}")
            messagebox.showerror("Error message!", str(e))
            return
        miss = int(df.iloc[:, 5:].isna().sum().sum())
        note = f" ({miss} values missing: not enough records for some station-months)" if miss else ""
        self.say(f"Done! File {path.name} successfully saved{note}.")
        messagebox.showinfo("Success!", f"Done!\nFile created: {path}")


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
            "Stores daily weather data for SWAT projects, writes ArcSWAT input .txt files and "
            "calculates\nthe WGEN weather generator statistics of all stations in one run.\n\n"
            "Port of the Microsoft Access tool (v0.18.03) by Arthur Hrast Essenfelder.\n"
            "Citation: Essenfelder, A. H. (2016). SWAT Weather Database: A Quick Guide.\n"
            "doi:10.13140/RG.2.1.4329.1927\n\nLicence: MIT")).pack(pady=30)


def main(db_path=None):
    App(db_path).mainloop()
