"""Remaining-useful-life estimation.

STUB: a transparent heuristic stands in for the trained XGBoost/LightGBM model
so the loop runs end-to-end today. Replace `predict_rul` with a loaded model
(`settings.model_path`) once trained on the 3W dataset — keep the signature.
"""

from __future__ import annotations

# Nominal operating envelope (illustrative — calibrate against 3W data).
_NOMINAL = {"pressure": 100.0, "temperature": 60.0, "flow": 50.0}
_MAX_RUL_HOURS = 720.0  # 30 days healthy


def predict_rul(reading) -> float:  # noqa: ANN001 - pfa.agent.loop.Telemetry
    """Estimate remaining useful life in hours.

    Heuristic: the further the reading deviates from the nominal envelope, the
    shorter the RUL. Bounded to [0, _MAX_RUL_HOURS].
    """
    deviation = (
        abs(reading.pressure - _NOMINAL["pressure"]) / _NOMINAL["pressure"]
        + abs(reading.temperature - _NOMINAL["temperature"]) / _NOMINAL["temperature"]
        + abs(reading.flow - _NOMINAL["flow"]) / _NOMINAL["flow"]
    )
    rul = _MAX_RUL_HOURS * max(0.0, 1.0 - deviation)
    return round(rul, 1)
