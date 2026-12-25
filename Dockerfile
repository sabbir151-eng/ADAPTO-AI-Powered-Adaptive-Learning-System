# =============================================================
# ADAPTO — Dockerfile (multi-stage, slim Python)
# Stage 1: builder — install deps into a clean layer
# Stage 2: runtime — copy only what is needed
# =============================================================

# ---------- Stage 1: builder ----------
FROM python:3.11-slim AS builder

# Install system deps needed only at build time
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

# Copy and install Python dependencies first (Docker cache layer)
COPY backend/requirements.txt ./
RUN pip install --upgrade pip && \
    pip install --prefix=/install --no-cache-dir -r requirements.txt

# ---------- Stage 2: runtime ----------
FROM python:3.11-slim AS runtime

LABEL maintainer="KLU-CSE-Adapto"
LABEL description="ADAPTO AI-Powered Adaptive Learning System"

# Install only runtime system libraries
RUN apt-get update && apt-get install -y --no-install-recommends \
    libmariadb3 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for security
RUN groupadd -r adapto && useradd -r -g adapto adapto

WORKDIR /app

# Copy installed Python packages from builder
COPY --from=builder /install /usr/local

# Copy application code
COPY backend/ ./backend/
COPY frontend/ ./frontend/
COPY data/seed/ ./data/seed/
COPY scripts/ ./scripts/
COPY artifacts/ ./artifacts/

# Ensure the non-root user owns the app directory
RUN chown -R adapto:adapto /app

USER adapto

# Expose FastAPI default port
EXPOSE 8000

# Health check — hits the /health endpoint
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Entrypoint: run Alembic migrations then start Uvicorn
CMD ["sh", "-c", "cd /app/backend && alembic upgrade head && \
    python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 2"]
