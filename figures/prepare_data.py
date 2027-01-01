#!/usr/bin/env python3
"""Collect everything the figure scripts need into small .mat files.

    python3 prepare_data.py RAWDIR

RAWDIR is the folder filled by fetch_raw.sh (final and time-evolution
snapshots, plus the surface heat flux of the 5 km and two-fissure runs and the
statistics of the 5 km runs). The
statistics and surface heat flux of the 10-40 km runs are read from
../pooneh_cases and ../pooneh_surface_heatflux.

Writes temperature_fields.mat, runs.mat, two_fissures.mat and ideal_scaling.mat
to data/.
"""
import pathlib
import re
import sys
import zlib

import numpy as np
import pyvista as pv
from scipy.io import savemat

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = HERE / "data"
THICKNESS = (5, 10, 20, 30, 40)     # km
LOGMU = (13, 14, 15)


def read_field(folder):
    """Temperature on the regular grid of output points, y increasing."""
    parts = [pv.read(f) for f in sorted(folder.glob("*.vtu"))]
    pts = np.vstack([p.points[:, :2] for p in parts]).astype(float)
    temp = np.concatenate([p.point_data["T"] for p in parts])
    time = float(parts[0].field_data["TIME"][0])
    height = pts[:, 1].max()
    key = np.round(pts / height * 1e5).astype(int)
    xs, ix = np.unique(key[:, 0], return_inverse=True)
    ys, iy = np.unique(key[:, 1], return_inverse=True)
    grid = np.full((ys.size, xs.size), np.nan, dtype=np.float32)
    grid[iy, ix] = temp
    if np.isnan(grid).any():
        raise ValueError(f"{folder}: points are not on a regular grid")
    return dict(x=xs * height / 1e5, y=ys * height / 1e5, T=grid,
                time_yr=time)


def read_statistics(path):
    """Columns: time (yr), step (yr), vmax (m/yr), left and top flux (W/m)."""
    rows = []
    with open(path) as fh:
        for line in fh:
            if line[0] != "#":
                w = line.split()
                rows.append((w[1], w[2], w[11], w[16], w[19]))
    return np.array(rows, dtype=float)


def summarize(stats, n=1500):
    """Thin the time series; average over the last third, weighted by step."""
    t, dt, vmax, left, top = stats.T
    late = t >= t[-1] * 2 / 3
    mean = lambda q: np.average(q[late], weights=dt[late])
    pick = np.unique(np.searchsorted(t, np.linspace(0, t[-1], n)))
    pick = np.unique(np.r_[np.arange(min(200, t.size)), pick])
    pick = pick[pick < t.size]
    return dict(time_yr=t[pick], fissure_flux=-left[pick], vmax_mean=mean(vmax),
                fissure_flux_mean=-mean(left), top_flux_mean=mean(top),
                end_time_yr=t[-1])


def surface_flux_file(raw, h, mu):
    if h == 5:
        return raw / f"5km_{mu}30_fissure" / "heat_flux_top.txt"
    folder = ROOT / "pooneh_surface_heatflux"
    first = folder / f"heat_flux_{h}km_{mu}30.txt"
    return first if first.exists() else folder / f"{h}km_{mu}30_heat_top.txt"


def marker_series(pdf):
    """Data points of a matplotlib figure, from its vector coordinates.

    The model output behind the idealized scaling figure was not kept, so the
    values are recovered from combined_scaling_tdepv-*.pdf, where marker
    positions are stored to about 1e-10 pt.
    """
    data = pdf.read_bytes()
    text = max((zlib.decompress(m[1]) for m in
                re.finditer(rb"stream\r?\n(.*?)endstream", data, re.S)
                if m[1][:1] == b"x"), key=len).decode("latin1")
    series, box, x, y = [], None, 0.0, 0.0
    num = r"(-?[\d.]+)"
    for line in text.splitlines():
        clip = re.match(rf"(?:Q )?q {num} {num} {num} {num} re W n", line)
        if clip:
            box = tuple(map(float, clip.groups()))
        elif line == "q":
            series.append((box, []))
            x = y = 0.0
        move = re.match(rf"1 0 0 1 {num} {num} cm /M\d+ Do", line)
        if move and series:
            x, y = x + float(move[1]), y + float(move[2])
            series[-1][1].append((x, y))
    return [(b, np.array(p)) for b, p in series if len(p) > 3]


