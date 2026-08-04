# TaskFlow — Especificação Técnica & Arquitetura do Sistema

> Documento consolidado a partir de: `TASKFLOW_SPEC.md`, `DESIGN_SYSTEM.md`, `README.md`, protótipo HTML/CSS/JS (`board.html`, `daily.html`, `dashboard.html`, `history.html`, `task.html`, `styles.css`, `app.js`) e das referências visuais (mockups de Kanban e Detalhe de Tarefa, logo `logo_taskflow.png`).
>
> **Nota metodológica:** o protótipo HTML entregue possui limitações conhecidas (ícones não renderizados, dimensões e espaçamentos divergentes do especificado). Nesses pontos, este documento adota o `DESIGN_SYSTEM.md` e as imagens de referência como fonte primária da verdade, e registra as divergências encontradas na seção 3.6.

**Status:** Planejamento → Especificação consolidada
**Versão do documento:** 1.0
**MVP alvo:** v0.1
**Stack principal:** Flutter · Dart · FastAPI · PostgreSQL · Docker

---

## 1. Visão Geral & Objetivos do Projeto

### 1.1 Resumo da proposta

TaskFlow é uma aplicação pessoal de gerenciamento de tarefas, multiplataforma (Web e Android, com Desktop/iOS previstos para versões futuras), que combina três modelos de visualização sobre a mesma base de dados:

- **Kanban por projeto (Board):** colunas configuráveis, cards de tarefa, drag & drop.
- **Visão Diária:** lista consolidada das tarefas que vencem hoje ou estão atrasadas, independentemente do board a que pertencem.
- **Dashboard:** resumo de produtividade (tarefas concluídas/pendentes do dia, progresso percentual por projeto).

O diferencial em relação a ferramentas como Trello não é o Kanban em si, mas a combinação **Kanban + Visão Diária + sincronização multiplataforma em tempo real**, pensada para uso pessoal e não para colaboração em equipe (nesta fase).

### 1.2 Objetivo principal

Entregar uma aplicação de produtividade rápida, responsiva e visualmente consistente, capaz de administrar múltiplos projetos e tarefas a partir de uma interface única, mantendo os dados sincronizados entre dispositivos.

### 1.3 Objetivos técnicos (projeto como laboratório de estudo)

O desenvolvimento serve também como prática dirigida nas seguintes áreas:

| Frente | Tópicos |
|---|---|
| Frontend | Flutter, Dart, arquitetura em camadas, Riverpod, GoRouter |
| Backend | FastAPI, APIs REST, autenticação JWT, WebSocket |
| Dados | PostgreSQL, SQLAlchemy, Alembic, cache local, Offline-first |
| Infraestrutura | Docker, Docker Compose, CI/CD, deploy em Easypanel |

### 1.4 Escopo do MVP (v0.1)

O MVP é considerado **funcional** quando, localmente, for possível:

1. subir PostgreSQL e FastAPI via Docker Compose;
2. abrir o Flutter Web;
3. criar um board (projeto);
4. criar colunas dentro do board;
5. criar tarefas e posicioná-las em colunas;
6. mover tarefas entre colunas (drag & drop);
7. editar tarefas (título, descrição, prioridade, prazo, projeto);
8. marcar tarefas como concluídas e reabri-las;
9. visualizar a Visão Diária (tarefas de hoje + atrasadas);
10. reiniciar os serviços sem perder dados (persistência real em PostgreSQL).

Fora do escopo do MVP: autenticação, tempo real, modo offline, colaboração multiusuário — todos tratados como versões subsequentes.

### 1.5 Visões futuras (v0.2 → v1.0)

| Versão | Entrega central | Principais itens |
|---|---|---|
| **v0.1 — MVP** | CRUD completo local | Boards, colunas, tarefas, drag & drop, Visão Diária, persistência em PostgreSQL |
| **v0.2 — Autenticação** | Multiusuário seguro | Cadastro, login, logout, JWT + refresh token, proteção de rotas, autorização por usuário |
| **v0.3 — Realtime** | Sincronização entre dispositivos | WebSocket, eventos `task.*`/`board.*`/`column.*`, reconexão automática, deduplicação de eventos |
| **v0.4 — Offline-first** | Uso sem conexão | SQLite local, fila de operações pendentes, Sync Engine, resolução de conflitos |
| **v1.0 — Produção** | Publicação estável | Deploy Easypanel, HTTPS, domínio próprio, backups, CI/CD, monitoramento, testes automatizados |

Funcionalidades adicionais mapeadas para depois do v1.0 (backlog de produto, não priorizado): labels/tags, subtarefas, checklists, comentários, anexos, notificações, tarefas recorrentes, calendário, timeline, filtros, busca avançada, atalhos de teclado, PWA, estatísticas, log de atividades, compartilhamento e permissões de board, integração com calendário externo, API pública.

