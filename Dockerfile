FROM python:3.14-slim

# Install uv.
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# Set environment variables for efficiency
ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy

# Create a non-root user and set ownership of the app directory

RUN groupadd -r appuser \
    && useradd --no-log-init -r -g appuser -d /app appuser

WORKDIR /app
COPY pyproject.toml uv.lock ./

RUN chown -R appuser:appuser /app

USER appuser

# Install the application dependencies.
RUN uv sync --locked --no-cache --no-dev --no-install-project

# Copy the application into the container with ownership set to appuser
COPY --chown=appuser:appuser app ./app

EXPOSE 8000

# Run the application.
CMD ["sh", "-c", "exec /app/.venv/bin/fastapi run app/main.py --host 0.0.0.0 --port ${PORT:-8000}"]
