# Arquitetura & Modularização — Aether

> Documentação técnica da estrutura de pastas, convenções de código e regras de organização  
> do projeto **Aether** — um app Flutter com estética **Cyber-Minimalismo Etéreo**.

---

## 1. Visão Geral

O **Aether** é um aplicativo Flutter mobile (Android/iOS) que funciona como um diário reflexivo com IA. A entidade celestial **Nyx** guia o usuário em sessões de introspecção via chat, enquanto um dashboard apresenta métricas visuais de autoconhecimento.

### Stack Tecnológica

| Tecnologia | Uso |
|---|---|
| **Flutter** | Framework UI cross-platform |
| **Dart** | Linguagem |
| **Firebase Auth** | Autenticação (anônimo, email, Google) |
| **Cloud Firestore** | Banco de dados em tempo real |
| **Firebase Messaging** | Push notifications (FCM) |
| **SharedPreferences** | Persistência local (freemium) |
| **CustomPainter** | Renderização do Orbe Celestial, estrelas, constelações |
| **flutter_animate** | Animações declarativas (staggered entrance, fades) |
| **flutter_layout_grid** | Bento Grid layouts |
| **phosphoricons_flutter** | Iconografia (uso obrigatório — Material Icons proibido) |
| **google_fonts** | Tipografia (Plus Jakarta Sans, Space Grotesk, Inter) |
| **gap** | Espaçamento em Slivers |

---

## 2. Estrutura de Pastas

```
lib/
├── main.dart                         # Entry point — MaterialApp, SystemChrome
│
├── data/                             # Camada de dados
│   ├── models/                       # Classes de domínio / entidades
│   │   ├── akashic_record.dart       # Resumo de sessão (id, title, snippet, tags, date)
│   │   ├── chat_message.dart         # Mensagem individual (id, role, content, timestamp)
│   │   ├── chat_session.dart         # Sessão de chat (id, title, startedAt, lastMessageAt)
│   │   ├── user_model.dart           # Perfil do usuário (displayName, subscriptionTier, etc.)
│   │   └── user_tracker.dart         # Rastreador de hábitos (streak, checkInDates)
│   ├── providers/                    # Serviços de estado / ChangeNotifiers
│   │   ├── chat_provider.dart        # Gerencia estado do chat ativo
│   │   ├── freemium_service.dart     # Singleton: limite de msgs/dia com reset via SharedPreferences
│   │   └── theme_provider.dart       # Gerencia tema dinâmico
│   └── repositories/                 # Acesso a Firestore / dados externos
│       ├── chat_repository.dart      # CRUD de ChatSession + ChatMessage
│       ├── summary_repository.dart   # CRUD de AkashicRecord (summaries)
│       └── tracker_repository.dart   # Check-in diário e cálculo de streak
│
├── screens/                          # Telas do app — uma pasta por tela
│   ├── app/                          # Shell de navegação
│   │   └── app_screen.dart           # IndexedStack + EtherealNavigationBar
│   ├── auth/                         # Autenticação
│   │   └── auth_screen.dart
│   ├── dashboard/                    # Tab 0: Home
│   │   ├── dashboard_screen.dart     # CustomScrollView com seções compostas
│   │   └── widgets/                  # Widgets EXCLUSIVOS desta tela
│   │       ├── ai_sync_card.dart
│   │       ├── akashic_archive_list.dart
│   │       ├── constellation_card.dart
│   │       ├── header_section.dart
│   │       └── profile_modal.dart
│   ├── chat/                         # Tela de reflexão com Nyx
│   │   ├── reflection_chat_screen.dart
│   │   └── widgets/                  # Widgets EXCLUSIVOS do chat
│   │       ├── ai_message_bubble.dart
│   │       ├── chat_background.dart
│   │       ├── chat_header.dart
│   │       ├── chat_startup_chips.dart
│   │       ├── ethereal_chat_input.dart
│   │       ├── paywall_modal.dart
│   │       └── user_message_bubble.dart
│   ├── ai_tools/                     # Tab 1: O Grimoire
│   │   └── ai_tools_view.dart
│   ├── history/                      # Tab 2: Arquivos Akáshicos
│   │   └── history_view.dart         # Consome SummaryRepository → AkashicRecord
│   └── settings/                     # Tab 3: Configurações
│       ├── settings_view.dart        # Lê UserModel do Firestore
│       └── settings_modals.dart      # Lê/escreve em users/{uid}/settings/preferences
│
├── services/                         # Serviços de infra (auth, notificações)
│   ├── auth_service.dart             # Criação/login/logout + escrita inicial do documento de usuário
│   └── notification_service.dart     # Configuração de FCM
│
├── widgets/                          # Widgets GLOBAIS (usados em 2+ telas)
│   ├── bento_box.dart                # Container glassmorphism básico
│   ├── bento_card.dart               # BentoBox interativo + AuroraPainter
│   ├── ethereal_button.dart          # Botão customizado
│   ├── ethereal_navigation_bar.dart  # Barra de navegação flutuante
│   ├── aether_sparkle_icon.dart     # Ícone animado de estado vazio
│   └── orb_section.dart              # CelestialOrbPainter + ParticleBase + OrbSection
│
└── utils/                            # Código utilitário compartilhado
    ├── app_theme_extensions.dart     # Extensions de BuildContext para cores e tipografia
    └── haptic_helper.dart            # Atalhos para HapticFeedback
```