---

## 2. Arquitetura de Sistemas & Stack Tecnológica

### 2.1 Diagrama de arquitetura — MVP (v0.1)

```text
                         ┌───────────────────────────┐
                         │          CLIENTES          │
                         ├─────────────┬───────────────┤
                         │ Flutter Web │ Flutter Android│
                         └──────┬──────┴───────┬───────┘
                                │               │
                                └───────┬───────┘
                                        │  HTTPS (REST/JSON)
                                        ▼
                         ┌───────────────────────────┐
                         │           FastAPI           │
                         │  Router → Schema → Service   │
                         │        → Repository          │
                         │  (Auth/JWT previsto em v0.2)  │
                         └──────────────┬───────────────┘
                                        │  SQLAlchemy + Alembic
                                        ▼
                         ┌───────────────────────────┐
                         │          PostgreSQL          │
                         └───────────────────────────┘
```

### 2.2 Diagrama de arquitetura — Alvo (v0.3 / v0.4)

```text
      Flutter (Web / Android)
             │
             ├── API Client ──── REST ────────► FastAPI ─────► PostgreSQL
             │
             ├── WebSocket Client ── Realtime ──► FastAPI ── broadcast ──► outros clientes conectados
             │
             └── Local Database (SQLite)
                      │
                      ├── operação pendente (offline)
                      └── Sync Engine ── ao reconectar ──► FastAPI ──► PostgreSQL
```

Fluxo de sincronização entre dispositivos (exemplo — tarefa concluída no PC refletindo no celular):

```text
PC ── tarefa concluída ──► FastAPI ──► PostgreSQL ──► WebSocket event ──► Celular
```

Eventos de domínio previstos: `task.created`, `task.updated`, `task.deleted`, `task.moved`, `board.updated`, `column.created`, `column.updated`, `column.deleted`.

### 2.3 Stack tecnológica

| Camada | Tecnologia | Observações |
|---|---|---|
| Frontend Web/Mobile | **Flutter** / **Dart** | Base única de código para Web e Android |
| UI Kit | Material 3 | Tema customizado conforme seção 5 |
| Gerenciamento de estado | Riverpod | Camada `State Management` entre UI e Repository |
| Navegação | GoRouter | — |
| Cliente HTTP | `http` / cliente REST | Nunca chamado direto da UI (ver seção 2.5) |
| Cliente Realtime | WebSocket client | A partir da v0.3 |
| Persistência local (futuro) | SQLite | Suporte a Offline-first (v0.4) |
| Backend | **FastAPI** (Python) | Roteador REST assíncrono |
| Validação/Serialização | Pydantic | Schemas de entrada/saída |
| ORM | SQLAlchemy | Assíncrono (`postgresql+asyncpg`) |
| Migrations | Alembic | Versionamento de schema |
| Banco de dados | **PostgreSQL 17** | Fonte única de verdade dos dados |
| Autenticação | JWT + refresh token | A partir da v0.2 |
| Realtime | WebSocket (nativo FastAPI) | A partir da v0.3 |
| Containerização | Docker + Docker Compose | Ambiente local reproduzível |
| Deploy | Easypanel | `taskflow-web`, `taskflow-api`, `taskflow-db`, futuramente Redis |
| Reverse proxy (se necessário) | Nginx / Caddy | Produção |
| Testes | `pytest` (backend), `flutter test` (frontend) | Cobertura de CRUD, auth, widgets, providers |

### 2.4 Estrutura de pastas do repositório (monorepo)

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

### 2.5 Princípios de camadas

```text
Backend:  Router → Schema → Service → Repository → Database
Frontend: UI → State Management → Repository → API Client
```

Regra de arquitetura: regra de negócio nunca fica no endpoint (backend) nem em chamadas HTTP diretas na UI (frontend) — ambas as camadas passam obrigatoriamente por `Service`/`Repository`.

### 2.6 Execução local (referência rápida)

```bash
docker compose up -d                     # PostgreSQL (+ API, se containerizada)

cd apps/backend && uv run fastapi dev app/main.py   # http://localhost:8000  (docs em /docs)

cd apps/frontend && flutter run -d chrome            # http://localhost:3000
```

---

## 3. Design System & UI Guidelines

> Fonte primária: `DESIGN_SYSTEM.md` v1.0, validado contra os mockups de referência (Kanban e Detalhe de Tarefa) e o logo oficial.

### 3.1 Princípios

1. **Clareza e foco no conteúdo** — a interface é um plano de fundo discreto; sem elementos decorativos.
2. **Monocromático soft** — tons neutros dominantes; cor só aparece em estados de alerta/prioridade.
3. **Bordas suaves (soft radius)** — cantos arredondados consistentes em toda superfície interativa.
4. **Whitespace generoso** — respiro visual amplo, especialmente em telas de detalhe.

