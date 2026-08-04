# TaskFlow — Design System & UI Guidelines

> **Versão:** 1.0  
> **Estilo:** Clean Minimalist / Monocromático Soft  
> **Objetivo:** Definir os padrões visuais e de interface (UI/UX) do TaskFlow, focando em uma estética limpa, moderna, sem ruídos e com bordas arredondadas.

---

## 1. Princípios de Design

1. **Clareza e Foco no Conteúdo:** A interface deve servir como um plano de fundo discreto para as tarefas e projetos do usuário. Sem distrações ou elementos meramente decorativos.
2. **Estética Monocromática Soft:** Uso de tons off-white, cinzas neutros muito suaves e alto contraste de tipografia. Cores vibrantes são estritamente reservadas para estados de alerta/urgência.
3. **Bordas Arredondadas (Soft Radius):** Formas suaves e cantos arredondados consistentes em todas as superfícies, botões e campos de entrada.
4. **Respiro e Espaçamento (Whitespace):** Uso generoso de margens e paddings para evitar a sensação de poluição visual.

---

## 2. Paleta de Cores

A paleta de cores é composta majoritariamente por tons neutros, variando do branco puro a cinzas profundos para texto.

### 2.1 Neutros de Fundo e Superfície

| Aplicação | Nome | Hex | Descrição |
| :--- | :--- | :--- | :--- |
| **Page Background** | `surface-background` | `#FAFAFA` / `#F8F9FA` | Fundo geral da aplicação (off-white) |
| **Card / Surface** | `surface-card` | `#FFFFFF` | Fundo de cards, diálogos e containers brancos |
| **Column / Sidebar** | `surface-subtle` | `#F4F4F5` | Fundo de colunas Kanban, sidebar e inputs |
| **Bordas Sutis** | `border-subtle` | `#E4E4E7` | Linhas de contorno finas para delimitação |
| **Hover / Focus** | `surface-hover` | `#EAEAEA` | Estado de foco ou hover sutil |

### 2.2 Tipografia e Ações

| Aplicação | Nome | Hex | Descrição |
| :--- | :--- | :--- | :--- |
| **Texto Principal** | `text-primary` | `#18181B` | Títulos, nomes de tarefas e textos em destaque |
| **Texto Secundário** | `text-secondary` | `#71717A` | Descrições, datas, metadados e legendas |
| **Botão Principal** | `btn-primary-bg` | `#27272A` | Fundo de botões de ação primária (Salvar, Criar) |
| **Texto Botão Primário**| `btn-primary-text` | `#FFFFFF` | Texto e ícones de botões primários |

### 2.3 Cores de Destaque (Apenas para Prioridades / Prazos)

*Usar com moderação e em opacidade sutil ou pequenos indicadores.*

* **Baixa:** `#A1A1AA` (Cinza Muted)
* **Normal:** `#71717A` (Cinza Neutro)
* **Alta:** `#D97706` (Âmbar Suave)
* **Urgente / Atrasada:** `#DC2626` (Vermelho Suave)

---

## 3. Tipografia

A tipografia deve utilizar a fonte padrão do sistema ou uma fonte Sans-Serif limpa e legível (ex: *Inter*, *Roboto*, ou a fonte nativa do Flutter/Material 3).

### 3.1 Escala Tipográfica (Desktop / Web)

* **Display / Header principal (`h1`):** `24pt` | Bold (`700`) | Letter-spacing `-0.5px`
* **Título de Seção / Board (`h2`):** `18pt` | SemiBold (`600`)
* **Título de Coluna / Card (`h3`):** `14pt` | Medium (`500`)
* **Corpo / Texto Base (`body`):** `13pt` | Regular (`400`) | Line-height `1.5`
* **Legenda / Captions / Badges:** `11pt` | Regular (`400`) | `text-secondary`

---

## 4. Geometria e Bordas (Border Radius)

Todas as superfícies interativas e de agrupamento devem seguir o padrão de bordas arredondadas:

* **Cards de Tarefas e Inputs (`radius-md`):** `12px`
* **Colunas e Modais (`radius-lg`):** `16px`
* **Botões e Badges (`radius-sm`):** `8px`
* **Linhas de Contorno (Bordas):** `1px solid #E4E4E7`

---

## 5. Componentes Principais

### 5.1 Card de Tarefa (Task Card)
* **Fundo:** `#FFFFFF`
* **Borda:** `1px solid #E4E4E7`
* **Border Radius:** `12px`
* **Padding:** `12px 16px`
* **Sombra:** Nenhuma ou extremamente sutil (`box-shadow: 0 1px 2px rgba(0,0,0,0.03)`)
* **Conteúdo:** Título em `text-primary`, metadados (data, ícones de descrição/prioridade) em `text-secondary`.

### 5.2 Coluna Kanban (Kanban Column)
* **Fundo:** `#F4F4F5`
* **Border Radius:** `16px`
* **Padding:** `16px`
* **Espaçamento entre Cards:** `8px`

### 5.3 Botões
* **Primário:** Fundo `#27272A`, Texto `#FFFFFF`, Radius `8px`, sem sombra.
* **Secundário:** Fundo `#F4F4F5` ou Transparente com Borda `#E4E4E7`, Texto `#18181B`, Radius `8px`.

### 5.4 Form Inputs e Selects
* **Fundo:** `#FFFFFF` ou `#FAFAFA`
* **Borda:** `1px solid #E4E4E7`
* **Border Radius:** `8px` ou `12px`
* **Padding:** `10px 14px`

---

## 6. Padrões de Layout

### 6.1 Desktop (Web / Desktop)
* **Sidebar:** Posição fixa à esquerda em `#F4F4F5` ou `#FAFAFA`, largura de `240px`, contendo navegação simplificada (*Visão Diária*, *Projetos*).
* **Área de Conteúdo:** Espaçamento generoso (`padding: 32px`), fundo `#FAFAFA`.

### 6.2 Mobile (Android)
* **Navegação:** `BottomNavigationBar` sutil ou `Drawer` simples.
* **Kanban:** Rolagem horizontal entre colunas ou visão em abas por coluna.
* **Lista Diária:** Formato de lista única em cards verticais arredondados.

---

## 7. Diretrizes para Implementação no Flutter

```dart
// Exemplo de configuração de tema simples no Flutter (ThemeData)

final ThemeData taskFlowTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFFFAFAFA),
  colorScheme: const ColorScheme.light(
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF18181B),
    primary: Color(0xFF27272A),
    onPrimary: Color(0xFFFFFFFF),
    outline: Color(0xFFE4E4E7),
  ),
  cardTheme: CardTheme(
    color: const Color(0xFFFFFFFF),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFFE4E4E7), width: 1),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFFFFFFF),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
    ),
  ),
);
```