def main():
    raw = pathlib.Path(sys.argv[1])
    OUT.mkdir(exist_ok=True)

    fields = {}
    for folder in sorted(p for p in raw.iterdir() if p.is_dir()):
        fields["f_" + folder.name] = read_field(folder)
    savemat(OUT / "temperature_fields.mat", fields, do_compression=True)

    runs = []
    for h in THICKNESS:
        for mu in LOGMU:
            stats = (raw / f"5km_{mu}30_fissure" / "statistics" if h == 5 else
                     ROOT / "pooneh_cases" / f"{h}km_{mu}30_statistics.csv")
            surf = np.loadtxt(surface_flux_file(raw, h, mu))
            surf = surf[np.argsort(surf[:, 0])]
            runs.append(dict(h_km=float(h), log10_mu=float(mu),
                             surface_x=surf[:, 0], surface_flux=surf[:, 2],
                             **summarize(read_statistics(stats))))
    savemat(OUT / "runs.mat", {"runs": np.array(runs, dtype=object)},
            do_compression=True)

    two = []
    for h in (5, 10, 20):
        surf = np.loadtxt(raw / f"{h}km_1430_twofissures" / "heat_flux_top.txt")
        surf = surf[np.argsort(surf[:, 0])]
        two.append(dict(h_km=float(h), log10_mu=14.0, surface_x=surf[:, 0],
                        surface_flux=surf[:, 2]))
    savemat(OUT / "two_fissures.mat", {"two": np.array(two, dtype=object)},
            do_compression=True)

    ideal = {}
    for tag, first in (("1.00e+00", 1), ("1.00e+04", 2)):
        found = marker_series(ROOT / f"combined_scaling_tdepv-{tag}.pdf")
        assert len(found) == 6, len(found)
        for i, ((x0, y0, w, hgt), p) in enumerate(found):
            lo, hi = (np.log10([0.9, 100]) if i < 3 else np.log10([1e-3, 1.5e3]))
            ideal.setdefault(f"contrast{first // 2 * 4}", []).append(dict(
                quantity="heat flux" if i < 3 else "velocity",
                heating=("edge+bottom", "edge", "bottom")[i % 3],
                Ra=10 ** (first + 5 * (p[:, 0] - x0) / w),
                value=10 ** (lo + (hi - lo) * (p[:, 1] - y0) / hgt)))
    savemat(OUT / "ideal_scaling.mat",
            {k: np.array(v, dtype=object) for k, v in ideal.items()},
            do_compression=True)
    return fields, runs, ideal


if __name__ == "__main__":
    fields, runs, ideal = main()
    for name, f in fields.items():
        print(f"{name:26s} {f['T'].shape} t={f['time_yr'] / 1e6:.4g} Myr "
              f"T={f['T'].min():.1f}-{f['T'].max():.1f} K")
    for r in runs:
        print(f"{r['h_km']:3.0f} km 1e{r['log10_mu']:.0f} "
              f"vmax={r['vmax_mean']:.4g} m/yr fissure={r['fissure_flux_mean']:.1f} "
              f"top={r['top_flux_mean']:.1f} W/m end={r['end_time_yr'] / 1e6:.1f} Myr")
    for k, v in ideal.items():
        for s in v:
            print(k, s["quantity"], s["heating"], len(s["Ra"]),
                  np.round(np.log10(s["Ra"][[0, -1]]), 3), s["value"][[0, -1]])
