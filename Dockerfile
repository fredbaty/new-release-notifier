FROM python:3.12-slim

# uv resolves from uv.lock, so image builds match local runs exactly.
COPY --from=ghcr.io/astral-sh/uv:0.9.29 /uv /usr/local/bin/uv

WORKDIR /app

# Dependencies first — this layer is reused unless the lockfile changes.
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

COPY src/ ./src/
# Installs the project itself, which puts nrn on PATH.
RUN uv sync --frozen --no-dev --no-editable

ENV PATH="/app/.venv/bin:$PATH"

# Config is mounted in rather than baked, so the image holds no secrets.
# Set here so every nrn command finds it without --config.
ENV NRN_CONFIG=/config/config.yml

# With no arguments the container does the notification run. Any arguments replace
# the CMD, e.g. `run --verbose` or `ignore "artist"`.
ENTRYPOINT ["nrn"]
CMD ["run"]