### 3.2 Paleta de cores

**Neutros de fundo e superfície**

| Aplicação | Variável | Hex | Uso |
|---|---|---|---|
| Fundo geral | `surface-background` | `#FAFAFA` / `#F8F9FA` | Fundo da aplicação |
| Card / Superfície | `surface-card` | `#FFFFFF` | Cards, diálogos, containers |
| Coluna / Sidebar | `surface-subtle` | `#F4F4F5` | Colunas Kanban, sidebar, inputs |
| Bordas sutis | `border-subtle` | `#E4E4E7` | Contorno de todas as superfícies |
| Hover / Focus | `surface-hover` | `#EAEAEA` | Estado de foco/hover |

**Tipografia e ações**

| Aplicação | Variável | Hex | Uso |
|---|---|---|---|
| Texto principal | `text-primary` | `#18181B` | Títulos, nomes de tarefas |
| Texto secundário | `text-secondary` | `#71717A` | Descrições, datas, metadados |
| Botão primário (fundo) | `btn-primary-bg` | `#27272A` | Ações principais (Salvar, Criar) |
| Botão primário (texto) | `btn-primary-text` | `#FFFFFF` | Texto/ícone sobre botão primário |

**Destaque — exclusivo para prioridade/prazo**

| Nível | Hex | Semântica |
|---|---|---|
| Baixa | `#A1A1AA` | Cinza muted |
| Normal | `#71717A` | Cinza neutro |
| Alta | `#D97706` | Âmbar suave |
| Urgente / Atrasada | `#DC2626` | Vermelho suave |

### 3.3 Geometria e bordas

| Elemento | Radius | Borda |
|---|---|---|
| Cards de tarefa e inputs (`radius-md`) | `12px` | `1px solid #E4E4E7` |
| Colunas e modais (`radius-lg`) | `16px` | `1px solid #E4E4E7` |
| Botões e badges (`radius-sm`) | `8px` | conforme variante |
| Avatar | `50%` (circular) | — |

### 3.4 Tipografia e espaçamento

Escala de referência (tokens em `pt`, base para Flutter/Material 3):

| Papel | Tamanho | Peso | Observação |
|---|---|---|---|
| Display / `h1` | 24pt | Bold (700) | Letter-spacing `-0.5px` |
| Título de seção / board (`h2`) | 18pt | SemiBold (600) | — |
| Título de coluna/card (`h3`) | 14pt | Medium (500) | — |
| Corpo / texto base (`body`) | 13pt | Regular (400) | Line-height `1.5` |
| Legenda / captions / badges | 11pt | Regular (400) | `text-secondary` |

Fonte: Sans-serif de sistema (Inter, Roboto, ou fonte nativa Material 3).

Espaçamento entre cards dentro de uma coluna: `8px`. Padding de coluna Kanban: `16px`. Padding de área de conteúdo (desktop): `32px`.

### 3.5 Padrão de ícones

Estilo: **line icons monocromáticos**, equivalentes ao conjunto *Material Design Rounded*, renderizados como SVG inline (sem dependências externas de ícone), seguindo os parâmetros já usados nos ícones funcionais do protótipo (`viewBox="0 0 24 24"`, `stroke="currentColor"`, `stroke-width="1.8"`, `stroke-linecap="round"`, `stroke-linejoin="round"`).

Tamanhos por contexto (classe CSS → uso):

| Classe | Tamanho | Onde é usado |
|---|---|---|
| `.brand-mark` | 29px | Logo na sidebar |
| `.nav-icon` | 22px | Itens de navegação (Visão Diária, Projetos, Histórico) |
| `.icon-lg` | 21px | Ícones grandes de topbar/ação |
| `.icon` | 18px | Busca, avatar, voltar |
| `.card-icon` | 15px | Metadados dentro de cards de tarefa |

Inventário de ícones necessários por ação (mapeados a partir do protótipo):

| Nome do ícone | Ação/contexto | Status no protótipo |
|---|---|---|
| `add-task` | Botão "Nova tarefa" (board) | Placeholder não renderizado |
| `column-add` | Botão "Adicionar coluna" (board) | Placeholder não renderizado |
| `priority` | Indicador de prioridade em card | Placeholder não renderizado |
| `drag` | Alça de arraste em card | Placeholder não renderizado |
| `done` | Indicador de conclusão em card/coluna | Placeholder não renderizado |
| `calendar-small` | Data/prazo em card e Visão Diária | Placeholder não renderizado |
| `event-busy` | Indicador de tarefa atrasada | Placeholder não renderizado |
| checkbox / check | Marcar tarefa concluída (Visão Diária) | Implementado (texto `✓`, não SVG) |
| busca (lupa) | Campo de busca | Implementado |
| voltar (seta) | Botão "Voltar" (detalhe de tarefa) | Implementado |
| avatar (usuário) | Ícone de perfil na topbar | Implementado |
| logo/brand | Marca na sidebar | Implementado (placeholder genérico, ver 3.6) |

