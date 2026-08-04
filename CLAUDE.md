# CLAUDE.md — Guia de Contexto do Projeto TaskFlow

> Este arquivo contém o contexto necessário para que o Claude (ou qualquer agente de IA)
> compreenda o projeto, sua arquitetura, suas regras e saiba como contribuir corretamente.
> Fonte primária: `docs/PROJECT_SPEC_AND_ARCHITECTURE.md` v1.0.

---

## O Que é o TaskFlow

TaskFlow é uma aplicação **pessoal** de gerenciamento de tarefas, multiplataforma (Web + Android), que combina:

- **Kanban por projeto (Board):** colunas configuráveis, cards de tarefa, drag & drop.
- **Visão Diária:** lista consolidada das tarefas com vencimento hoje ou atrasadas, de todos os boards.
- **Dashboard:** resumo de produtividade (concluídas/pendentes do dia, progresso por projeto).

O diferencial é a combinação **Kanban + Visão Diária + sincronização multiplataforma em tempo real**, pensada para uso pessoal (não colaboração em equipe nesta fase).

---

## Stack Tecnológica

| Camada | Tecnologia |
|---|---|
| Frontend | **Flutter** / **Dart** (Web + Android, código único) |
| UI Kit | Material 3 com tema customizado |
| Gerenciamento de Estado | **Riverpod** |
| Navegação | **GoRouter** |
| Cliente HTTP | `http` (nunca chamado direto da UI — sempre via Repository) |
| Backend | **FastAPI** (Python, assíncrono) |
| Validação/Serialização | **Pydantic** |
| ORM | **SQLAlchemy** (assíncrono, `postgresql+asyncpg`) |
| Migrations | **Alembic** |
| Banco de Dados | **PostgreSQL 17** |
| Containerização | **Docker** + **Docker Compose** |
| Deploy | **Easypanel** |
| Testes | `pytest` (backend), `flutter test` (frontend) |

---

## Estrutura de Pastas (Monorepo)

```text
taskflow/
│
├── apps/
│   ├── frontend/               # Flutter app
│   │   ├── lib/
│   │   │   ├── core/
│   │   │   │   ├── config/
│   │   │   │   ├── router/
│   │   │   │   ├── theme/
│   │   │   │   └── utils/
│   │   │   ├── models/
│   │   │   ├── services/
│   │   │   ├── repositories/
│   │   │   ├── features/
│   │   │   │   ├── auth/
│   │   │   │   ├── dashboard/
│   │   │   │   ├── boards/
│   │   │   │   ├── tasks/
│   │   │   │   └── settings/
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   │
│   └── backend/                # FastAPI app
│       ├── app/
│       │   ├── api/
│       │   ├── core/
│       │   ├── models/
│       │   ├── schemas/
│       │   ├── repositories/
│       │   ├── services/
│       │   └── main.py
│       ├── tests/
│       └── pyproject.toml
│
├── infrastructure/
│   └── docker/
│
├── docs/                       # Especificações e design system
├── assets/                     # Logo e recursos visuais
├── docker-compose.yml
├── .env.example
├── .gitignore
├── Makefile
└── README.md
```

---

## Princípios de Arquitetura (Camadas)

```
Backend:  Router → Schema → Service → Repository → Database
Frontend: UI → State Management → Repository → API Client
```

**Regra inviolável:** regra de negócio **nunca** fica no endpoint (backend) nem em chamadas HTTP diretas na UI (frontend). Ambas as camadas passam obrigatoriamente por `Service`/`Repository`.

---

## Roadmap de Versões

| Versão | Entrega |
|---|---|
| **v0.1 — MVP** | CRUD completo local: boards, colunas, tarefas, drag & drop, Visão Diária, persistência em PostgreSQL |
| **v0.2 — Auth** | Cadastro, login, logout, JWT + refresh token, proteção de rotas, autorização por usuário |
| **v0.3 — Realtime** | WebSocket, eventos de domínio, reconexão automática |
| **v0.4 — Offline-first** | SQLite local, fila de operações pendentes, Sync Engine |
| **v1.0 — Produção** | Deploy Easypanel, HTTPS, CI/CD, monitoramento, testes |

### Escopo do MVP (v0.1) — Critérios de Aceitação

O MVP está funcional quando, localmente, for possível:

1. Subir PostgreSQL e FastAPI via Docker Compose
2. Abrir o Flutter Web
3. Criar um board (projeto)
4. Criar colunas dentro do board
5. Criar tarefas e posicioná-las em colunas
6. Mover tarefas entre colunas (drag & drop)
7. Editar tarefas (título, descrição, prioridade, prazo, projeto)
8. Marcar tarefas como concluídas e reabri-las
9. Visualizar a Visão Diária (tarefas de hoje + atrasadas)
10. Reiniciar serviços sem perder dados

**Fora do MVP:** autenticação, tempo real, modo offline, colaboração multiusuário.

