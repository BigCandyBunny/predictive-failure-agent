"""Runtime configuration, loaded from environment / .env (see .env.example)."""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="PFA_", env_file=".env", extra="ignore")

    host: str = "0.0.0.0"
    port: int = 8000
    log_level: str = "info"

    # RUL → action threshold
    rul_threshold_hours: float = 72.0
    model_path: str = "data/processed/rul_model.joblib"

    # CMMS sink
    cmms_base_url: str = "https://cmms.example.com/api"
    cmms_api_key: str = "changeme"
    cmms_dry_run: bool = True

    # Reserved local-inference endpoint (unused until HW lands)
    model_endpoint: str = "http://model:11434"


settings = Settings()
