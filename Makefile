# ============================================================
#  TaskFlow — Makefile
#  Monorepo: FastAPI (apps/backend) + Flutter Web/Android (apps/frontend)
#  Browsers: Zen Browser (sem hot reload, CDP indisponível) · Brave · Chrome/Chromium
# ============================================================

APP_NAME     := taskflow
FRONTEND_DIR := apps/frontend
BACKEND_DIR  := apps/backend
WEB_PORT     := 3000
DART_VER     := $(shell dart --version 2>&1 | awk '{print $$4}')
FLUTTER_VER  := $(shell flutter --version 2>&1 | head -1)

# ── Browser detection ──────────────────────────────────────
# Apenas navegadores Chromium suportam o protocolo CDP que o `flutter run -d
# chrome` usa para hot reload sem extensão. Zen Browser é baseado em Firefox
# e não suporta CDP — para ele só resta `web-server --release` (sem hot
# reload, recompila do zero a cada mudança).
ZEN_BIN    := $(shell which zen-browser 2>/dev/null)
BRAVE_BIN  := $(shell which brave 2>/dev/null || which brave-browser 2>/dev/null)
CHROME_BIN := $(shell which google-chrome 2>/dev/null || which chromium 2>/dev/null)

ifdef BRAVE_BIN
  BROWSER     := brave
  BROWSER_BIN := $(BRAVE_BIN)
  HOT_RELOAD  := yes
else ifdef CHROME_BIN
  BROWSER     := chrome
  BROWSER_BIN := $(CHROME_BIN)
  HOT_RELOAD  := yes
else ifdef ZEN_BIN
  BROWSER     := zen-browser
  BROWSER_BIN := $(ZEN_BIN)
  HOT_RELOAD  := no
else
  BROWSER     := none
  BROWSER_BIN :=
  HOT_RELOAD  := no
endif