---

## 3. Regras de Organização

### 3.1 Princípio Fundamental

> **"Se um widget é usado por apenas uma tela, ele fica dentro de `screens/<tela>/widgets/`.  
> Se é usado por duas ou mais telas, ele vai para `widgets/` (global)."**

### 3.2 Onde Colocar Cada Tipo de Arquivo

| Tipo de arquivo | Pasta | Critério |
|---|---|---|
| **Model / Entidade** | `data/models/` | Classes de dados (sem lógica de UI) |
| **Provider / Service** | `data/providers/` | `ChangeNotifier`, singletons, gerenciadores de estado |
| **Repository** | `data/repositories/` | Acesso a Firestore, APIs, cache |
| **Serviços de Infra** | `services/` | AuthService, NotificationService — inicialização de plataforma |
| **Tela principal** | `screens/<nome>/` | Arquivo raiz da tela |
| **Widget local** | `screens/<nome>/widgets/` | Componentes visuais usados **apenas** por aquela tela |
| **Widget global** | `widgets/` | Componentes visuais usados por **2+ telas** |
| **Utilitário puro** | `utils/` | Funções/classes sem dependência de UI específica |

### 3.3 Regra de Promoção

Quando um widget que vive em `screens/<tela>/widgets/` passa a ser importado por outra tela:

1. **Mova** o arquivo para `widgets/`
2. **Atualize** todos os imports para `package:aether/widgets/<arquivo>.dart`
3. Nunca duplique código entre telas — promova para global

### 3.4 Convenções de Import

Todos os imports internos usam **package imports absolutos** (nunca caminhos relativos):

```dart
// ✅ CORRETO
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/bento_card.dart';
import 'package:aether/screens/chat/reflection_chat_screen.dart';

// ❌ ERRADO
import '../../../../core/theme/app_colors.dart';
import '../widgets/bento_card.dart';
```

**Por quê?** Imports absolutos não quebram ao mover arquivos, são legíveis sem contar `../`, e facilitam refatorações futuras.

---

## 4. Detalhamento das Camadas

### 4.1 `data/` — Camada de Dados

#### `data/models/`
Contém classes de domínio puras (sem lógica de UI). Todos implementam `fromMap()` e `toMap()`.

- `AkashicRecord` — Modelo canônico de resumo de sessão (`id`, `title`, `snippet`, `tags`, `date`). **Fonte de verdade para Dashboard e History.**
- `ChatSession` — Sessão de chat (`id`, `title`, `startedAt`, `lastMessageAt`).
- `ChatMessage` — Mensagem (`id`, `role`, `content`, `timestamp`). `role` é `'user'` ou `'ai'`.
- `UserModel` — Perfil Firestore do usuário. `fromFirestore()` tem fallbacks seguros para campos ausentes.
- `UserTracker` — Dados de engajamento. `currentStreak`, `longestStreak`, `checkInDates`.

**Regras:**
- Models nunca importam Flutter widgets
- Dados mock **não existem mais** — toda a UI consome dados reais via Repository
- `toMap()` usa `FieldValue.serverTimestamp()` para timestamps de escrita

