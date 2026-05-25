"""Loader for the 3W dataset (real labelled O&G well event series).

STUB: wire to the actual 3W files dropped under data/raw/. The 3W dataset ships
per-event CSVs with channels P-PDG, P-TPT, T-TPT, P-MON-CKP, T-JUS-CKP, etc.
and a `class` label column. See data/README.md for acquisition.
"""

from __future__ import annotations

from pathlib import Path

import pandas as pd

RAW_DIR = Path("data/raw")


def load_event(csv_path: str | Path) -> pd.DataFrame:
    """Load a single 3W event CSV into a DataFrame."""
    return pd.read_csv(csv_path)


def list_events(raw_dir: str | Path = RAW_DIR) -> list[Path]:
    """List available 3W event CSVs under the raw data directory."""
    return sorted(Path(raw_dir).glob("**/*.csv"))