---

## Modelagem de Dados

### Relacionamento

```
User ──< Board ──< Column ──< Task
```

`Task` referencia tanto `board_id` quanto `column_id` diretamente (desnormalização intencional para consultas eficientes e Visão Diária).

### Entidades

**User** (modelado desde o MVP, funcional a partir da v0.2):
- `id` (UUID/int, PK), `email` (único), `password_hash`, `name`, `created_at`, `updated_at`

**Board:**
- `id` (PK), `name`, `description` (opcional), `owner_id` (FK → User), `created_at`, `updated_at`

**Column:**
- `id` (PK), `board_id` (FK → Board), `name`, `position` (int, ordenação horizontal), `created_at`, `updated_at`

**Task:**
- `id` (PK), `title`, `description` (opcional), `priority` (enum: `baixa`|`normal`|`alta`|`urgente`), `due_date` (opcional), `board_id` (FK → Board), `column_id` (FK → Column), `position` (int, ordenação vertical), `user_id` (FK → User), `created_at`, `updated_at`

### Prioridades

| Nível | Cor |
|---|---|
| Baixa | `#A1A1AA` (cinza muted) |
| Normal | `#71717A` (cinza neutro) |
| Alta | `#D97706` (âmbar) |
| Urgente | `#DC2626` (vermelho) |

---

## Contratos de API RESTful

### Boards
```
GET    /boards
POST   /boards
GET    /boards/{id}
PATCH  /boards/{id}
DELETE /boards/{id}
```

### Columns
```
GET    /boards/{board_id}/columns
POST   /boards/{board_id}/columns
PATCH  /columns/{id}
DELETE /columns/{id}
```

### Tasks
```
GET    /boards/{board_id}/tasks
POST   /boards/{board_id}/tasks
GET    /tasks/{id}
PATCH  /tasks/{id}
DELETE /tasks/{id}
```

### Daily Tasks (Visão Diária)
```
GET /tasks/today
GET /tasks/overdue
GET /tasks/upcoming
```

### Auth (v0.2)
```
POST /auth/register
POST /auth/login
POST /auth/refresh
POST /auth/logout
GET  /auth/me
```

---

## Design System — Regras Visuais

### Princípios
1. **Clareza e foco no conteúdo** — interface discreta, sem decoração
2. **Monocromático soft** — tons neutros; cor só em prioridade/prazo
3. **Bordas suaves** — cantos arredondados consistentes
4. **Whitespace generoso** — respiro visual amplo

### Paleta de Cores

| Token | Hex | Uso |
|---|---|---|
| `surface-background` | `#FAFAFA` | Fundo geral |
| `surface-card` | `#FFFFFF` | Cards, diálogos |
| `surface-subtle` | `#F4F4F5` | Colunas Kanban, sidebar |
| `border-subtle` | `#E4E4E7` | Bordas |
| `surface-hover` | `#EAEAEA` | Estado hover/focus |
| `text-primary` | `#18181B` | Títulos |
| `text-secondary` | `#71717A` | Descrições, metadados |
| `btn-primary-bg` | `#27272A` | Botões primários (fundo) |
| `btn-primary-text` | `#FFFFFF` | Botões primários (texto) |

### Geometria

| Elemento | Radius | Borda |
|---|---|---|
| Cards, inputs | `12px` | `1px solid #E4E4E7` |
| Colunas, modais | `16px` | `1px solid #E4E4E7` |
| Botões, badges | `8px` | conforme variante |

### Tipografia

| Papel | Tamanho | Peso |
|---|---|---|
| Display / h1 | 24pt | Bold (700), letter-spacing `-0.5px` |
| Título de seção / h2 | 18pt | SemiBold (600) |
| Título de coluna/card / h3 | 14pt | Medium (500) |
| Corpo / body | 13pt | Regular (400), line-height `1.5` |
| Legendas / badges | 11pt | Regular (400) |

Fonte: Sans-serif de sistema (Inter, Roboto, ou nativa Material 3).

### Espaçamento
- Gap entre cards na coluna: `8px`
- Padding de coluna Kanban: `16px`
- Padding da área de conteúdo (desktop): `32px`

### Ícones
Estilo: **line icons monocromáticos** (Material Design Rounded), SVG inline com `stroke="currentColor"`, `stroke-width="1.8"`, `stroke-linecap="round"`, `stroke-linejoin="round"`.

### Layout Responsivo

| Breakpoint | Sidebar | Kanban |
|---|---|---|
| Desktop (Web) | Fixa, **240px**, à esquerda | Colunas lado a lado, scroll horizontal |
| Mobile (Android) | BottomNavigationBar ou Drawer | Scroll horizontal entre colunas |

---

## Tema Flutter (Material 3)