#### `data/providers/`
Serviços de estado da aplicação:
- `ChatProvider` — Gerencia a sessão de chat ativa. Aceita injeção de `ChatRepository` e `SummaryRepository` para testabilidade.
- `FreemiumService` — Singleton `ChangeNotifier` que gerencia o limite de mensagens/dia, com persistência via `SharedPreferences` e reset diário automático.
- `ThemeProvider` — Controla o tema dinâmico lido de `settings/preferences`.

#### `data/repositories/`
Toda leitura/escrita no Firestore passa por aqui. Todos aceitam injeção de `FirebaseFirestore` para testes unitários via `FakeFirebaseFirestore`.

- `ChatRepository` — `createSession()`, `addMessage()`, `streamSessions()`, `streamMessages()`
- `SummaryRepository` — `saveSummary()`, `streamSummaries()`
- `TrackerRepository` — `getTracker()`, `checkIn()`

---

### 4.2 `screens/` — Telas do App

#### Telas Existentes

| Tela | Pasta | Descrição |
|---|---|---|
| **App Shell** | `screens/app/` | Container principal com `IndexedStack` + navigation bar. |
| **Auth** | `screens/auth/` | Login anônimo e por email. |
| **Dashboard** | `screens/dashboard/` | Home do app. Orbe Celestial, cards de Constelação/Sintonia, Arquivo Akáshico. Consome `SummaryRepository`. |
| **Chat** | `screens/chat/` | Tela de reflexão com Nyx. Background de estrelas, bolhas de mensagem, input etéreo, paywall. |
| **AI Tools** | `screens/ai_tools/` | "O Grimoire" — Grid de ferramentas de IA. |
| **History** | `screens/history/` | "Arquivos Akáshicos" — Histórico de reflexões em grid. Consome `SummaryRepository` → `AkashicRecord`. |
| **Settings** | `screens/settings/` | Configurações — Tier do plano, opções de conta, privacidade, tema. Lê/escreve em `settings/preferences`. |

---

### 4.3 `widgets/` — Widgets Globais

Componentes visuais reutilizáveis usados por **múltiplas telas**.

| Widget | Usado por | Descrição |
|---|---|---|
| `BentoBox` | Dashboard, Archive List | Container glassmorphism básico |
| `BentoCard` | Dashboard, AI Tools, Chat | BentoBox interativo com press scale e efeito aurora |
| `EtherealNavigationBar` | App Shell | Barra de navegação flutuante glassmorphism |
| `EtherealButton` | Settings, Auth | Botão de ação customizado |
| `OrbSection` | Dashboard, Chat | O Orbe Celestial |
| `AetherSparkleIcon` | History (estado vazio) | Ícone animado |

---

### 4.4 `utils/` — Utilitários Globais

| Arquivo | Descrição |
|---|---|
| `app_theme_extensions.dart` | Extensions em `BuildContext` para acessar `colors` e `typography` do tema atual |
| `haptic_helper.dart` | Atalhos estáticos: `lightImpact()`, `heavyImpact()` |

---

## 5. Fluxo de Navegação

```
main.dart
  └── MyApp (MaterialApp)
        ├── [sem usuário] → AuthScreen
        └── [autenticado] → AppScreen (IndexedStack)
              ├── Tab 0: DashboardScreen
              │     └── [tap CTA] → Navigator.push → ReflectionChatScreen
              ├── Tab 1: AiToolsView
              ├── Tab 2: HistoryView
              └── Tab 3: SettingsView
```

- A navegação entre tabs é gerenciada pelo `AppScreen` via `IndexedStack` (preserva estado de cada tab)
- O `EtherealNavigationBar` é flutuante (overlay via `Stack`), não usa `Scaffold.bottomNavigationBar`

---

## 6. Gerenciamento de Estado

| Mecanismo | Onde | Uso |
|---|---|---|
| `setState` | Telas e widgets locais | Estado local de UI |
| `ChangeNotifier` + Singleton | `FreemiumService`, `ThemeProvider` | Estado global escutado via `AnimatedBuilder` / `ListenableBuilder` |
| `StreamBuilder` | Dashboard, History, Settings | Streams reativos do Firestore |
| `FutureBuilder` | Dashboard (`TrackerRepository`) | Leitura pontual do tracker |

