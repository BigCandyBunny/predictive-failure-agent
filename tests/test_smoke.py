"""Smoke tests — the loop and HTTP surface boot and behave sanely."""

from fastapi.testclient import TestClient

from pfa.agent.loop import Telemetry, run_cycle
from pfa.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_nominal_reading_no_action():
    # On-envelope reading -> high RUL -> no work order.
    out = run_cycle(Telemetry(well_id="W-1", pressure=100, temperature=60, flow=50))
    assert out["action_taken"] is False
    assert out["work_order_id"] is None


def test_degraded_reading_creates_work_order():
    # Far off-envelope -> low RUL -> dry-run work order created.
    out = run_cycle(Telemetry(well_id="W-2", pressure=10, temperature=160, flow=5))
    assert out["action_taken"] is True
    assert out["work_order_id"].startswith("DRYRUN-")