### 3.6 Divergências identificadas entre protótipo HTML e fonte da verdade

Estas divergências foram resolvidas a favor do Design System / imagens de referência e devem orientar a implementação final:

| # | Divergência | Fonte do conflito | Decisão adotada |
|---|---|---|---|
| 1 | Ícones de ação não renderizam — o HTML expõe literalmente a string `{svg("nome","classe")}` no DOM (visível nas duas imagens de referência). | `board.html`, `daily.html` | Existe um helper `svg(name, className)` que deveria ser expandido em markup `<svg>` real em tempo de build/render, mas não foi compilado neste export estático. Implementação final deve gerar o SVG real para os ícones listados em 3.5, seguindo o mesmo padrão dos ícones já funcionais (nav, busca, avatar, voltar). |
| 2 | Largura da sidebar: CSS usa `--side: 220px`. | `styles.css` | Design System define `240px` para desktop/web. Adotar **240px** como padrão oficial. |
| 3 | Marca (brand mark) da sidebar é um retângulo com check genérico; o logo oficial (`logo_taskflow.png`) é um monograma "T" com selo de checkbox. | `board.html` (SVG inline) vs. `logo_taskflow.png` | Substituir o placeholder inline pelo asset oficial do logo em produção. |
| 4 | Formato de data inconsistente: card do board mostra `15/08/2026` (DD/MM/AAAA), o input de data no detalhe da tarefa renderiza `08/15/2026` (MM/DD/AAAA, formato do input nativo `type="date"` no locale do navegador). | `board.html` vs. `task.html` | Padronizar exibição em **DD/MM/AAAA**, consistente com o locale `pt-BR` da aplicação; o input nativo deve ser normalizado por um `DatePicker` customizado no Flutter em vez de depender do formato de locale do navegador. |
| 5 | O `<select>` de Status no detalhe da tarefa oferece apenas `A Fazer`, `Em andamento`, `Concluído` — sem `Backlog`, que existe como coluna no board. | `task.html` | Como colunas são configuráveis por board (ver seção 4.1), o campo funcional não deve ser um enum fixo de status, e sim referência direta a `column_id`. O `<select>` de "Status" no detalhe da tarefa deve listar dinamicamente as colunas do board selecionado. |
| 6 | Cabeçalhos duplicam o nome do produto/projeto em telas diferentes (ex.: sidebar mostra "TaskFlow", breadcrumb mostra "Projetos / TaskFlow", e o board repete "TaskFlow" como `h1`). | `board.html` | Ver regra de hierarquia de cabeçalhos em 3.7 — mantido apenas porque cada instância cumpre um papel de navegação distinto, não é duplicidade redundante. |

### 3.7 Hierarquia de cabeçalhos (evitar duplicidade de nomes)

Para não repetir "TaskFlow" ou o nome de um projeto sem necessidade, cada nível de cabeçalho tem uma responsabilidade única:

| Nível | Conteúdo | Papel |
|---|---|---|
| **Sidebar → Brand** | Sempre "TaskFlow" (nome do produto) + logo | Identidade fixa do app, nunca muda entre telas |
| **Topbar → Breadcrumb** | Trilha de navegação (ex.: `Projetos / TaskFlow`, `Visão Diária`, `Histórico`) | Contexto de "onde estou", nunca repete o nome do produto — usa o nome da seção/projeto |
| **Header do Board / Página** | `h1` com o nome específico do projeto/seção + subtítulo descritivo (ex.: `TaskFlow` / "Projeto pessoal de produtividade") | Título da página em si, com foco no conteúdo — só deve repetir o nome do breadcrumb quando for literalmente o assunto da página (ex.: board "TaskFlow" dentro do produto "TaskFlow" é coincidência de nomenclatura do usuário, não erro de design) |

Regra prática: **Dashboard/Projetos** (visão de lista) não deve repetir "TaskFlow" no `h1` — usa saudação/contexto ("Bom dia!"); apenas a página de um board específico usa o nome do projeto como `h1`, conforme já implementado em `dashboard.html` vs. `board.html`.

### 3.8 Componentes principais

**Card de tarefa** — fundo `#FFFFFF`, borda `1px solid #E4E4E7`, radius `12px`, padding `12px 16px`, sombra opcional `0 1px 2px rgba(0,0,0,0.03)`. Título em `text-primary`, metadados em `text-secondary`.

