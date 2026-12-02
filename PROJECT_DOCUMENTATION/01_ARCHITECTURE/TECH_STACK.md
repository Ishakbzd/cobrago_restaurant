# Restaurant app: technology stack

| Property | Value |
| --- | --- |
| ID | RST-STACK |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT (every choice below is PROPOSED until the owner approves it, decision P-01) |

An agent may not add or upgrade a dependency that is not APPROVED here. Versions are not fixed in this document: at T-00 the latest stable compatible versions are chosen and pinned by the lockfile. Updates need an owner label.

## 1. Platform

| Item | Choice | Status |
| --- | --- | --- |
| Language and framework | Dart and Flutter (stable channel) | Decided by the owner |
| Target devices | Tablets; Android, iOS or both; orientation; kiosk mode | OPEN (Q-001) |
| Environments | `dev`, `staging`, `prod` through build-time defines (`--dart-define-from-file`) | PROPOSED |

## 2. Packages

| Need | Package | Why | Considered, not chosen |
| --- | --- | --- | --- |
| State management | `flutter_bloc`, `bloc`, `bloc_concurrency`, `equatable` | Decided by the owner; droppable handlers for submit buttons | |
| Navigation | `go_router` | Declarative routes and guards | `auto_route` |
| Dependency injection | `get_it` | Simple, no codegen | `injectable`, `provider` |
| HTTP | `dio` | Interceptors; multipart if documents are uploaded | `http` |
| JSON | `json_annotation`, `json_serializable`, `build_runner` | Models parse by generated code; entities are hand-written | `freezed` |
| Local database | `drift` (with `sqlite3_flutter_libs`) | Outbox and small caches; in-memory database for tests | `sqflite`, `hive` |
| Secure storage | `flutter_secure_storage` | Token | |
| Preferences | `shared_preferences` | Non-secret UI preferences | |
| Connectivity | `connectivity_plus` | A hint; reachability is proven by a request | |
| Push | `firebase_core`, `firebase_messaging` | FCM is the decided provider (ADR-020) | |
| Alert sound | `audioplayers` | Looping sound with explicit control; behind a port | `just_audio` (more than needed) |
| Keep awake | `wakelock_plus` | Screen stays on while orders can arrive (P-07) | |
| Foreground notifications | `flutter_local_notifications` | If the background alert needs a local notification (Q-017) | |
| Printing | `printing` (system print and PDF) or a Bluetooth printer package | Only after Q-011 | |
| File picking | `image_picker` or `file_picker` | Only if documents or pictures are uploaded (Q-007, Q-012) | |
| Localization | `flutter_localizations`, `intl` (gen_l10n with ARB) | Official tooling | |
| Time zones | `timezone` | Display in America/Iqaluit | |
| Unique ids | `uuid` | Idempotency keys and outbox ids | |
| Logging | `logger` (with a redacting output) | Levels and filters | `print` |

## 3. Development and test packages

`flutter_test`, `bloc_test`, `mocktail`, `http_mock_adapter`, `integration_test`, `drift` in-memory executor, `very_good_analysis`, `build_runner`, `json_serializable`, `drift_dev`.

## 4. Rules

- Generated files: whether they are committed is decided at T-00; they are never edited by hand.
- No analytics or crash reporter until Q-022 is answered.
- Any new package needs a short entry here: need, why, alternatives, license check.
- A package that plays sound or prints sits behind a port in the domain or core so tests never need hardware.

## 5. Quality gate commands

`dart format --set-exit-if-changed .`, `flutter analyze` (no warnings), `flutter test --coverage`, and `flutter test integration_test` on a tablet before a release candidate. Coverage floor proposed at T-00 (starting point: domain and Bloc 90 percent, data 85 percent).

## 6. UI toolkit

Material 3 is built into Flutter, so no UI kit package is added. `dynamic_color` (Material You wallpaper colors) is not adopted because the brand leads (Q-025). Design rules: `DESIGN_SYSTEM.md`.
