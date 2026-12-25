# =============================================================
# ADAPTO — Makefile
# Usage (Git Bash / WSL / Linux / macOS):
#   make setup   → install dependencies and pre-commit hooks
#   make up      → start all Docker services
#   ...
#
# Windows cmd.exe users: use "docker compose" commands directly
# or install make via Chocolatey: choco install make
# =============================================================

.PHONY: all setup up down migrate seed synth train test cov lint format \
        run retrain demo clean help

PYTHON       := python3
PIP          := $(PYTHON) -m pip
PYTEST       := $(PYTHON) -m pytest
UVICORN      := $(PYTHON) -m uvicorn
DC           := docker compose
BACKEND      := backend
APP          := $(BACKEND)/app

# --------------- Help ----------------------------------------
help:
	@echo ""
	@echo "ADAPTO Makefile — available targets:"
	@echo "  setup    Install Python deps + pre-commit hooks"
	@echo "  up       docker compose up --build"
	@echo "  down     docker compose down"
	@echo "  migrate  Run Alembic DB migrations"
	@echo "  seed     Seed topics, questions, resources, badges"
	@echo "  synth    Generate 300-student synthetic dataset"
	@echo "  train    Train ML models"
	@echo "  test     Run pytest"
	@echo "  cov      Run pytest with coverage report"
	@echo "  lint     black --check + isort --check + flake8"
	@echo "  format   Auto-format with black + isort"
	@echo "  run      Start uvicorn dev server (no Docker)"
	@echo "  retrain  Retrain and compare model versions"
	@echo "  demo     Reset demo accounts and demo data"
	@echo "  clean    Remove __pycache__, .pytest_cache, .coverage"
	@echo ""

# --------------- Dev setup -----------------------------------
setup:
	$(PIP) install --upgrade pip
	$(PIP) install -r $(BACKEND)/requirements.txt
	$(PIP) install -r $(BACKEND)/requirements-dev.txt
	@if command -v pre-commit >/dev/null 2>&1; then \
	    pre-commit install; echo "pre-commit hooks installed"; \
	else \
	    echo "pre-commit not found — install with: pip install pre-commit"; \
	fi

# --------------- Docker --------------------------------------
up:
	$(DC) up --build

up-debug:
	$(DC) --profile debug up --build

down:
	$(DC) down

# --------------- Database ------------------------------------
migrate:
	cd $(BACKEND) && alembic upgrade head

migrate-down:
	cd $(BACKEND) && alembic downgrade -1

seed:
	$(PYTHON) scripts/seed_database.py

# --------------- Data and ML ---------------------------------
synth:
	$(PYTHON) scripts/generate_synthetic_data.py

train:
	$(PYTHON) scripts/train_models.py

retrain:
	$(PYTHON) scripts/train_models.py --retrain --compare

# --------------- Testing -------------------------------------
test:
	$(PYTEST) $(BACKEND)/tests -v --tb=short

cov:
	$(PYTEST) $(BACKEND)/tests --cov=$(APP) \
	    --cov-report=term-missing \
	    --cov-report=xml:coverage.xml \
	    --cov-fail-under=80 \
	    -v

# --------------- Code quality --------------------------------
lint:
	$(PYTHON) -m black --check $(BACKEND)/app $(BACKEND)/tests scripts
	$(PYTHON) -m isort --check-only $(BACKEND)/app $(BACKEND)/tests scripts
	$(PYTHON) -m flake8 $(BACKEND)/app $(BACKEND)/tests scripts

format:
	$(PYTHON) -m black $(BACKEND)/app $(BACKEND)/tests scripts
	$(PYTHON) -m isort $(BACKEND)/app $(BACKEND)/tests scripts

# --------------- Run locally (no Docker) ---------------------
run:
	cd $(BACKEND) && $(UVICORN) app.main:app --reload --host 0.0.0.0 --port 8000

# --------------- Demo ----------------------------------------
demo:
	$(PYTHON) scripts/seed_database.py --demo-only --reset

# --------------- Cleanup -------------------------------------
clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .pytest_cache -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete 2>/dev/null || true
	find . -name ".coverage" -delete 2>/dev/null || true
	rm -f coverage.xml
	@echo "Cleaned."

# --------------- CI shortcut (matches GitHub Actions) --------
ci: lint test cov
