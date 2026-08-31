<p align="center">
  <img src="assets/logo_light.png" alt="TaskFlow logo" width="96" />
</p>

<h1 align="center">TaskFlow</h1>

<p align="center">
  A personal, self-hosted task manager — Kanban boards, a daily agenda, and a lightweight
  dashboard, in one clean and fast app.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white" />
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white" />
  <img alt="FastAPI" src="https://img.shields.io/badge/FastAPI-009688?style=flat&logo=fastapi&logoColor=white" />
  <img alt="Python" src="https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white" />
  <img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL-4169E1?style=flat&logo=postgresql&logoColor=white" />
  <img alt="SQLAlchemy" src="https://img.shields.io/badge/SQLAlchemy-D71F00?style=flat&logo=sqlalchemy&logoColor=white" />
  <img alt="Docker" src="https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white" />
</p>

---

## About

TaskFlow is a personal productivity tool built around three complementary views of the
same data:

- **Kanban boards** — one board per project, with configurable columns and drag-and-drop
  cards.
- **Daily view** — a single, cross-project list of everything due today or overdue.
- **Dashboard** — a quick read on progress: completed vs. pending, per-project breakdown.

It's a single-user app by design: there's no login, no teams, no roles — just a fast,
distraction-free place to plan your own work. A self-hosted [Excalidraw](https://excalidraw.com/)
board is also built in, for freeform sketching next to your tasks.

## Features

- **Kanban boards** with configurable columns, drag-and-drop for both cards and
  columns, and a floating trash target to delete cards by dropping them.
- **Daily view** aggregating due-today and overdue tasks across every board.
- **Dashboard** with per-project completion progress.
- **Labels**, checklists, comments, due dates, and cover images on tasks.
- **History** of completed tasks.
- **Drawing board** — self-hosted Excalidraw embedded as its own workspace section.
- **Light / dark theme**, switchable at runtime and persisted per browser.
- **i18n** — Portuguese (BR) and English (US), switchable at runtime.
- **Fully containerized** — one command brings up the database, API, web app, and
  drawing board together.

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter (Web + Android) · Dart |
| State management | Riverpod |
| Routing | GoRouter |
| Backend | FastAPI (async Python) |
| Validation | Pydantic |
| ORM | SQLAlchemy (async, `postgresql+asyncpg`) |
| Migrations | Alembic |
| Database | PostgreSQL 17 |
| Package manager (backend) | uv |
| Containerization | Docker · Docker Compose |
| Drawing board | Self-hosted Excalidraw |

## Architecture

TaskFlow follows a strict layered architecture on both ends — business logic never lives
in a route handler or in a UI widget's HTTP call:

```
Backend:  Router → Schema → Service → Repository → Database
Frontend: UI → State Management → Repository → API Client
```

```
taskflow/
├── apps/
│   ├── frontend/          # Flutter app (Web + Android)
│   │   └── lib/
│   │       ├── core/          # config, router, theme, i18n, shared widgets
│   │       ├── models/
│   │       ├── repositories/  # the only layer allowed to speak HTTP
│   │       ├── features/      # boards, tasks, dashboard, drawings, settings...
│   │       └── main.dart
│   └── backend/            # FastAPI app
│       ├── app/
│       │   ├── api/           # routers
│       │   ├── schemas/       # Pydantic models
│       │   ├── services/      # business rules
│       │   ├── repositories/  # data access
│       │   ├── models/        # SQLAlchemy models
│       │   └── main.py
│       └── tests/
├── infrastructure/docker/
├── docker-compose.yml
└── Makefile
```

## Getting Started

### Option 1 — Docker (recommended)

Brings up PostgreSQL, the API, the web app, and the drawing board together:

```bash
cp .env.example .env
docker compose up -d --build
```

Open **http://localhost:3000**.

### Option 2 — Run locally

```bash
cp .env.example .env

# Database only
docker compose up -d postgres

# Backend
cd apps/backend
uv sync
uv run alembic upgrade head
uv run fastapi dev app/main.py        # http://localhost:8000 (docs at /docs)

# Frontend
cd apps/frontend
flutter pub get
flutter run -d chrome                 # http://localhost:3000
```

> **Hot reload note:** Flutter Web's debug mode only renders in Chromium-based browsers
> with the "Dart Debug Extension" installed. On other browsers, use
> `flutter run -d web-server --web-port 3000 --release` instead (works everywhere, but
> recompiles fully on every change).

A `Makefile` wraps the commands above — run `make help` for the full list
(`make up`, `make backend-dev`, `make run`, `make test-all`, and more).

## Testing

```bash
cd apps/backend && uv run pytest
cd apps/frontend && flutter test
```

## Contributing

This is a personal project, but the architecture rules and conventions that govern it
are documented in [`CLAUDE.md`](CLAUDE.md) — the source of truth for scope, data model,
API contracts, design system, and security rules.
