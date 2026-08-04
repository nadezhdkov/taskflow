# TaskFlow — Especificação do Projeto

> Plataforma pessoal de gerenciamento de tarefas inspirada em ferramentas como Trello, com interface Kanban, organização diária, sincronização entre dispositivos e suporte a Web, Android e futuramente iOS.

**Status:** Planejamento  
**Versão do documento:** 0.1  
**MVP alvo:** v0.1  
**Stack principal:** Flutter + Dart + FastAPI + PostgreSQL + Docker

---

## 1. Visão geral

O TaskFlow será uma aplicação multiplataforma para gerenciamento de tarefas e projetos.

O sistema deverá permitir que o usuário:

- crie e organize tarefas;
- crie boards/projetos;
- organize tarefas em colunas;
- mova tarefas por Drag & Drop;
- acompanhe tarefas do dia;
- defina prioridades e prazos;
- utilize a aplicação pela Web e Android;
- mantenha os dados persistidos em PostgreSQL;
- sincronize alterações entre dispositivos;
- funcione localmente para desenvolvimento e testes;
- futuramente suporte operação offline e sincronização automática.

A ideia não é simplesmente reproduzir o Trello, mas criar uma ferramenta pessoal de produtividade com foco em **tarefas diárias + Kanban + sincronização multiplataforma**.

---

# 2. Objetivos

## 2.1 Objetivo principal

Criar uma aplicação de produtividade multiplataforma que permita administrar projetos e tarefas em uma interface simples, rápida e responsiva.

## 2.2 Objetivos técnicos

O projeto também servirá como laboratório para estudar:

- Flutter;
- Dart;
- arquitetura de aplicações;
- APIs REST;
- FastAPI;
- PostgreSQL;
- autenticação;
- Docker;
- WebSocket;
- sincronização em tempo real;
- cache local;
- Offline-first;
- CI/CD;
- deploy em servidor próprio/Easypanel.

---

# 3. Plataformas

## MVP

- [x] Flutter Web
- [x] Android
- [ ] iOS
- [ ] Desktop Linux
- [ ] Desktop Windows
- [ ] Desktop macOS

A arquitetura deve evitar dependências que impeçam a futura expansão para outras plataformas Flutter.

---

# 4. Arquitetura

A arquitetura inicial será:

```text
                    TASKFLOW
                        │
             ┌──────────┴──────────┐
             │                     │
        Flutter Web           Flutter Android
             │                     │
             └──────────┬──────────┘
                        │
                      HTTPS
                        │
                        ▼
                  ┌───────────┐
                  │  FastAPI  │
                  │           │
                  │ REST API  │
                  │ Auth      │
                  │ Services  │
                  └─────┬─────┘
                        │
                        ▼
                 ┌─────────────┐
                 │ PostgreSQL  │
                 └─────────────┘
```

## Futuramente

```text
Flutter
   │
   ├── REST API ────────► FastAPI ─────► PostgreSQL
   │
   └── WebSocket ───────► Realtime
                              │
                              └────► outros clientes
```

---

# 5. Stack

## Frontend

- Flutter
- Dart
- Material 3
- Riverpod
- GoRouter
- HTTP client
- WebSocket client
- SQLite/local database futuramente

## Backend

- Python
- FastAPI
- Pydantic
- SQLAlchemy
- Alembic
- PostgreSQL
- JWT
- WebSocket

## Infraestrutura

- Docker
- Docker Compose
- Easypanel
- PostgreSQL
- Nginx/Caddy quando necessário

## Testes

- Flutter test
- pytest
- testes de API
- testes de integração

---

# 6. Ambientes

O projeto deverá possuir pelo menos três ambientes conceituais:

```text
Development
     │
     ├── Flutter local
     ├── FastAPI local
     └── PostgreSQL Docker

Staging
     │
     ├── Flutter Web
     ├── FastAPI
     └── PostgreSQL teste

Production
     │
     ├── Flutter Web
     ├── FastAPI
     └── PostgreSQL produção
```

## Desenvolvimento local

O ambiente local deverá funcionar sem depender do servidor de produção.

Com Docker:

```bash
docker compose up -d
```

Serviços esperados:

```text
Frontend:
http://localhost:3000

API:
http://localhost:8000

Swagger:
http://localhost:8000/docs

PostgreSQL:
localhost:5432
```

O Flutter poderá rodar diretamente no host durante o desenvolvimento para aproveitar hot reload.

---

# 7. Estrutura do repositório