**Coluna Kanban** — fundo `#F4F4F5`, radius `16px`, padding `16px`, gap entre cards `8px`.

**Botões** — Primário: fundo `#27272A`, texto `#FFFFFF`, radius `8px`, sem sombra. Secundário: fundo `#F4F4F5` ou transparente com borda `#E4E4E7`, texto `#18181B`, radius `8px`.

**Inputs/Selects** — fundo `#FFFFFF`/`#FAFAFA`, borda `1px solid #E4E4E7`, radius `8–12px`, padding `10px 14px`.

### 3.9 Layout responsivo

| Breakpoint | Sidebar | Kanban | Formulários |
|---|---|---|---|
| Desktop (Web) | Fixa, 240px, à esquerda | Colunas lado a lado com scroll horizontal | Grid 2 colunas |
| Mobile (Android) | `BottomNavigationBar` ou `Drawer` simples | Rolagem horizontal entre colunas ou abas por coluna | Coluna única |

---

## 4. Modelagem de Dados & Endpoints de API

### 4.1 Entidades principais e relacionamento

```text
User
 │
 └──< Board
        │
        └──< Column
               │
               └──< Task
```

Observação de arquitetura: `Task` referencia tanto `board_id` quanto `column_id` diretamente (desnormalização intencional), permitindo consultas de "todas as tarefas de um board" sem join adicional pela coluna, além de sustentar a Visão Diária, que consulta tarefas de todos os boards do usuário por `due_date`.

**Entidades futuras** (fora do MVP): `labels`, `task_labels`, `comments`, `attachments`, `checklists`, `checklist_items`, `notifications`, `activity_logs`, `refresh_tokens`.

### 4.2 Campos por entidade

**User** (necessário a partir da v0.2, mas modelado desde o MVP para não quebrar FKs)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | UUID / int | PK |
| `email` | string | único |
| `password_hash` | string | hash seguro (não armazenar senha em texto puro) |
| `name` | string | — |
| `created_at` / `updated_at` | timestamp | — |

**Board**

| Campo | Tipo | Observação |
|---|---|---|
| `id` | UUID / int | PK |
| `name` | string | ex.: "TaskFlow", "Estudos", "Minecraft" |
| `description` | string, opcional | — |
| `owner_id` (`user_id`) | FK → User | proprietário |
| `created_at` / `updated_at` | timestamp | — |

**Column**

| Campo | Tipo | Observação |
|---|---|---|
| `id` | UUID / int | PK |
| `board_id` | FK → Board | — |
| `name` | string | ex.: Backlog, A Fazer, Em andamento, Concluído |
| `position` | int | ordenação horizontal das colunas |
| `created_at` / `updated_at` | timestamp | — |

**Task**

| Campo | Tipo | Observação |
|---|---|---|
| `id` | UUID / int | PK |
| `title` | string | — |
| `description` | text, opcional | — |
| `priority` | enum: `baixa` \| `normal` \| `alta` \| `urgente` | valor fixo, independente da coluna |
| `due_date` | date, opcional | usado pela Visão Diária (hoje/atrasada) |
| `board_id` | FK → Board | — |
| `column_id` | FK → Column | determina o status funcional (ver 3.6, item 5) |
| `position` | int | ordenação vertical dentro da coluna |
| `user_id` | FK → User | dono/criador da tarefa |
| `created_at` / `updated_at` | timestamp | — |

Prioridades válidas: `Baixa`, `Normal`, `Alta`, `Urgente` — mapeadas 1:1 com as cores de destaque da seção 3.2.

### 4.3 Contratos de API RESTful

**Auth** (v0.2)

```http
POST /auth/register
POST /auth/login
POST /auth/refresh
POST /auth/logout
GET  /auth/me
```

**Boards**

```http
GET    /boards
POST   /boards
GET    /boards/{id}
PATCH  /boards/{id}
DELETE /boards/{id}
```

**Columns**

```http
GET    /boards/{board_id}/columns
POST   /boards/{board_id}/columns
PATCH  /columns/{id}
DELETE /columns/{id}
```

**Tasks**

```http
GET    /boards/{board_id}/tasks
POST   /boards/{board_id}/tasks
GET    /tasks/{id}
PATCH  /tasks/{id}
DELETE /tasks/{id}
```

**Daily Tasks** (alimenta a Visão Diária, agregando tarefas de todos os boards do usuário)

```http
GET /tasks/today
GET /tasks/overdue
GET /tasks/upcoming
```

### 4.4 Notas de segurança sobre a API

