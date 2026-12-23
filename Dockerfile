# syntax=docker/dockerfile:1

FROM python:3.10-slim AS builder

COPY --from=ghcr.io/astral-sh/uv:0.5.31 /uv /usr/local/bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/app/.venv

WORKDIR /app
COPY pyproject.toml uv.lock .python-version ./
RUN uv sync --locked --no-dev --no-install-project

FROM python:3.10-slim AS runtime

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONPATH=/app \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN addgroup --system app && adduser --system --ingroup app app

WORKDIR /app
COPY --from=builder /app/.venv /app/.venv
COPY config ./config
COPY src ./src
COPY scripts ./scripts
COPY docs/ml-results ./docs/ml-results
RUN mkdir -p /app/data /app/logs && chown -R app:app /app

USER app

CMD ["python", "-m", "src.ingestion.run", "--help"]
