"""CMMS work-order sink (SAP PM / Maximo). Placeholder — honours DRY_RUN."""

import logging
import uuid

import httpx

from pfa.config import settings

log = logging.getLogger(__name__)


def create_work_order(well_id: str, rul_hours: float, priority: str) -> str:
    """Create a prioritised work order. Returns the work-order id.

    Until a real CMMS endpoint is wired and verified, keep PFA_CMMS_DRY_RUN=true:
    the order is logged and a synthetic id returned instead of POSTing.
    """
    payload = {
        "asset": well_id,
        "priority": priority,
        "summary": f"Predicted failure: RUL {rul_hours:.1f} h",
        "eta_hours": rul_hours,
    }

    if settings.cmms_dry_run:
        wo_id = f"DRYRUN-{uuid.uuid4().hex[:8]}"
        log.info("DRY_RUN work order %s: %s", wo_id, payload)
        return wo_id

    resp = httpx.post(
        f"{settings.cmms_base_url}/workorders",
        headers={"Authorization": f"Bearer {settings.cmms_api_key}"},
        json=payload,
        timeout=10.0,
    )
    resp.raise_for_status()
    return resp.json()["id"]