```text
taskflow/
│
├── apps/
│   │
│   ├── frontend/
│   │   ├── lib/
│   │   │   ├── core/
│   │   │   │   ├── config/
│   │   │   │   ├── router/
│   │   │   │   ├── theme/
│   │   │   │   └── utils/
│   │   │   │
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
│   │   │
│   │   └── pubspec.yaml
│   │
│   └── backend/
│       ├── app/
│       │   ├── api/
│       │   ├── core/
│       │   ├── models/
│       │   ├── schemas/
│       │   ├── repositories/
│       │   ├── services/
│       │   └── main.py
│       │
│       ├── tests/
│       └── pyproject.toml
│
├── infrastructure/
│   └── docker/
│
├── docs/
│
├── docker-compose.yml
├── .env.example
├── .gitignore
├── Makefile
└── README.md
```

---

# 8. Funcionalidades

## 8.1 Autenticação

Futura implementação:

- cadastro;
- login;
- logout;
- JWT;
- refresh token;
- recuperação de senha;
- sessão persistente.

---

# 9. Boards

Um board representa um projeto ou área de trabalho.

Exemplos:

```text
Projetos
├── TaskFlow
├── Minecraft
├── Estudos
└── Trabalho
```

Cada board terá:

- nome;
- descrição;
- proprietário;
- data de criação;
- data de atualização;
- colunas;
- tarefas.

---

# 10. Colunas

Cada board possuirá colunas configuráveis.

Exemplo:

```text
Backlog
   ↓
A Fazer
   ↓
Em andamento
   ↓
Em revisão
   ↓
Concluído
```

O usuário poderá:

- criar coluna;
- editar coluna;
- excluir coluna;
- alterar ordem;
- mover tarefas entre colunas.

---

# 11. Tarefas

Cada tarefa deverá possuir, inicialmente:

```text
Task
├── id
├── title
├── description
├── status
├── priority
├── due_date
├── created_at
├── updated_at
├── board_id
├── column_id
├── position
└── user_id
```

## Prioridades

- Baixa
- Normal
- Alta
- Urgente

## Recursos do MVP

- criar;
- editar;
- excluir;
- concluir;
- reabrir;
- mover;
- alterar prioridade;
- adicionar prazo;
- descrição;
- Drag & Drop.

---

# 12. Visão diária

Além do Kanban, o sistema deverá possuir uma visão focada nas tarefas do dia.

Exemplo:

```text
Hoje — 01/08/2026

7 tarefas

☑ Corrigir API
☑ Estudar Flutter
☐ Implementar autenticação
☐ Estudar System Design
☐ Fazer exercício
```

A visão diária deverá permitir:

- visualizar tarefas vencendo hoje;
- visualizar tarefas atrasadas;
- marcar tarefas como concluídas;
- reorganizar a prioridade;
- abrir detalhes da tarefa.

---

# 13. Dashboard

O dashboard deverá mostrar um resumo da produtividade.

Exemplo:

```text
Bom dia!

Hoje
────────────────────────────
7 tarefas
4 concluídas
3 pendentes

Projetos
────────────────────────────
TaskFlow       68%
Estudos        42%
Minecraft      81%
```

Funcionalidades futuras:

- gráfico de produtividade;
- histórico;
- tarefas atrasadas;
- tarefas próximas do prazo;
- estatísticas semanais;
- estatísticas mensais.

---

# 14. Banco de dados

Banco principal:

**PostgreSQL**

Entidades iniciais:

```text
users
boards
columns
tasks
```

Modelo conceitual:

```text
User
 │
 └──< Board
        │
        └──< Column
               │
               └──< Task
```

## Futuras entidades

```text
labels
task_labels
comments
attachments
checklists
checklist_items
notifications
activity_logs
refresh_tokens
```

---

# 15. API

A API deverá ser RESTful.

## Auth

```http
POST /auth/register
POST /auth/login
POST /auth/refresh
POST /auth/logout
GET  /auth/me
```

## Boards

```http
GET    /boards
POST   /boards
GET    /boards/{id}
PATCH  /boards/{id}
DELETE /boards/{id}
```

## Columns

```http
GET    /boards/{board_id}/columns
POST   /boards/{board_id}/columns
PATCH  /columns/{id}
DELETE /columns/{id}
```

## Tasks

```http
GET    /boards/{board_id}/tasks
POST   /boards/{board_id}/tasks
GET    /tasks/{id}
PATCH  /tasks/{id}
DELETE /tasks/{id}
```

## Daily Tasks

```http
GET /tasks/today
GET /tasks/overdue
GET /tasks/upcoming
```

---

# 16. Realtime

O sistema deverá futuramente utilizar WebSocket para sincronização.

Exemplo:

```text
PC
 │
 │ PATCH /tasks/123
 ▼
FastAPI
 │
 ├── PostgreSQL
 │
 └── WebSocket event
          │
          ▼
       Celular
```

Eventos:

```text
task.created
task.updated
task.deleted
task.moved

board.updated
column.created
column.updated
column.deleted
```

---

# 17. Sincronização

Objetivo:

> Uma alteração feita em qualquer dispositivo deve refletir nos outros dispositivos conectados.

Exemplo:

