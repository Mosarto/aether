# Aether Mobile Architecture

This document defines the structure, boundaries, and implementation conventions of the Aether Flutter application.

## System context

Aether is not a standalone client. Its AI features require the companion [Aether API](https://github.com/Mosarto/aether_api).

```text
Flutter application
├── Firebase Auth        User identity and ID tokens
├── Cloud Firestore      User-facing profile, settings, tracker, and summaries
├── Firebase Messaging   Push token registration and notifications
└── Aether API           Chat, RAG, AI tools, prompt generation, quotas, and history
    ├── Firebase Admin   Token verification and server-side Firestore access
    ├── Qdrant           Semantic memory, conversations, and enriched profiles
    ├── FastEmbed        Local multilingual embeddings
    └── OpenRouter       Chat and background model completions
```

The mobile repository owns presentation, interaction, local state, and direct user-scoped Firestore access. The API repository owns all privileged AI orchestration and semantic memory.

### Runtime dependency

The backend URL is injected at build time:

```bash
flutter run --dart-define=AETHER_API_URL=http://localhost:8000
```

Android emulators must use `http://10.0.2.2:8000` to reach a backend running on the host machine. A missing API leaves authentication and basic Firestore views available, but chat, AI tools, prompt generation, quota synchronization, and API-backed conversation history will not work.

## Technology

| Technology | Responsibility |
|---|---|
| Flutter and Dart | Cross-platform UI and application runtime |
| Firebase Auth | Anonymous and email/password authentication |
| Cloud Firestore | User-facing persistent data and reactive streams |
| Firebase Messaging | FCM token management and push delivery |
| HTTP | Authenticated communication with Aether API |
| SharedPreferences | Small local preference and freemium state |
| `flutter_animate` | Declarative transitions and staggered entrances |
| `flutter_layout_grid` | Bento-style layouts |
| `phosphoricons_flutter` | Project icon system |
| `google_fonts` | Plus Jakarta Sans, Inter, and Space Grotesk |
| `CustomPainter` | Orbs, stars, particles, and constellation visuals |

## Project structure

```text
lib/
├── main.dart
├── firebase_options.dart
├── data/
│   ├── models/             Domain and API data contracts
│   ├── providers/          Shared ChangeNotifier state
│   ├── repositories/       Firestore and HTTP operations
│   └── services/           Authenticated API transport
├── screens/
│   ├── app/                Root tab shell
│   ├── auth/               Anonymous and email authentication
│   ├── dashboard/          Personal overview and recent records
│   ├── chat/               Nyx reflection conversation
│   ├── ai_tools/           Dream, aura, stoic, and sync tools
│   ├── history/            Conversations and Akashic archive
│   ├── akashic_detail/     Full record detail
│   └── settings/           Profile, preferences, privacy, and plan
├── services/               Firebase Auth and notification infrastructure
├── widgets/                Components shared by multiple screens
└── utils/                  Theme, haptic, and prompt helpers
```

## Layer responsibilities

### Models

`data/models/` contains serializable domain objects. Firestore models expose `fromMap()` or `fromFirestore()` and `toMap()` where the app writes the object. API models mirror backend request and response contracts.

Models must not depend on screen widgets or contain presentation logic.

### Providers

`data/providers/` contains app-wide observable state:

- `ChatProvider` coordinates the active chat request and optimistic UI state.
- `AiToolsProvider` coordinates specialized AI tool calls.
- `FreemiumService` synchronizes remaining quota and local fallback state.
- `ThemeProvider` exposes the selected visual theme.

The project intentionally avoids a third-party state-management framework. Use `ChangeNotifier` for shared state and `setState` for state local to a widget.

### Repositories

`data/repositories/` defines data-source boundaries:

- Firestore repositories manage chat mirrors, summaries, and tracker state.
- API repositories call the required Aether backend for chat, conversations, tools, prompts, reflections, answers, and health.
- Repository constructors accept injectable clients or Firestore instances when test isolation is needed.

Screens must not duplicate transport or persistence logic already represented by a repository.

### Services

- `data/services/api_client.dart` builds authenticated HTTP requests, refreshes Firebase ID tokens after `401`, handles timeouts, and converts backend errors.
- `services/auth_service.dart` manages anonymous sessions, email registration/login, Firestore user bootstrap, and FCM token registration.
- `services/notification_service.dart` requests notification permission and maintains the current FCM token.

## Primary data flows

### Chat

```text
ReflectionChatScreen
  -> ChatProvider
  -> ApiChatRepository
  -> ApiClient + Firebase ID token
  -> Aether API /chat
  -> OpenRouter response + quota + session metadata
  -> UI state and user-facing persistence
```

The backend is authoritative for generated responses, semantic context, quota, and server conversation metadata. The client never calls an LLM provider directly and never stores an OpenRouter credential.

### AI tools

```text
AiToolsView
  -> AiToolsProvider
  -> AiToolsRepository
  -> Aether API /dream | /aura | /stoic | /sync
  -> Firestore summary written by backend
  -> SummaryRepository stream refreshes UI
```

### Reactive Firestore views

Dashboard, history, and settings use Firestore streams where live updates matter. The backend can write a summary and the client receives it without polling.

### Daily check-in

`AppScreen` runs `TrackerRepository.checkIn()` for non-anonymous users. The repository updates `users/{uid}/tracker/stats` and calculates current and longest streaks.

## Navigation

```text
main.dart
└── Auth state
    ├── unauthenticated -> anonymous bootstrap / AuthScreen
    └── authenticated   -> AppScreen
        ├── tab 0: DashboardScreen
        ├── tab 1: AiToolsView
        ├── tab 2: HistoryView
        └── tab 3: SettingsView
```

`AppScreen` uses `IndexedStack` so tab state survives navigation changes. The floating `EtherealNavigationBar` is rendered as an overlay rather than through `Scaffold.bottomNavigationBar`.

## State-management rules

| Mechanism | Use |
|---|---|
| `setState` | Temporary state owned by one widget or screen |
| `ChangeNotifier` | State shared across screens or long-lived flows |
| `StreamBuilder` | Live Firestore documents and collections |
| `FutureBuilder` | Isolated asynchronous reads |

Do not add Riverpod, Bloc, or the Provider package without an explicit architecture decision.

## Code organization rules

### Package imports only

Internal imports must use the package form:

```dart
import 'package:aether/screens/chat/reflection_chat_screen.dart';
import 'package:aether/widgets/bento_card.dart';
```

Relative imports such as `../../widgets/bento_card.dart` are not allowed.

Import order:

1. `dart:*`
2. `package:flutter/*`
3. Third-party packages
4. `package:aether/*`

### Widget placement

- Used by one screen: `screens/<feature>/widgets/`
- Used by two or more screens: `widgets/`

Promote a widget when a second screen starts using it. Do not duplicate the implementation.

### Naming

- Files use `snake_case`.
- Classes use `PascalCase`.
- Screens end in `_screen.dart` or `_view.dart`.
- Private helpers begin with `_`.
- Painters use descriptive names such as `CelestialOrbPainter`.

## Adding a feature

1. Define or update domain/API models in `data/models/`.
2. Put Firestore or backend calls in a repository.
3. Add shared asynchronous state to a provider only when multiple widgets need it.
4. Create the screen under `screens/<feature>/`.
5. Keep one-screen widgets inside that feature.
6. Register navigation in `AppScreen` or the relevant flow.
7. Add unit/widget tests using fake Firestore and injected dependencies.
8. Run `flutter analyze` and `flutter test`.

Backend contract changes must be implemented in [Mosarto/aether_api](https://github.com/Mosarto/aether_api) and kept compatible with the models in `lib/data/models/api_models.dart`.

## Security boundaries

- Firebase client configuration contains public client identifiers, never service-account credentials.
- The app sends Firebase ID tokens only to the configured Aether API.
- OpenRouter, Qdrant, and Firebase Admin credentials belong exclusively to the backend environment.
- Firestore rules restrict each `users/{uid}` tree to its authenticated owner.
- Shared reflection writes require an `admin` custom claim.
- Release signing material remains outside the repository.

## Related documentation

- [Firestore schema](DATABASE_SCHEMA.md)
- [Design system](DESIGN_SYSTEM_RULES.md)
- [Aether API](https://github.com/Mosarto/aether_api)
