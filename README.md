# ADAPTO — AI-Powered Adaptive Learning System

> **"Learn what you need, not what you already know."**

[![CI](https://github.com/YOUR_ORG/adapto/actions/workflows/ci.yml/badge.svg)](https://github.com/YOUR_ORG/adapto/actions)
[![Coverage](https://img.shields.io/badge/coverage-80%25-brightgreen)](https://github.com/YOUR_ORG/adapto)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.11](https://img.shields.io/badge/python-3.11-blue)](https://python.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.111-green)](https://fastapi.tiangolo.com)

---

## What is Adapto?

Adapto is a web application where students take topic-wise quizzes.
The system analyses every answer — correctness, time, confidence, difficulty — estimates how
well each student has mastered each topic, finds exact weak sub-topics and misconceptions,
recommends personalised practice, schedules revision at the right time, and shows visible
progress.
Teachers get a dashboard that shows class-wide weaknesses and students at risk.
Recommendations are **adaptive**: they change after every single quiz.

### Key Features

| Feature | Description |
|---------|-------------|
| 🧠 **Topic Mastery Score** | Bayesian-Knowledge-Tracing-style update (0-100) per topic |
| 💡 **Explainable Recommendations** | Every suggestion has a "Why this?" with real numbers |
| 🎯 **Confidence Check** | Sure / Think so / Guess -- catches misconceptions and lucky guesses |
| 🏷️ **Misconception Tags** | Wrong options carry tags; system says "You often fall for: off_by_one" |
| 🌌 **Skill Galaxy** | Interactive graph of topics colored by mastery, edges = prerequisites |
| 📅 **Exam Planner** | Enter exam date -> get a day-by-day 20-min study plan |
| 📊 **Learning DNA** | 6-axis radar profile + K-Means learner archetype |
| 🎓 **Teacher Dashboard** | Heatmap, at-risk list, misconception report, intervention Playbook |
| 🤖 **Adaptive Difficulty** | Elo-style question selection targeting 70% success rate |
| 🔄 **Spaced Repetition** | SM-2 algorithm schedules revision at growing intervals |

---

## Architecture

```
Browser  ->  FastAPI (REST + StaticFiles)  ->  MySQL 8
                      |
              scikit-learn ML Engine
              (BKT . Elo . SM-2 . Recommendations)
```

See `docs/architecture.md` for the full layered architecture, design patterns, data-flow
diagram, and technology-decision table.

---

## Tech Stack

| Layer | Technology | Reason |
|-------|-----------|--------|
| Backend | Python 3.11 + FastAPI | Async, typed, auto-OpenAPI |
| ORM / Migrations | SQLAlchemy 2.x + Alembic | Explicit models, safe migrations |
| Database | MySQL 8.0 | Approved in PPT; InnoDB FK support |
| ML | scikit-learn 1.4 | Classical, explainable, undergraduate-level |
| Data | Pandas 2.x + NumPy | Approved in PPT |
| Auth | python-jose + passlib (bcrypt) | JWT + secure hashing |
| Frontend | Vanilla HTML/CSS/JS | No build step needed; reviewers can read it |
| Charts | Chart.js 4 | Lightweight, responsive |
| Container | Docker + Docker Compose | One-command setup |
| CI | GitHub Actions | Free, integrates with repo |

---

## Setup in Five Commands

```bash
# 1 -- Clone
git clone https://github.com/YOUR_ORG/adapto.git && cd adapto

# 2 -- Copy environment variables
cp .env.example .env          # edit SECRET_KEY and DATABASE_URL if needed

# 3 -- Start everything (DB + API + seed data)
docker compose up --build     # first run takes ~3 min for image pulls

# 4 -- Open the app
open http://localhost:8000

# 5 -- (Optional) Run tests
docker compose exec api pytest --cov=app --cov-report=term-missing
```

> **Windows users**: Run commands in Git Bash or WSL. `make` targets use bash syntax.

---

## Demo Accounts

| Role | Email | Password |
|------|-------|----------|
| Student (strong) | riya@demo.adapto | demo1234 |
| Student (improving) | arjun@demo.adapto | demo1234 |
| Student (at-risk) | meera@demo.adapto | demo1234 |
| Teacher | teacher@demo.adapto | demo1234 |
| Admin | admin@demo.adapto | demo1234 |

> Demo accounts are created by `make demo` (or automatically by `make seed`).

---

## Makefile Targets

```
make setup    -- install Python deps + pre-commit hooks
make up       -- docker compose up --build
make down     -- docker compose down
make migrate  -- run Alembic migrations
make seed     -- seed topics, questions, resources, badges
make synth    -- generate synthetic student data (300 students)
make train    -- train ML models and save to artifacts/
make test     -- run pytest
make cov      -- run pytest with coverage report
make lint     -- black --check + isort --check + flake8
make format   -- black + isort (auto-fix)
make run      -- uvicorn dev server (without Docker)
make retrain  -- retrain and compare model versions
make demo     -- reset demo accounts and demo data
```

---

## API Documentation

Interactive docs at **http://localhost:8000/docs** (Swagger UI)
and **http://localhost:8000/redoc** (ReDoc) when the server is running.

---

## Tests

```bash
make test       # run all tests
make cov        # with coverage (must be >= 80% on services + ml)
```

---

## Team

| Name | Roll Number | Area |
|------|------------|------|
| Aashish | 2420030500 | Data + ML |
| Sk Abdul Sabbir | 2420030151 | Backend + Database + DevOps |
| Aayush Sinha | 2420030518 | Frontend + UX + Documentation |

**Supervisors**: Swapna Reddy, Lavanya Gottumukkala
**Department**: CSE, KL University, Academic Year 2026-27

---

## License

[MIT](LICENSE) -- free to use for academic and non-commercial purposes.
