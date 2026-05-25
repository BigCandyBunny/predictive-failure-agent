FROM python:3.11-slim

WORKDIR /app

# System deps for lightgbm/xgboost wheels
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgomp1 \
    && rm -rf /var/lib/apt/lists/*

COPY pyproject.toml ./
COPY src ./src
RUN pip install --no-cache-dir .

EXPOSE 8000
CMD ["uvicorn", "pfa.main:app", "--host", "0.0.0.0", "--port", "8000"]
