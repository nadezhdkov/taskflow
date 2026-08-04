# TaskFlow

Aplicação pessoal de gerenciamento de tarefas (Kanban + Visão Diária + Dashboard), multiplataforma (Web + Android). Veja [`CLAUDE.md`](CLAUDE.md) e [`docs/PROJECT_SPEC_AND_ARCHITECTURE.md`](docs/PROJECT_SPEC_AND_ARCHITECTURE.md) para a especificação completa.

## Stack

Flutter/Dart (Riverpod, GoRouter, Material 3) · FastAPI (SQLAlchemy async, Alembic) · PostgreSQL 17 · Docker Compose.

## Execução local

```bash
cp .env.example .env

# Infraestrutura (Postgres)
docker compose up -d

# Migrations
cd apps/backend && uv sync && uv run alembic upgrade head

# Backend (API + docs)
cd apps/backend && uv run fastapi dev app/main.py   # http://localhost:8000 (docs em /docs)

# Frontend (Flutter Web)
cd apps/frontend && flutter pub get && flutter run -d web-server --web-port 3000 --release
# abra http://localhost:3000 em qualquer navegador
```

> **Nota sobre hot reload:** o modo padrão de debug do Flutter Web (DDC) só
> renderiza em navegadores baseados em Chromium com a extensão "Dart Debug
> Extension" instalada — em outros navegadores (Firefox, Zen, etc.) a página
> fica em branco. Por isso o comando acima usa `--release`, que funciona em
> qualquer navegador mas recompila do zero a cada mudança (sem hot reload).
> Se quiser hot reload, instale Chromium (`sudo pacman -S chromium`) e use
> `flutter run -d chrome` no lugar.

## Testes

```bash
cd apps/backend && uv run pytest
cd apps/frontend && flutter test
```

## Estrutura

Ver `CLAUDE.md` § Estrutura de Pastas.