- Toda rota de `boards`/`columns`/`tasks` deve validar que o recurso pertence ao usuário autenticado (autorização por `user_id`), impedindo acesso cruzado entre contas.
- Entrada validada via Pydantic; consultas sempre parametrizadas via SQLAlchemy (nunca SQL concatenado) — detalhado na seção 6.3.
- CORS restrito às origens conhecidas (Web app e, futuramente, domínio de produção).
- Segredos (JWT secret, credenciais de banco) apenas via variáveis de ambiente — nunca commitados no repositório.
- Tratamento completo de autenticação, tokens e injeção de SQL: ver seção 6.

---

## 5. Exemplo de Implementação no Flutter

Configuração de `ThemeData` global (Material 3), aplicando os tokens exatos definidos na seção 3:

```dart
import 'package:flutter/material.dart';

/// Tokens de cor — espelham DESIGN_SYSTEM.md §2
class TaskFlowColors {
  static const surfaceBackground = Color(0xFFFAFAFA);
  static const surfaceCard       = Color(0xFFFFFFFF);
  static const surfaceSubtle     = Color(0xFFF4F4F5);
  static const borderSubtle      = Color(0xFFE4E4E7);
  static const surfaceHover      = Color(0xFFEAEAEA);

  static const textPrimary   = Color(0xFF18181B);
  static const textSecondary = Color(0xFF71717A);

  static const btnPrimaryBg   = Color(0xFF27272A);
  static const btnPrimaryText = Color(0xFFFFFFFF);

  // Prioridade / prazo — uso exclusivo em indicadores, nunca em UI geral
  static const priorityLow     = Color(0xFFA1A1AA);
  static const priorityNormal  = Color(0xFF71717A);
  static const priorityHigh    = Color(0xFFD97706);
  static const priorityUrgent  = Color(0xFFDC2626);
}

/// Tokens de radius — DESIGN_SYSTEM.md §4
class TaskFlowRadius {
  static const sm = 8.0;   // botões, badges
  static const md = 12.0;  // cards, inputs
  static const lg = 16.0;  // colunas, modais
}

final ThemeData taskFlowTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: TaskFlowColors.surfaceBackground,

  colorScheme: const ColorScheme.light(
    surface: TaskFlowColors.surfaceCard,
    onSurface: TaskFlowColors.textPrimary,
    primary: TaskFlowColors.btnPrimaryBg,
    onPrimary: TaskFlowColors.btnPrimaryText,
    outline: TaskFlowColors.borderSubtle,
    error: TaskFlowColors.priorityUrgent,
  ),

  // Escala tipográfica — DESIGN_SYSTEM.md §3
  textTheme: const TextTheme(
    displayLarge: TextStyle( // h1 / display
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: TaskFlowColors.textPrimary,
    ),
    headlineSmall: TextStyle( // h2 / título de seção
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: TaskFlowColors.textPrimary,
    ),
    titleMedium: TextStyle( // h3 / título de coluna e card
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: TaskFlowColors.textPrimary,
    ),
    bodyMedium: TextStyle( // corpo de texto
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: TaskFlowColors.textPrimary,
    ),
    labelSmall: TextStyle( // legendas, badges
      fontSize: 11,
      fontWeight: FontWeight.w400,
      color: TaskFlowColors.textSecondary,
    ),
  ),

  cardTheme: CardThemeData(
    color: TaskFlowColors.surfaceCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.md),
      side: const BorderSide(color: TaskFlowColors.borderSubtle, width: 1),
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: TaskFlowColors.btnPrimaryBg,
      foregroundColor: TaskFlowColors.btnPrimaryText,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      backgroundColor: TaskFlowColors.surfaceSubtle,
      foregroundColor: TaskFlowColors.textPrimary,
      side: const BorderSide(color: TaskFlowColors.borderSubtle),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      ),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: TaskFlowColors.surfaceCard,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.btnPrimaryBg, width: 1.5),
    ),
  ),

  dividerTheme: const DividerThemeData(
    color: TaskFlowColors.borderSubtle,
    thickness: 1,
  ),
);

/// Helper de mapeamento prioridade → cor, para uso em indicadores de card
/// (bolinha de prioridade, badge de "Atrasada" etc — DESIGN_SYSTEM.md §2.3)
Color priorityColor(String priority) {
  switch (priority) {
    case 'baixa':
      return TaskFlowColors.priorityLow;
    case 'alta':
      return TaskFlowColors.priorityHigh;
    case 'urgente':
      return TaskFlowColors.priorityUrgent;
    case 'normal':
    default:
      return TaskFlowColors.priorityNormal;
  }
}
```

Este tema deve ser aplicado em `lib/core/theme/` (ver estrutura de pastas, seção 2.4), consumido em `main.dart` via `MaterialApp(theme: taskFlowTheme, ...)`, garantindo que Web e Android compartilhem exatamente a mesma superfície visual descrita neste documento.

---

