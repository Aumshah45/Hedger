# syntax=docker/dockerfile:1
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Dependency layer first so source edits don't invalidate the pip cache.
COPY pyproject.toml README.md ./
COPY src/ ./src/
RUN pip install --no-cache-dir .

# Drop root.
RUN useradd --create-home --uid 10001 numera
USER numera

EXPOSE 8000

# Railway/Fly/Render inject $PORT; default to 8000 for local `docker run`.
CMD ["sh", "-c", "uvicorn numera.adapters.api:app --host 0.0.0.0 --port ${PORT:-8000}"]
