"""FastAPI entrypoint: health + the agent's perceive->reason->act endpoint."""

from fastapi import FastAPI

from pfa import __version__
from pfa.api.routes import router

app = FastAPI(title="Predictive Failure Agent", version=__version__)
app.include_router(router)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "version": __version__}