## 6. Segurança — Tokens, Autenticação & Proteção contra Injeção

> Esta seção detalha e formaliza como decisão de arquitetura os pontos de segurança levantados na revisão do projeto. Deve ser tratada como requisito do **v0.2 (Autenticação)**, não como item de "futuramente".

### 6.1 Armazenamento de tokens por plataforma

O maior risco não é o algoritmo do JWT, é **onde o token fica guardado no cliente**.

| Token | Web (Flutter Web) | Android (Flutter) |
|---|---|---|
| Access token | Apenas em memória (state do app) — nunca em `localStorage`/`sessionStorage` | Em memória; opcionalmente cacheado em `flutter_secure_storage` |
| Refresh token | Cookie `httpOnly` + `Secure` + `SameSite=Strict`, setado pelo FastAPI na resposta de `/auth/login` — o JS do app nunca tem acesso a ele | `flutter_secure_storage` (Android Keystore), nunca `SharedPreferences` puro |

Justificativa: no Web, `localStorage` é legível por qualquer script executado na página — um XSS isolado é suficiente para roubar a sessão inteira. Com o refresh token em cookie `httpOnly`, mesmo um XSS não consegue lê-lo; o pior cenário passa a ser o uso do access token de curta duração até ele expirar.

Isso muda o contrato de `/auth/refresh`: ele passa a ler o refresh token do cookie automaticamente, sem recebê-lo no corpo da requisição.

### 6.2 Ciclo de vida do token

- **Access token:** vida curta — 10 a 15 minutos.
- **Refresh token:** vida mais longa (dias), mas com **rotation**: a cada uso em `/auth/refresh`, o token antigo é invalidado e um novo é emitido. O cliente nunca reutiliza o mesmo refresh token duas vezes.
- **Detecção de reuso (reuse detection):** refresh tokens são armazenados **hasheados** (nunca em texto puro) na tabela `refresh_tokens`, com os campos `id`, `user_id`, `token_hash`, `family_id`, `issued_at`, `expires_at`, `revoked_at`. Se um token já usado/revogado for apresentado novamente, isso indica token comprometido em uso paralelo por outra sessão — a API deve revogar **toda a família** (`family_id`) imediatamente e exigir novo login. Sem essa checagem, um refresh token vazado uma única vez pode ser reutilizado indefinidamente até a expiração natural.
- **Claims obrigatórias no JWT:** `iss`, `aud`, `iat`, `exp`, `sub` (user id) e `jti` (id único do token, necessário para permitir revogação pontual em logout).
- **Algoritmo:** `HS256` é suficiente enquanto a própria API for a única emissora e verificadora do token. Se o WebSocket (v0.3) ou outro serviço interno passar a validar tokens de forma independente, migrar para `RS256` (par de chaves assimétrico), evitando que todo verificador precise conhecer o segredo simétrico.
- **Gestão do segredo:** `JWT_SECRET` no `.env.example` é aceitável apenas em desenvolvimento. Em produção, deve vir de um secret manager / Docker secret do Easypanel — nunca de arquivo versionado — com suporte a `kid` no header do token para permitir rotação do segredo sem invalidar sessões ativas na transição.

### 6.3 Prevenção de SQL Injection

O risco de SQL Injection no TaskFlow é baixo por escolha de stack, mas só **se as regras abaixo forem seguidas de forma disciplinada** durante todo o desenvolvimento:

- **Nunca concatenar ou usar f-string para montar SQL com dado de entrada.** Toda query deve passar pelo ORM (SQLAlchemy) ou, quando SQL cru for estritamente necessário (relatórios, migrations complexas), usar `text()` do SQLAlchemy **sempre** com bind parameters (`:param`), nunca interpolação de string Python.

  ```python
  # Errado — vulnerável a SQL Injection
  query = f"SELECT * FROM tasks WHERE title = '{title}'"

  # Correto — parametrizado, mesmo em SQL cru
  from sqlalchemy import text
  query = text("SELECT * FROM tasks WHERE title = :title")
  result = await session.execute(query, {"title": title})
  ```

- **Toda entrada de rota, query string e body passa por schema Pydantic antes de tocar o banco** — isso barra tipos inesperados e também acidentes como um `ORDER BY` dinâmico montado direto a partir de um parâmetro do usuário (outro vetor comum de injection, mesmo usando ORM). Campos de ordenação/filtro dinâmico devem ser validados contra uma lista fixa de colunas permitidas (`allowlist`), nunca aceitos como string livre.
- **Least privilege no banco:** o usuário PostgreSQL usado pela aplicação (`taskflow` no `docker-compose.yml`) não deve ter permissão de `DROP`/`ALTER` em produção — apenas `SELECT`/`INSERT`/`UPDATE`/`DELETE` nas tabelas da aplicação. Migrations rodam com uma role separada, com mais privilégio, usada só no momento do deploy.
- **Logs sem dado sensível:** erros de banco não devem vazar a query completa com valores do usuário em logs de produção — isso evita que um log comprometido vire fonte de reconhecimento para tentativa de injection.
- **Teste automatizado dedicado:** incluir na suíte de `pytest` (seção 32 do escopo original) ao menos um caso por endpoint que aceite texto livre (`title`, `description`, `name` de board/coluna), enviando payloads clássicos de SQL Injection (`' OR '1'='1`, `'; DROP TABLE tasks; --`) e validando que a aplicação trata como texto comum, sem erro de banco ou comportamento anômalo.