O tema está pré-definido em `docs/PROJECT_SPEC_AND_ARCHITECTURE.md` seção 5. Deve ser implementado em `apps/frontend/lib/core/theme/` e aplicado via `MaterialApp(theme: taskFlowTheme, ...)`. As classes `TaskFlowColors`, `TaskFlowRadius` e a função `priorityColor()` são os tokens canônicos.

---

## Regras de Segurança

### SQL Injection
- **NUNCA** usar f-strings ou concatenação para montar SQL com dados de entrada
- Toda query via SQLAlchemy ORM ou `text()` com bind parameters (`:param`)
- Toda entrada passa por schema Pydantic antes de tocar o banco
- Campos de ordenação/filtro dinâmico: validar contra allowlist fixa de colunas
- User do PostgreSQL em produção: apenas `SELECT`/`INSERT`/`UPDATE`/`DELETE` (sem `DROP`/`ALTER`)
- Incluir testes de SQL Injection em `pytest` para endpoints com texto livre

### Tokens e Autenticação (v0.2+)
- Access token: apenas em memória (nunca `localStorage`), vida curta (10-15 min)
- Refresh token (Web): cookie `httpOnly` + `Secure` + `SameSite=Strict`
- Refresh token (Android): `flutter_secure_storage` (Android Keystore)
- Refresh token rotation com detecção de reuso (tabela `refresh_tokens` com `family_id`)
- Rate limiting em `/auth/login` e `/auth/refresh` (5 tentativas / 5 min)
- Segredos (JWT_SECRET, credenciais) apenas via variáveis de ambiente
- Algoritmo JWT: `HS256` (migrar para `RS256` se houver verificador externo)

### WebSocket (v0.3)
- Validar token no handshake (token de curta duração)
- Nunca assumir que quem abriu a conexão é o usuário autenticado

---

## Convenções e Regras de Implementação

### Gerais
- Formato de data na UI: **DD/MM/AAAA** (locale `pt-BR`)
- Campo "Status" no detalhe de tarefa: listar dinamicamente as colunas do board (não enum fixo)
- Drag & drop: considerar `position` como **decimal** (fracionário) para evitar reindexação
- Ownership check: implementar como dependency reutilizável do FastAPI (`Depends(get_owned_board)`)
- Paginação obrigatória em listagens de tarefas
- Limites de tamanho para `title` e `description`
- Alembic desde o MVP (mesmo rodando local)
- Log estruturado e endpoint `GET /health` desde o MVP

### Backend
- `uv` como gerenciador de pacotes Python
- Rodar com: `cd apps/backend && uv run fastapi dev app/main.py` (porta 8000, docs em `/docs`)
- Toda rota valida ownership do recurso via `user_id`
- CORS restrito às origens conhecidas
- Erros de banco não vazam query completa em logs de produção

### Frontend
- Rodar com: `cd apps/frontend && flutter run -d chrome` (porta 3000)
- UI nunca chama HTTP diretamente — sempre via `Repository`
- Theme centralizado em `lib/core/theme/`
- Navegação via GoRouter em `lib/core/router/`

### Docker
- `docker compose up -d` para subir o ambiente
- PostgreSQL como fonte única de verdade

---

## Execução Local (Referência Rápida)

```bash
# Subir infraestrutura
docker compose up -d

# Backend (API + docs)
cd apps/backend && uv run fastapi dev app/main.py   # http://localhost:8000

# Frontend (Flutter Web)
cd apps/frontend && flutter run -d chrome            # http://localhost:3000
```

---

## Arquivos de Referência

| Arquivo | Descrição |
|---|---|
| `docs/PROJECT_SPEC_AND_ARCHITECTURE.md` | **Especificação completa consolidada** — fonte primária de verdade |
| `docs/DESIGN_SYSTEM.md` | Tokens de cor, tipografia, radius e tema Flutter |
| `docs/TASKFLOW_SPEC.md` | Escopo funcional e roadmap original |
| `assets/logo_taskflow.png` | Logo oficial do TaskFlow |

---

## Eventos de Domínio (v0.3+)

Previstos para sincronização em tempo real via WebSocket:
- `task.created`, `task.updated`, `task.deleted`, `task.moved`
- `board.updated`
- `column.created`, `column.updated`, `column.deleted`

---

## Divergências Conhecidas do Protótipo HTML

O protótipo HTML estático (`board.html`, `daily.html`, etc.) possui limitações documentadas em `PROJECT_SPEC_AND_ARCHITECTURE.md` seção 3.6. A implementação final deve seguir o **Design System** e as **imagens de referência** como fonte de verdade, não o protótipo. Pontos principais:

1. Ícones SVG devem ser gerados reais (o protótipo não compila o helper `svg()`)
2. Sidebar: usar **240px** (não 220px do CSS do protótipo)
3. Logo: usar `assets/logo_taskflow.png` (não o placeholder genérico)
4. Datas: formato **DD/MM/AAAA** padronizado
5. Status de tarefa: dinâmico por colunas do board (não enum fixo)
