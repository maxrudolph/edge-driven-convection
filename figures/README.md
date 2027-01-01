# Figure scripts

`make_all_figures.m` (MATLAB R2026a) draws Figures 2-10 from the files in `data/` and writes `output/Figure_N.pdf` for submission, plus a PNG preview. Numbers follow the original submission. Figure 1 is a hand-drawn schematic.

| Figure | Script | Data |
|---|---|---|
| 2 Model setup | `make_figure_2.m` | none (analytic) |
| 3 Temperature through time | `make_figure_3.m` | `temperature_fields.mat` |
| 4 Final temperature, all cases | `make_figure_4.m` | `temperature_fields.mat` |
| 5 Local Nusselt number | `make_figure_5.m` | `runs.mat` |
| 6 Heat flow from the fissure | `make_figure_6.m` | `runs.mat` |
| 7 Surface heat flux | `make_figure_7.m` | `runs.mat` |
| 8 Idealized scalings | `make_figure_8.m` | `ideal_scaling.mat` |
| 9 Scalings of the fissure models | `make_figure_9.m` | `runs.mat` |
| 10 Two fissures 35 km apart (new) | `make_figure_10.m` | `temperature_fields.mat`, `two_fissures.mat`, `runs.mat` |

Supporting Figures S1-S3 repeat Figures 3, 7 and 8.

## Updating the data

```bash
./fetch_raw.sh /path/to/rawdir
python3 prepare_data.py /path/to/rawdir
```

The first command copies about 35 MB from hive and shasta. Python needs numpy, scipy and pyvista.

- Averages are over the last third of each run.
- The model output behind Figure 8 was not kept. Its values are read from the marker positions in `../combined_scaling_tdepv-*.pdf`, which are stored as vector coordinates. The fits reproduce the published exponents.

## Journal style

Set in `journal_style.m`.

- Wiley, *Guidelines for the Preparation of Figures* (2016): 80-180 mm wide, vector PDF or EPS for line art, under 10 MB, files named by figure number.
- AGU, *In-Depth Text and Graphics Requirements* (read 30 December 2026): lowercase panel letters, no caption or figure number in the graphic, all parts in one file, no rainbow or red-green scales, and line styles or symbols as well as color.
- Text is 8 pt. AGU's current page gives no font size; this comes from its former graphics page.