---

## 7. Grafo de Imports (estado atual)

```
main.dart
  → screens/app/app_screen

screens/app/app_screen
  → screens/dashboard/dashboard_screen
  → screens/ai_tools/ai_tools_view
  → screens/history/history_view
  → screens/settings/settings_view
  → widgets/ethereal_navigation_bar

screens/dashboard/dashboard_screen
  → data/models/akashic_record          ← Modelo canônico
  → data/repositories/summary_repository
  → data/repositories/tracker_repository
  → screens/chat/reflection_chat_screen
  → widgets/orb_section
  → screens/dashboard/widgets/*

screens/history/history_view
  → data/models/akashic_record          ← Modelo canônico
  → data/repositories/summary_repository

screens/settings/settings_view
  → data/models/user_model
  → data/providers/freemium_service

screens/settings/settings_modals
  → [lê/escreve] users/{uid}/settings/preferences via Firestore inline

screens/chat/widgets/ethereal_chat_input
  → data/providers/freemium_service
  → data/providers/chat_provider

services/auth_service
  → [escreve] users/{uid} + users/{uid}/settings/preferences no Firestore
```

---

## 8. Convenções de Código

### 8.1 Nomenclatura de Arquivos
- **snake_case** sempre: `reflection_chat_screen.dart`, `ai_sync_card.dart`
- Telas terminam com `_screen.dart` ou `_view.dart`
- Widgets terminam com o nome descritivo: `_card.dart`, `_bubble.dart`, `_modal.dart`

### 8.2 Nomenclatura de Classes
- **PascalCase**: `ReflectionChatScreen`, `AiMessageBubble`
- Widgets internos (privados) usam underscore: `_ChatOrbTransition`, `_SentinelOrb`
- Painters: `CelestialOrbPainter`, `AuroraPainter`, `ConstellationPainter`

### 8.3 Organização Interna de Arquivos
1. Imports (agrupados: dart, package, project)
2. Widget principal (public class)
3. State class (se StatefulWidget)
4. Widgets privados auxiliares (`_ClassName`)
5. CustomPainters
6. Enums / Data classes auxiliares

### 8.4 Imports
- Sempre `package:aether/...` (absoluto)
- Ordem: `dart:*` → `package:flutter/*` → `package:terceiros/*` → `package:aether/*`

---

## 9. Checklist para Criar Nova Tela

1. Criar pasta `screens/<nome_da_tela>/`
2. Criar arquivo principal: `screens/<nome_da_tela>/<nome>_screen.dart`
3. Se houver widgets exclusivos, criar `screens/<nome_da_tela>/widgets/`
4. Se criar um model novo, colocar em `data/models/`
5. Se criar um service/provider, colocar em `data/providers/`
6. Se o widget for usado em 2+ telas, promovê-lo para `widgets/`
7. Usar imports absolutos: `package:aether/...`
8. Registrar a nova tela no `app_screen.dart` ou na navegação adequada

---

## 10. Checklist para Criar Novo Widget

1. **Pergunta:** "Este widget será usado em apenas uma tela?"
   - **Sim** → `screens/<tela>/widgets/<nome>.dart`
   - **Não** → `widgets/<nome>.dart`
2. Importar tema de `utils/app_theme_extensions.dart` via `context.colors` e `context.typography`
3. Seguir o Design System (glassmorphism, border-radius 24, padding mínimo 16)
4. Adicionar haptic feedback em interações (via `HapticHelper.lightImpact()`)
5. Animar entrada com `flutter_animate` (fade + slideY, 800ms)

---

## 11. Schema do Banco de Dados

> Ver `docs/DATABASE_SCHEMA.md` para o contrato completo.

**Caminhos oficiais no Firestore:**
- `users/{uid}` → `UserModel`
- `users/{uid}/settings/preferences` → SettingsModel (`theme`, `notifications_*`, `privacy_*`)
- `users/{uid}/tracker/stats` → `UserTracker`
- `users/{uid}/summaries/{summaryId}` → `AkashicRecord`
- `users/{uid}/chat_sessions/{sessionId}` → `ChatSession`
- `users/{uid}/chat_sessions/{sessionId}/messages/{messageId}` → `ChatMessage`

---
