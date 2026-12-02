# Restaurant app: architecture

| Property | Value |
| --- | --- |
| ID | RST-ARCH |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `ALERTS.md`, `TECH_STACK.md`, `TDD_STRATEGY.md`, `OFFLINE_AND_SYNC.md`, `../03_API/API_CONTRACT_MAP.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is marked OPEN or PROPOSED. Nothing here may be implemented until the status is APPROVED.

## 1. Purpose and scope

This document fixes the rules every feature of the Restaurant app follows, so no session invents its own approach. It covers structure, layering, state management, error handling, session handling and data flow. Product behavior is in `02_FEATURES/`.

## 2. Principles

1. Clean architecture with a strict dependency rule: dependencies point inward, toward the domain.
2. TDD: tests are written first and drive the design (`TDD_STRATEGY.md`).
3. Bloc is the only state management mechanism for screen state.
4. The server is the authority. The app guides the restaurant but never decides a business outcome (approval, expiry, availability of ordering).
5. A missed order is the worst failure: the alert engine, polling and connection status are first-class parts of the design.
6. Features are vertical slices. One feature, one folder, three layers.
7. Fewer packages, each justified (`TECH_STACK.md`).
8. A tablet on a kitchen counter: large targets, readable at a distance, few screens, no hidden gestures.

## 3. Layers and dependency rule

| Layer | Contains | May depend on | Must not depend on |
| --- | --- | --- | --- |
| Presentation | Pages, widgets, Blocs (events, states) | Domain (use cases, entities), `core` | Data layer, Dio, storage, audio |
| Domain | Entities, value objects, repository contracts, use cases | Dart core, `equatable`, pure `core` abstractions | Flutter, Dio, JSON, storage, audio, any other layer |
| Data | Models (DTOs), data sources, repository implementations, mappers | Domain, `core` | Presentation |
| Core | Network, error mapping, storage, sync (outbox), alert engine, DI, router, l10n, theme, config, logging | Packages | Any feature |

```
Widget -> Bloc -> UseCase -> Repository (contract, domain)
                                  ^
                     RepositoryImpl (data) -> RemoteDataSource -> Dio
                                           -> LocalDataSource  -> database / secure storage
```

Rules: a use case does one thing and returns `Result<T>`; a Bloc calls use cases only; a repository implementation maps models to entities and exceptions to failures; entities are immutable and compared by value.

## 4. Folder layout

```
lib/
  main.dart                      environment bootstrap only
  app.dart                       MaterialApp.router, theme, localization, global listeners
  core/
    config/  di/  error/  network/  storage/  l10n/  router/  theme/  time/  money/  logging/
    sync/                        outbox for the few queueable actions
    alert/                       new-order alert engine (sound loop, banner state, wake lock)
  features/
    <feature>/
      data/{datasources,models,repositories}
      domain/{entities,repositories,usecases}
      presentation/{bloc,pages,widgets}