# ── Colors ──────────────────────────────────────────────────
RESET  := \033[0m
BOLD   := \033[1m
GREEN  := \033[32m
CYAN   := \033[36m
YELLOW := \033[33m
RED    := \033[31m
DIM    := \033[2m

.DEFAULT_GOAL := help

.PHONY: help info \
        up down logs \
        migrate migrate-new backend-dev test-backend \
        run run-zen run-brave run-chrome run-web \
        build-web build-apk build-appbundle \
        test test-coverage analyze fix format watch \
        pub-get pub-upgrade clean doctor devices test-all

# ── Help ───────────────────────────────────────────────────
help:
	@printf "\n"
	@printf "%b\n" "$(BOLD)$(CYAN)  ╔══════════════════════════════════════════╗$(RESET)"
	@printf "%b\n" "$(BOLD)$(CYAN)  ║             TaskFlow — Makefile           ║$(RESET)"
	@printf "%b\n" "$(BOLD)$(CYAN)  ╚══════════════════════════════════════════╝$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🐳 Infraestrutura$(RESET)"
	@printf "%b\n" "  $(GREEN)make up$(RESET)             $(DIM)→ Sobe o Postgres (docker compose up -d)$(RESET)"
	@printf "%b\n" "  $(GREEN)make down$(RESET)           $(DIM)→ Derruba os containers$(RESET)"
	@printf "%b\n" "  $(GREEN)make logs$(RESET)           $(DIM)→ Segue os logs do docker compose$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🐍 Backend (FastAPI)$(RESET)"
	@printf "%b\n" "  $(GREEN)make backend-dev$(RESET)    $(DIM)→ Sobe a API em http://localhost:8000$(RESET)"
	@printf "%b\n" "  $(GREEN)make migrate$(RESET)        $(DIM)→ Aplica as migrations (alembic upgrade head)$(RESET)"
	@printf "%b\n" "  $(GREEN)make migrate-new name=x$(RESET) $(DIM)→ Cria uma nova migration$(RESET)"
	@printf "%b\n" "  $(YELLOW)make test-backend$(RESET)   $(DIM)→ Roda a suíte pytest$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🚀 Frontend (Flutter Web)$(RESET)"
	@printf "%b\n" "  $(GREEN)make run$(RESET)            $(DIM)→ Roda no navegador detectado ($(BROWSER))$(RESET)"
	@printf "%b\n" "  $(GREEN)make run-zen$(RESET)        $(DIM)→ Serve em :$(WEB_PORT) p/ abrir no Zen (sem hot reload)$(RESET)"
	@printf "%b\n" "  $(GREEN)make run-brave$(RESET)      $(DIM)→ Roda no Brave (hot reload via CDP)$(RESET)"
	@printf "%b\n" "  $(GREEN)make run-chrome$(RESET)     $(DIM)→ Roda no Chrome/Chromium (hot reload via CDP)$(RESET)"
	@printf "%b\n" "  $(GREEN)make run-web$(RESET)        $(DIM)→ web-server --release, qualquer navegador$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🏗  Build$(RESET)"
	@printf "%b\n" "  $(CYAN)make build-web$(RESET)      $(DIM)→ Build release Web$(RESET)"
	@printf "%b\n" "  $(CYAN)make build-apk$(RESET)      $(DIM)→ Build APK Android$(RESET)"
	@printf "%b\n" "  $(CYAN)make build-appbundle$(RESET) $(DIM)→ Build App Bundle Android$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🧪 Qualidade (frontend)$(RESET)"
	@printf "%b\n" "  $(YELLOW)make test$(RESET)           $(DIM)→ flutter test$(RESET)"
	@printf "%b\n" "  $(YELLOW)make test-coverage$(RESET)  $(DIM)→ Testes com cobertura de código$(RESET)"
	@printf "%b\n" "  $(YELLOW)make test-all$(RESET)       $(DIM)→ test-backend + test$(RESET)"
	@printf "%b\n" "  $(YELLOW)make analyze$(RESET)        $(DIM)→ flutter analyze$(RESET)"
	@printf "%b\n" "  $(YELLOW)make fix$(RESET)            $(DIM)→ dart fix --apply$(RESET)"
	@printf "%b\n" "  $(YELLOW)make format$(RESET)         $(DIM)→ dart format lib/ test/$(RESET)"
	@printf "%b\n" "  $(YELLOW)make watch$(RESET)          $(DIM)→ Análise contínua ao salvar$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  📦 Dependências$(RESET)"
	@printf "%b\n" "  $(GREEN)make pub-get$(RESET)        $(DIM)→ flutter pub get$(RESET)"
	@printf "%b\n" "  $(GREEN)make pub-upgrade$(RESET)    $(DIM)→ flutter pub upgrade$(RESET)"
	@printf "%b\n" "  $(GREEN)make clean$(RESET)          $(DIM)→ Limpa build e cache do frontend$(RESET)"
	@printf "\n"
	@printf "%b\n" "$(BOLD)  🔧 Utilitários$(RESET)"
	@printf "%b\n" "  $(CYAN)make info$(RESET)           $(DIM)→ Informações do ambiente$(RESET)"
	@printf "%b\n" "  $(CYAN)make doctor$(RESET)         $(DIM)→ flutter doctor$(RESET)"
	@printf "%b\n" "  $(CYAN)make devices$(RESET)        $(DIM)→ Lista dispositivos disponíveis$(RESET)"
	@printf "\n"

# ── Info ───────────────────────────────────────────────────
info:
	@printf "\n"
	@printf "%b\n" "$(BOLD)$(CYAN)  TaskFlow — Ambiente$(RESET)"
	@printf "%b\n" "  $(DIM)Flutter :$(RESET) $(FLUTTER_VER)"
	@printf "%b\n" "  $(DIM)Dart    :$(RESET) $(DART_VER)"
	@printf "%b\n" "  $(DIM)Browser :$(RESET) $(BOLD)$(BROWSER)$(RESET) $(DIM)($(BROWSER_BIN))$(RESET)"
	@printf "%b\n" "  $(DIM)Hot reload disponível:$(RESET) $(BOLD)$(HOT_RELOAD)$(RESET)"
	@printf "\n"

# ── Infraestrutura (Docker) ─────────────────────────────────
# --build garante que api/web sempre reflitam o código atual — sem isso o
# compose reaproveita a imagem antiga e o app roda uma versão desatualizada
# em silêncio (sem erro, só bugs difíceis de explicar).
up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -f

# ── Backend (FastAPI) ────────────────────────────────────────
migrate:
	cd $(BACKEND_DIR) && uv run alembic upgrade head

migrate-new:
	cd $(BACKEND_DIR) && uv run alembic revision --autogenerate -m "$(name)"

backend-dev:
	cd $(BACKEND_DIR) && uv run fastapi dev app/main.py

test-backend:
	cd $(BACKEND_DIR) && uv run pytest

# ── Frontend: Run ───────────────────────────────────────────
run: _check-browser
ifeq ($(HOT_RELOAD),yes)
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Iniciando no $(BROWSER) (hot reload via CDP)...$(RESET)"
	cd $(FRONTEND_DIR) && CHROME_EXECUTABLE=$(BROWSER_BIN) flutter run -d chrome --web-port=$(WEB_PORT)
else
	@printf "%b\n" "$(YELLOW)! $(BROWSER) não suporta CDP (protocolo de debug do Flutter Web).$(RESET)"
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Servindo em modo release — abra http://localhost:$(WEB_PORT) manualmente...$(RESET)"
	cd $(FRONTEND_DIR) && flutter run -d web-server --web-port=$(WEB_PORT) --release
endif

run-zen:
	@printf "%b\n" "$(YELLOW)! Zen Browser é baseado em Firefox — sem CDP, sem hot reload.$(RESET)"
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Servindo em modo release — abra http://localhost:$(WEB_PORT) no Zen...$(RESET)"
	cd $(FRONTEND_DIR) && flutter run -d web-server --web-port=$(WEB_PORT) --release

run-brave:
	@$(call _require_bin,brave brave-browser,"Brave não encontrado. Instale em https://brave.com/linux")
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Iniciando no Brave (hot reload via CDP)...$(RESET)"
	cd $(FRONTEND_DIR) && CHROME_EXECUTABLE=$(shell which brave 2>/dev/null || which brave-browser 2>/dev/null) \
		flutter run -d chrome --web-port=$(WEB_PORT)

run-chrome:
	@$(call _require_bin,google-chrome chromium,"Chrome/Chromium não encontrado.")
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Iniciando no Chrome/Chromium (hot reload via CDP)...$(RESET)"
	cd $(FRONTEND_DIR) && CHROME_EXECUTABLE=$(shell which google-chrome 2>/dev/null || which chromium 2>/dev/null) \
		flutter run -d chrome --web-port=$(WEB_PORT)

run-web:
	@printf "%b\n" "$(BOLD)$(GREEN)▶ Servindo em :$(WEB_PORT) (release, qualquer navegador)...$(RESET)"
	cd $(FRONTEND_DIR) && flutter run -d web-server --web-port=$(WEB_PORT) --release

# ── Frontend: Build ──────────────────────────────────────────
build-web: pub-get
	@printf "%b\n" "$(BOLD)$(CYAN)🏗  Build Web (release)...$(RESET)"
	cd $(FRONTEND_DIR) && flutter build web --release
	@printf "%b\n" "$(GREEN)✓ Gerado em $(FRONTEND_DIR)/build/web/$(RESET)"

build-apk: pub-get
	@printf "%b\n" "$(BOLD)$(CYAN)🏗  Build APK (release)...$(RESET)"
	cd $(FRONTEND_DIR) && flutter build apk --release
	@printf "%b\n" "$(GREEN)✓ Gerado em $(FRONTEND_DIR)/build/app/outputs/flutter-apk/$(RESET)"

build-appbundle: pub-get
	@printf "%b\n" "$(BOLD)$(CYAN)🏗  Build App Bundle (release)...$(RESET)"
	cd $(FRONTEND_DIR) && flutter build appbundle --release
	@printf "%b\n" "$(GREEN)✓ Gerado em $(FRONTEND_DIR)/build/app/outputs/bundle/release/$(RESET)"

# ── Frontend: Qualidade ───────────────────────────────────────
test:
	@printf "%b\n" "$(BOLD)$(YELLOW)🧪 Rodando testes do frontend...$(RESET)"
	cd $(FRONTEND_DIR) && flutter test --reporter=expanded

test-coverage:
	@printf "%b\n" "$(BOLD)$(YELLOW)🧪 Rodando testes com cobertura...$(RESET)"
	cd $(FRONTEND_DIR) && flutter test --coverage
	@printf "%b\n" "$(GREEN)✓ Relatório em $(FRONTEND_DIR)/coverage/lcov.info$(RESET)"

test-all: test-backend test
	@printf "%b\n" "$(GREEN)✓ Backend e frontend testados$(RESET)"

analyze:
	@printf "%b\n" "$(BOLD)$(YELLOW)🔍 Analisando código...$(RESET)"
	cd $(FRONTEND_DIR) && flutter analyze

fix:
	@printf "%b\n" "$(BOLD)$(YELLOW)🔧 Corrigindo problemas automaticamente...$(RESET)"
	cd $(FRONTEND_DIR) && dart fix --apply

format:
	@printf "%b\n" "$(BOLD)$(YELLOW)🎨 Formatando código Dart...$(RESET)"
	cd $(FRONTEND_DIR) && dart format lib/ test/
	@printf "%b\n" "$(GREEN)✓ Formatação concluída$(RESET)"

watch:
	@printf "%b\n" "$(BOLD)$(YELLOW)👁  Analisando continuamente (Ctrl+C para parar)...$(RESET)"
	@while true; do \
		(cd $(FRONTEND_DIR) && flutter analyze); \
		printf "%b\n" "$(DIM)  Aguardando alterações... (5s)$(RESET)"; \
		sleep 5; \
	done

# ── Frontend: Dependências ────────────────────────────────────
pub-get:
	@printf "%b\n" "$(BOLD)  📦 flutter pub get...$(RESET)"
	@cd $(FRONTEND_DIR) && flutter pub get

pub-upgrade:
	@printf "%b\n" "$(BOLD)  📦 flutter pub upgrade...$(RESET)"
	cd $(FRONTEND_DIR) && flutter pub upgrade

clean:
	@printf "%b\n" "$(BOLD)$(RED)🧹 Limpando build e cache do frontend...$(RESET)"
	cd $(FRONTEND_DIR) && flutter clean && flutter pub get
	@printf "%b\n" "$(GREEN)✓ Ambiente limpo$(RESET)"

# ── Utils ──────────────────────────────────────────────────
doctor:
	flutter doctor -v

devices:
	flutter devices

# ── Internal helpers ───────────────────────────────────────
_check-browser:
ifeq ($(BROWSER),none)
	@printf "%b\n" "$(RED)✗ Nenhum navegador compatível encontrado.$(RESET)"
	@printf "  Instale Brave: https://brave.com/linux\n"
	@printf "  Instale Chromium: sudo pacman -S chromium\n"
	@printf "%b\n" "  Ou use: $(YELLOW)make run-web$(RESET) e abra manualmente"
	@exit 1
endif

# define _require_bin — verifica se um binário existe
define _require_bin
$(if $(shell which $(1) 2>/dev/null),,\
	$(error $(RED)✗ $(2)$(RESET)))
endef