```text
PC
 │
 └── tarefa concluída
          │
          ▼
       Backend
          │
          ▼
     PostgreSQL
          │
          ▼
       WebSocket
          │
          ▼
      Celular
```

---

# 18. Offline-first

Fase futura.

O aplicativo deverá possuir armazenamento local.

Arquitetura:

```text
Flutter
   │
   ├── Local Database
   │
   ├── Sync Engine
   │
   └── API Client
             │
             ▼
          FastAPI
```

Enquanto offline:

```text
Usuário
   │
   ▼
SQLite
   │
   └── operação pendente
```

Quando a conexão retornar:

```text
SQLite
   │
   ▼
Sync Engine
   │
   ▼
FastAPI
   │
   ▼
PostgreSQL
```

---

# 19. Conflitos de sincronização

Futuramente será necessário definir uma estratégia para conflitos.

Exemplo:

```text
PC:
Task.title = "Estudar Flutter"

Celular:
Task.title = "Estudar Dart"
```

Estratégias possíveis:

- Last Write Wins;
- versionamento;
- timestamps;
- resolução manual;
- operações baseadas em eventos.

A estratégia definitiva será definida antes da implementação do Offline-first.

---

# 20. Docker

O ambiente local deverá possuir PostgreSQL em container.

Exemplo conceitual:

```yaml
services:

  postgres:
    image: postgres:17
    environment:
      POSTGRES_DB: taskflow
      POSTGRES_USER: taskflow
      POSTGRES_PASSWORD: taskflow
    ports:
      - "5432:5432"
    volumes:
      - taskflow_postgres:/var/lib/postgresql/data

  api:
    build: ./apps/backend
    ports:
      - "8000:8000"
    depends_on:
      - postgres

volumes:
  taskflow_postgres:
```

Durante o desenvolvimento, o Flutter poderá permanecer fora do Docker.

---

# 21. Configuração

Variáveis de ambiente deverão ser utilizadas.

## `.env.example`

```env
APP_ENV=development

DATABASE_URL=postgresql+asyncpg://taskflow:taskflow@localhost:5432/taskflow

API_HOST=localhost
API_PORT=8000

JWT_SECRET=change-me
```

Segredos reais nunca deverão ser commitados no Git.

---

# 22. Deploy

O ambiente de produção deverá ser compatível com Easypanel.

Arquitetura:

```text
Easypanel
│
├── taskflow-web
│   └── Flutter Web
│
├── taskflow-api
│   └── FastAPI
│
├── taskflow-db
│   └── PostgreSQL
│
└── futuramente
    └── Redis
```

O banco de produção deverá possuir:

- persistência;
- backup;
- credenciais separadas;
- acesso restrito;
- migrations.

---

# 23. Segurança

Requisitos:

- HTTPS em produção;
- senhas com hash seguro;
- JWT;
- validação de entrada;
- autorização por usuário;
- CORS configurado;
- secrets via environment variables;
- SQLAlchemy/queries parametrizadas;
- rate limiting futuramente;
- logs sem dados sensíveis.

Um usuário nunca deverá conseguir acessar um board ou tarefa que não lhe pertence.

---

# 24. Design

A interface deverá priorizar:

- simplicidade;
- produtividade;
- responsividade;
- acessibilidade;
- navegação rápida;
- visual limpo;
- suporte a tema claro/escuro.

O layout deverá adaptar-se a:

```text
Desktop
Tablet
Mobile
```

No desktop:

```text
Sidebar + conteúdo
```

No mobile:

```text
AppBar
Conteúdo
Bottom Navigation
```

---

# 25. MVP v0.1

## Infraestrutura

- [ ] Repositório criado
- [ ] Flutter configurado
- [ ] FastAPI configurado
- [ ] Docker Compose
- [ ] PostgreSQL
- [ ] `.env.example`
- [ ] migrations

## Backend

- [ ] Estrutura FastAPI
- [ ] SQLAlchemy
- [ ] Models
- [ ] Schemas
- [ ] Repositories
- [ ] Services
- [ ] CRUD Boards
- [ ] CRUD Columns
- [ ] CRUD Tasks

## Frontend

- [ ] Estrutura Flutter
- [ ] Theme
- [ ] Router
- [ ] Dashboard
- [ ] Board
- [ ] Column
- [ ] Task Card
- [ ] Task Details
- [ ] Drag & Drop
- [ ] Daily View

## Persistência

- [ ] PostgreSQL
- [ ] API REST
- [ ] Flutter API Client
- [ ] loading states
- [ ] error states

---

# 26. v0.2 — Autenticação

- [ ] Cadastro
- [ ] Login
- [ ] Logout
- [ ] JWT
- [ ] Refresh token
- [ ] Usuário atual
- [ ] Proteção de rotas
- [ ] Autorização

---

# 27. v0.3 — Realtime

