"""The agentic loop: perceive (telemetry) -> reason (RUL) -> act (CMMS)."""

from pydantic import BaseModel, Field

from pfa.agent.cmms import create_work_order
from pfa.config import settings
from pfa.models.rul import predict_rul


class Telemetry(BaseModel):
    """A single sensor reading from a well. Mirrors 3W-style channels."""

    well_id: str
    pressure: float = Field(..., description="bar")
    temperature: float = Field(..., description="degC")
    flow: float = Field(..., description="m3/h")


def run_cycle(reading: Telemetry) -> dict:
    """One cycle. Returns a dict matching api.routes.CycleResult."""
    # perceive -> reason
    rul_hours = predict_rul(reading)

    # act: create a work order only when RUL crosses the threshold
    action_taken = rul_hours < settings.rul_threshold_hours
    work_order_id: str | None = None
    if action_taken:
        work_order_id = create_work_order(
            well_id=reading.well_id,
            rul_hours=rul_hours,
            priority="high" if rul_hours < settings.rul_threshold_hours / 2 else "medium",
        )

    return {
        "well_id": reading.well_id,
        "rul_hours": rul_hours,
        "action_taken": action_taken,
        "work_order_id": work_order_id,
    }
