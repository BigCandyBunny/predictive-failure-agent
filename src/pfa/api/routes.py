"""HTTP surface for the agent loop."""

from fastapi import APIRouter
from pydantic import BaseModel

from pfa.agent.loop import Telemetry, run_cycle

router = APIRouter()


class CycleResult(BaseModel):
    well_id: str
    rul_hours: float
    action_taken: bool
    work_order_id: str | None = None


@router.post("/cycle", response_model=CycleResult)
def cycle(reading: Telemetry) -> CycleResult:
    """Run one perceive -> reason -> act cycle for a single telemetry reading."""
    outcome = run_cycle(reading)
    return CycleResult(**outcome)