- [ ] WebSocket
- [ ] Eventos de tarefa
- [ ] Eventos de board
- [ ] Sincronização Web ↔ Android
- [ ] Reconexão automática
- [ ] Tratamento de eventos duplicados

---

# 28. v0.4 — Offline-first

- [ ] SQLite
- [ ] Cache local
- [ ] fila de operações
- [ ] Sync Engine
- [ ] detecção de conexão
- [ ] resolução de conflitos
- [ ] sincronização após reconexão

---

# 29. v1.0

- [ ] Deploy Easypanel
- [ ] HTTPS
- [ ] domínio
- [ ] backups
- [ ] CI/CD
- [ ] logs
- [ ] monitoramento
- [ ] documentação
- [ ] testes automatizados

---

# 30. Futuras funcionalidades

Possibilidades:

- [ ] Labels
- [ ] Tags
- [ ] Subtarefas
- [ ] Checklists
- [ ] Comentários
- [ ] Anexos
- [ ] Notificações
- [ ] Tarefas recorrentes
- [ ] Calendário
- [ ] Timeline
- [ ] Filtros
- [ ] Pesquisa
- [ ] Atalhos de teclado
- [ ] PWA
- [ ] Estatísticas
- [ ] Histórico de alterações
- [ ] Activity log
- [ ] Compartilhamento de boards
- [ ] Colaboração em equipe
- [ ] Permissões
- [ ] Integração com calendário
- [ ] API pública

---

# 31. Princípios de desenvolvimento

## Backend

Seguir separação:

```text
Router
   ↓
Schema
   ↓
Service
   ↓
Repository
   ↓
Database
```

Evitar colocar regras de negócio diretamente nos endpoints.

## Frontend

Seguir separação:

```text
UI
 ↓
State Management
 ↓
Repository
 ↓
API Client
```

A interface não deverá realizar chamadas HTTP diretamente sempre que houver uma camada de repository adequada.

---

# 32. Testes

## Backend

Testar:

- autenticação;
- autorização;
- CRUD;
- validação;
- regras de negócio;
- migrations;
- casos de erro.

## Frontend

Testar:

- widgets;
- providers;
- repositories;
- estados;
- navegação;
- componentes principais.

## Integração

Testar:

```text
Flutter
   ↓
FastAPI
   ↓
PostgreSQL
```

---

# 33. Critérios de sucesso do MVP

O MVP será considerado funcional quando for possível:

1. iniciar PostgreSQL e FastAPI localmente;
2. abrir o Flutter Web;
3. criar um board;
4. criar colunas;
5. criar tarefas;
6. mover tarefas entre colunas;
7. editar tarefas;
8. marcar tarefas como concluídas;
9. visualizar tarefas do dia;
10. fechar e reiniciar os serviços sem perder os dados.

---

# 34. Comandos esperados

Inicialização:

```bash
docker compose up -d
```

Backend:

```bash
cd apps/backend
uv run fastapi dev app/main.py
```

Frontend:

```bash
cd apps/frontend
flutter pub get
flutter run -d chrome
```

Android:

```bash
flutter run
```

Testes:

```bash
pytest
flutter test
```

---

# 35. Roadmap resumido

```text
                    TASKFLOW

                       │
                       ▼
                 ┌───────────┐
                 │    MVP    │
                 └─────┬─────┘
                       │
             ┌─────────┴─────────┐
             ▼                   ▼
          Flutter             FastAPI
             │                   │
             └─────────┬─────────┘
                       ▼
                   PostgreSQL
                       │
                       ▼
                 Autenticação
                       │
                       ▼
                    Realtime
                       │
                       ▼
                  Offline-first
                       │
                       ▼
                    Easypanel
                       │
                       ▼
                     v1.0
```

---

# 36. Definição final da stack

| Camada | Tecnologia |
|---|---|
| Web | Flutter Web |
| Mobile | Flutter / Android |
| Linguagem frontend | Dart |
| Backend | FastAPI |
| Linguagem backend | Python |
| ORM | SQLAlchemy |
| Migrations | Alembic |
| Banco | PostgreSQL |
| Auth | JWT |
| Realtime | WebSocket |
| Local storage futuro | SQLite |
| Containers | Docker |
| Orquestração local | Docker Compose |
| Deploy | Easypanel |
| State management | Riverpod |
| Navegação | GoRouter |
| UI | Material 3 |

---

## Estado atual

**Projeto:** TaskFlow  
**Versão:** 0.1 — Especificação inicial  
**Objetivo:** Aplicação multiplataforma de gerenciamento de tarefas  
**Frontend:** Flutter/Dart  
**Backend:** FastAPI/Python  
**Banco:** PostgreSQL  
**Local:** Docker Compose  
**Produção:** Easypanel  
**Sincronização:** WebSocket (fase futura)  
**Offline-first:** fase futura
