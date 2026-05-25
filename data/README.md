# Data

Git-ignored at the file level (the `raw/` and `processed/` dirs are kept via
`.gitkeep`; their contents are not committed — see root `.gitignore`).

## 3W dataset (raw/)

The 3W dataset (Petrobras) — real, labelled O&G well event series, the gold
standard for this showcase. Acquire it and drop the per-event CSVs under
`data/raw/`. Loaders live in `src/pfa/data/threew.py`.

## processed/

Trained artifacts (e.g. `rul_model.joblib`) and feature tables produced by the
training pipeline. Path is referenced by `PFA_MODEL_PATH`.