### 6.4 Rate limiting em endpoints de autenticação

Movido do backlog genérico ("rate limiting futuramente") para dentro do escopo do **v0.2**: `/auth/login` e `/auth/refresh` sem limite de tentativas são o alvo primário de brute force e credential stuffing. Um limitador simples por IP + email (ex.: 5 tentativas / 5 minutos, com backoff progressivo) já reduz a maior parte do risco sem exigir infraestrutura adicional nesta fase.

### 6.5 Logout efetivo

Sem controle de estado no servidor, "logout" no cliente apenas descarta o token localmente — se o token já havia sido copiado por um atacante, ele continua válido até expirar. Com a tabela `refresh_tokens` (seção 6.2), `/auth/logout` revoga o refresh token correspondente no banco; o access token de vida curta expira naturalmente em minutos, o que é uma janela de exposição residual aceitável.

### 6.6 Autenticação no WebSocket (v0.3)

Quando a sincronização em tempo real for implementada, a conexão WebSocket deve validar o token no handshake (token de curta duração assinado, passado por header ou query param de uso único) — nunca assumir que quem abriu a conexão é automaticamente o usuário autenticado. Sem essa validação, o canal de eventos (`task.*`, `board.*`, `column.*`) pode vazar dados de um usuário para a sessão de outro.

### 6.7 Resumo de responsabilidades por versão

| Item | Versão alvo |
|---|---|
| Hash de senha, JWT básico, proteção de rotas | v0.2 |
| Refresh token rotation + detecção de reuso | v0.2 |
| Refresh token em cookie `httpOnly` (Web) / secure storage (Android) | v0.2 |
| Rate limiting em `/auth/login` e `/auth/refresh` | v0.2 |
| Testes automatizados de SQL Injection nos endpoints de texto livre | v0.2 |
| Autenticação de handshake no WebSocket | v0.3 |
| Migração para `RS256` (se houver verificador externo do token) | v0.3 ou quando aplicável |
| Rotação de `JWT_SECRET` via secret manager + `kid` | v1.0 (deploy Easypanel) |

---

## 7. Outras Melhorias Recomendadas

Pontos adicionais identificados na revisão do projeto, fora do escopo estrito de segurança:

- **Posição de drag & drop com valor fracionário:** usar `position` como decimal (ex.: `1.0`, `1.5`, `2.0`) em vez de inteiro sequencial. Com inteiro, mover um card no meio da coluna exige reindexar todos os outros a cada drag; com fracionário, basta calcular a média entre os vizinhos.
- **Ownership check centralizado:** em vez de repetir a verificação "o recurso pertence ao usuário autenticado" em cada endpoint, implementar como dependency reutilizável do FastAPI (ex.: `Depends(get_owned_board)`), aplicada uniformemente em `boards`, `columns` e `tasks` — reduz o risco de esquecer a checagem em um endpoint novo.
- **Paginação e limites de payload:** `GET /boards/{id}/tasks` sem paginação não escala; faltam também limites de tamanho para `title`/`description` (hoje sem constraint no schema).
- **Migrations desde o MVP:** formalizar Alembic já na v0.1, mesmo rodando apenas local, evitando acumular dívida de schema até a v1.0.
- **Observabilidade cedo:** log estruturado e um endpoint `GET /health` já no MVP facilitam o debug do Docker Compose local e servem de base para o monitoramento previsto na v1.0, sem retrabalho posterior.

---

## Referências consolidadas

- `TASKFLOW_SPEC.md` v0.1 — escopo funcional e roadmap original.
- `DESIGN_SYSTEM.md` v1.0 — tokens de cor, tipografia, radius e tema Flutter base.
- `README.md` (prototype v2) — changelog do protótipo HTML e instruções de teste local.
- Protótipo estático: `board.html`, `daily.html`, `dashboard.html`, `history.html`, `task.html`, `styles.css`, `app.js`.
- Mockups de referência: visão de Kanban (Projetos/TaskFlow) e Detalhe de Tarefa (Implementar autenticação).
- Logo oficial: `logo_taskflow.png`.