test/                            mirrors lib/; fixtures in test/fixtures/
integration_test/                full-flow tests
```

## 5. Features

| ID | Feature folder | Purpose |
| --- | --- | --- |
| RST-F01 | `auth_session` | Sign in, sign out, sessions, session expiry |
| RST-F02 | `profile` | Read and edit the restaurant profile |
| RST-F03 | `approval` | Approval status, submit for approval, documents |
| RST-F04 | `working_hours` | Weekly hours |
| RST-F05 | `menu_items` | Menu items, availability, daily limit |
| RST-F06 | `option_groups` | Option groups and options |
| RST-F07 | `order_requests` | Incoming requests, alert, accept, reject |
| RST-F08 | `orders` | Preparing, ready, detail, label, history |
| RST-F09 | `store_status` | Pause and resume accepting orders |
| RST-F10 | `payouts` | Weekly payout statements |
| RST-F11 | `complaints` | Resolved complaints about own orders |
| RST-F12 | `customer_report` | Report a customer, list own reports |
| RST-F13 | `push_devices` | FCM token registration and revocation |
| RST-F14 | `earnings` | Earnings and statistics (BLOCKED, Q-009) |
| RST-F15 | `bank_info` | Bank information (out of scope, D-189) |

## 6. Core modules

**Network (`core/network`).** One Dio instance from a factory. Base URL from build-time config, prefix `/api/v1/restaurant`, HTTPS only. Interceptors in order: (1) auth: bearer token; (2) idempotency: adds `Idempotency-Key` to mutating calls from the key supplied by the caller (never invents one for a retry); (3) envelope: unwraps `success`, `data`, `meta`, converts an error envelope to a typed exception with `error_code`, `errors` and the HTTP status; (4) logging with redaction. Timeouts are explicit (values proposed at T-01). The call budget is 60 requests per minute per user (I-20): polling plus user actions must stay inside it, and a 429 is handled by backing off.

**Error (`core/error`).** Section 9.

**Storage (`core/storage`).** The token lives in secure storage only. The job cache and outbox live in the local database. Non-secret preferences (alert volume reminder, last tab) use key-value preferences.

**Sync (`core/sync`).** The persisted outbox for the queueable actions only (`OFFLINE_AND_SYNC.md`). Features register how an action is sent and how to tell it is already applied.

**Alert (`core/alert`).** Owns the sound loop, the persistent banner state and the wake lock. It is driven by the set of `placed` requests supplied by the `order_requests` feature; it knows nothing about Dio or JSON (`ALERTS.md`).

**Session.** Tokens live 30 days and are never refreshed in v1 (I-25). On 401 the app returns to sign-in, keeps the outbox and cache, and never sends queued actions until the same restaurant signs in again.

**Router (`core/router`).** `go_router`. A guard redirects unauthenticated users to sign-in. A second guard shows the approval gate screen when the restaurant is not approved or is suspended (Q-013).

**Localization.** ARB files, English only. Every string, including errors, comes from `AppLocalizations`.

**Time.** An injected `Clock`. Server timestamps are UTC. Opening hours are local wall-clock times in America/Iqaluit and are never converted. Order expiry is shown as a countdown from `expires_at`; the server decides expiry.

**Money.** `Money(cents, currency)`; CAD. Menu prices are entered as dollars in the UI and stored as integer cents before any request.

**Logging.** Levels; no tokens, passwords, customer names, phone numbers or addresses.

## 7. Bloc conventions

- One Bloc per screen flow. Names: `<Feature>Bloc`, `<Feature>Event`, `<Feature>State`.
- Events and states are sealed classes with value equality; a failure state carries a domain `Failure`, never a string.
- Submit-style events (accept, reject, preparing, ready, save) use a droppable transformer.
- A Bloc has no `BuildContext`, no navigation call and no snackbar. A Bloc never calls another Bloc.
- `OrderRequestsBloc` is the single owner of "which requests are waiting". The alert engine and the badge on every screen read from it.

## 8. Example data flow: accept an order request

1. The restaurant taps "Accept". The page adds `OrderRequestAcceptRequested(id)`.
2. The Bloc calls the `AcceptOrderRequest` use case.
3. The repository creates a new Idempotency-Key and sends `POST /orders/{order}/accept` at once. Accept is never queued (P-03).
4. On success the request leaves the alert set (the alert stops if it was the last) and the order list refreshes.
5. On failure the mapped failure is shown; for a network failure the alert keeps ringing and the screen explains that the order was not accepted. For `INVALID_STATE` the request is refreshed (it may have expired or been cancelled).

## 9. Error model

`Result<T>` is sealed: `Success` or `Failure`. Failures carry no message text: `NetworkFailure`, `UnauthenticatedFailure`, `ForbiddenFailure`, `NotFoundFailure`, `InvalidStateFailure`, `ConflictFailure`, `ValidationFailure(fields)`, `PaymentDeclinedFailure`, `IdempotencyMismatchFailure`, `RateLimitedFailure`, `ServerFailure`, `UnknownFailure`. The mapper reads `error_code` first, then the HTTP status. The full table is `../03_API/ERROR_MAP.md`. The backend `message` is never displayed.

## 10. Navigation and session

Session states: signed out, signed in and approved, signed in and not approved (gate screen), signed in and suspended (gate screen), session expired. Home is the order board. The approval gate screen offers the approval status, the profile and hours (if allowed, Q-013), and sign-out.

## 11. Feature dependency map

Features may depend on another feature's domain entities and contracts only where listed:

| Feature | May depend on |
| --- | --- |
| `auth_session` | none |
| `profile` | none |
| `approval` | `profile` (RestaurantProfile entity) |
| `working_hours` | none |
| `menu_items` | none |
| `option_groups` | `menu_items` (MenuItem entity) |
| `order_requests` | none |
| `orders` | `order_requests` (OrderRequest entity) |
| `store_status` | `profile` (is paused) |
| `payouts` | none |
| `complaints` | none |
| `customer_report` | `orders` (Order entity) |
| `push_devices` | `auth_session` (signed-in signal) |
| `earnings`, `bank_info` | none (blocked) |

No cycles. `core/sync` and `core/alert` know nothing about features.

## 12. Order board refresh (polling)

The app polls `GET /order-requests?status=placed` while signed in and approved, and the active orders list at a slower pace. Intervals are Q-002 (proposal: 5 seconds for requests, 20 seconds for active orders). The poll also runs after any successful action, when the app resumes, and when a push arrives. The poller pauses when there is no network and runs once at once when the network returns. The timer uses the injected `Clock`.

## 13. Time and money

Never compare device time with server time to enforce a rule. The expiry countdown is a display aid. Money is integer cents in `Money`; never `double`.

## 14. Security

HTTPS only. Token in secure storage. No secrets in source. Logs redacted. Order screens show a customer's first name or display name only as the label data provides (never more than the API returns). No order data is kept after it is no longer needed on screen beyond the local cache window (proposal: history is not cached). Permissions are requested at the moment of use.

## 15. Dependency injection

`get_it` with one registration function per feature and one composition root in `core/di`. Blocs are created in the widget tree and receive use cases from the container. Tests build their own containers or pass fakes directly.
