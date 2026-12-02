# T-02: secure storage and auth session (sign-in, sign-out, sessions)

| Property | Value |
| --- | --- |
| Task | T-02 |
| Status | DRAFT - plan awaiting owner approval |
| Mode | plan-task (read-only planning; no application code created) |
| Planned by | agent session, 2026-12-01 |
| Depends on | T-00 DONE, T-01 DONE; owner approval of this plan; approval gates below |

## 0. Approval gates and blockers

- **Spec status blocker:** `plan-task` requires task specs to be APPROVED before implementation. `RST-F01_auth_session.md`, `ARCHITECTURE.md`, `TECH_STACK.md`, `TDD_STRATEGY.md`, `ERROR_MAP.md`, `STATE_MACHINES.md`, `API_CONTRACT_MAP.md`, `IMPLEMENTATION_ORDER.md` are DRAFT. **Do not implement until owner approves required specs.**
- **Q-006 (PARTIAL shapes):** `POST /auth/login` response reuses customer account schema; `GET /auth/sessions` abilities enum lists only `customer`. Implementation may build sign-in/session flows but must **ignore `account` object until Q-006** (per IMPLEMENTATION_ORDER) and must not assume session ability values beyond what is needed safely.
- **Q-003:** Sign-up, email/phone confirmation, recovery have no routes. Out of scope; do not invent screens/routes.
- **Protected files/areas:** `core/storage` (token store) is protected by AGENTS.md; creating/changing it requires owner approval and later changes require DECISIONS + stop. `core/network` auth interceptor already exists (T-01) - reuse only; any change is protected.
- **Security:** token only in secure storage; never log tokens/passwords/PII. 401 keeps outbox/cache and never sends queued actions until same restaurant signs in again (I-25, ARCHITECTURE section 8, T-SEC-02).
- **Session semantics:** tokens live 30 days, no refresh in v1 (I-25). A pending/rejected/suspended/deactivated restaurant may sign in; protected endpoints refuse, not sign-in.

## 1. Stories / scope

From `IMPLEMENTATION_ORDER.md` T-02: "Secure token store; sign-in, sign-out, sessions (F01)". Needs approved: F01. Can start before shape questions: Yes - ignore `account` object until Q-006.

RST-F01 scope:
- Sign in (identifier, password, optional device_name), field errors, calm throttling.
- Sessions settings: list device sessions with name/created/last used; sign out this device; sign out everywhere; each confirmed.
- Session expired: return to sign-in with short explanation; unsent actions kept (T-SEC-02).
- After sign-in route to order board or gate screen when not approved/suspended (gate routing owned by T-03/router guards; T-02 provides auth state/profile-aware signal contract as needed, without building full gate UI).
- Sign-out clears local session at once even offline; server revocation retried once on reconnect.

Out of scope:
- Sign-up/recovery/confirmation (Q-003).
- Full router/guard/gate UI (T-03 owns router; T-02 exposes auth state/use cases).
- Outbox implementation (T-08) - but sign-out/session-expired behavior must respect "keep outbox" contract via port.
- Push device registration (T-15).
- Parsing/using `account` shape beyond minimal safe handling until Q-006.

## 2. Acceptance criteria

- AC-T02-01: Sign-in calls `POST /auth/login` with `identifier`, `password`, optional `device_name`; on success stores token securely and emits authenticated state. `account` payload is ignored/not depended on until Q-006.
- AC-T02-02: Token is stored only via secure storage abstraction in `core/storage`; never written to logs, non-secure storage, or exposed to domain/presentation.
- AC-T02-03: 401 on sign-in maps to user-safe bad-credentials failure/state; 422 field errors exposed as `ValidationFailure`; 429 shows calm try-again state; network failure shows offline state.
- AC-T02-04: `RestoreSession`/app start restores authenticated state when token exists; missing/invalid local session leads to signed-out state.
- AC-T02-05: Sign-out current device clears local session immediately even without connection; attempts server revocation once when possible (retry-on-reconnect hook/contract; no full outbox needed).
- AC-T02-06: Sign-out everywhere calls `DELETE /auth/sessions` and clears local session on success; confirmation required in UI flow (presentation contract).
- AC-T02-07: Session expired (401 outside sign-in) signals auth expiry: returns to sign-in state, keeps outbox/cache per T-SEC-02 contract, and blocks sending queued actions until same restaurant signs in again (enforced via auth/session gate contract; full outbox in T-08).
- AC-T02-08: Session list uses `GET /auth/sessions`; displays device sessions with name, created, last used. PARTIAL shape handled defensively; abilities/customer-enum mismatch (Q-006) not assumed.
- AC-T02-09: Auth domain has no Flutter/Dio/JSON/storage imports; token never enters domain entities.
- AC-T02-10: Tests first, analyze/test pass.

## 3. Exact tests to write first (TDD order)

### Domain

| # | Test | Intent |
| --- | --- | --- |
| 1 | `test/features/auth_session/domain/usecases/sign_in_test.dart` - returns Success and persists token via repository contract on valid credentials | Use case calls repo; no token in domain result beyond opaque success/state. |
| 2 | `sign_in_test.dart` - returns Failure on repo failure | Maps failures through. |
| 3 | `sign_out_test.dart` - clears local session even when remote revoke fails offline | Local-first sign-out contract. |
| 4 | `sign_out_everywhere_test.dart` - calls remote then clears local on success | |
| 5 | `list_sessions_test.dart` - returns sessions | |
| 6 | `restore_session_test.dart` - returns authenticated when token exists / signed out when absent | |
| 7 | `observe_auth_state_test.dart` (if stream-based) - emits state changes | Or covered by bloc tests; keep simple. |

### Data

| # | Test | Intent |
| --- | --- | --- |
| 8 | `test/features/auth_session/data/models/device_session_model_test.dart` - parses session fixture/approved-shape subset defensively | Handle PARTIAL/Q-006 fields cautiously. |
| 9 | `auth_remote_data_source_test.dart` - sign-in POSTs `/auth/login` with identifier/password/device_name; no idempotency key by default unless specified | Uses Dio mock adapter; checks path/body. |
| 10 | `auth_remote_data_source_test.dart` - list sessions GET `/auth/sessions` | |
| 11 | `auth_remote_data_source_test.dart` - sign out DELETE `/auth/sessions/current`; sign out everywhere DELETE `/auth/sessions` | APPROVED_SHAPE routes. |
| 12 | `auth_repository_impl_test.dart` - sign-in stores token in secure token store and ignores account until Q-006 | Token store is fake port; assert account not persisted as truth. |
| 13 | `auth_repository_impl_test.dart` - maps 401 sign-in to UnauthenticatedFailure/bad-credentials semantics; 422 to ValidationFailure; 429 to RateLimitedFailure | Use ErrorMapper/exceptions. |
| 14 | `auth_repository_impl_test.dart` - 401 outside sign-in triggers session-expired signal/behavior contract | T-SEC-02 alignment. |
| 15 | `core/storage/token_store` contract test - writes/reads/clears token securely | Protected core/storage; fake in-memory for tests, real implementation uses `flutter_secure_storage`. |

### Bloc/presentation

| # | Test | Intent |
| --- | --- | --- |
| 16 | `test/features/auth_session/presentation/bloc/auth_bloc_test.dart` - AppStarted with token emits authenticated/restored | |
| 17 | `auth_bloc_test.dart` - AppStarted without token emits signed out | |
| 18 | `auth_bloc_test.dart` - SignInSubmitted success emits loading then authenticated | Droppable transformer for submit. |
| 19 | `auth_bloc_test.dart` - SignInSubmitted 422 emits field errors; 401 emits bad credentials; 429/network mapped states | |
| 20 | `auth_bloc_test.dart` - SignOutRequested clears local session even on remote failure | T-02 AC / RST-F01. |
| 21 | `auth_bloc_test.dart` - SessionExpiredSignalled emits session expired and keeps outbox contract invoked/not cleared | T-SEC-02. |
| 22 | `sessions_bloc_test.dart` - loads sessions; sign out everywhere confirmed flow | |

### Widget/smoke (minimal, defer full polish to T-03)

| # | Test | Intent |
| --- | --- | --- |
| 23 | `test/features/auth_session/presentation/pages/sign_in_page_test.dart` - renders identifier/password/button; shows validation/offline/error states | Large targets not fully enforced here; basic accessibility labels present. |
| 24 | Sign-out confirmation dialog test | RST-F01 requires confirmation. |

## 4. Files to create / change (expected)

### Create
- `lib/core/storage/token_store.dart` (port + secure implementation) - **protected area**.
- `lib/features/auth_session/domain/entities/auth_state.dart` (or equivalent), `device_session.dart`.
- `lib/features/auth_session/domain/repositories/auth_repository.dart`.
- `lib/features/auth_session/domain/usecases/*.dart` (`sign_in`, `sign_out`, `sign_out_everywhere`, `list_sessions`, `restore_session`, optionally `observe_auth_state`).
- `lib/features/auth_session/data/datasources/auth_remote_data_source.dart`.
- `lib/features/auth_session/data/models/device_session_model.dart`, minimal sign-in response model that extracts token only and ignores account until Q-006.
- `lib/features/auth_session/data/repositories/auth_repository_impl.dart`.
- `lib/features/auth_session/presentation/bloc/auth_bloc.dart|_event.dart|_state.dart`.
- `lib/features/auth_session/presentation/bloc/sessions_bloc.dart|...`.
- `lib/features/auth_session/presentation/pages/sign_in_page.dart`, `sessions_page.dart` (minimal; T-03 may refine shell).
- Tests mirroring above; fixtures under `test/fixtures/api/auth/...` as needed.

### Change
- `lib/core/di/*` - register token store, auth repo/use cases/blocs/factory wiring.
- `lib/core/network/interceptors/auth_interceptor.dart` - only if needed to wire token provider cleanly; **protected** - avoid behavior change.
- `lib/app.dart` / router placeholder - minimal wiring only if required; prefer deferring full guard/router to T-03.
- `pubspec.yaml` - add approved deps if missing (`flutter_secure_storage`, `flutter_bloc`, `bloc`, `bloc_concurrency`, `equatable` already present, `mocktail` already dev). **Protected**.
- `STATUS.md`.

### Must not change
- `core/alert/*`, `core/sync/*` implementations.
- Approved spec docs except task/status artifacts.
- Unrelated features.

## 5. Protected files / areas

| Area | Reason | Plan |
| --- | --- | --- |
| `core/storage` token store | AGENTS protected | Create with owner approval; no secrets logged; secure storage only. |
| `core/network` interceptors | AGENTS protected | Reuse existing auth interceptor; no semantic change without DECISIONS. |
| `pubspec.yaml` / CI | Protected | Minimal approved deps only. |

## 6. Contract shape status

| Route | Contract status | Plan |
| --- | --- | --- |
| `POST /auth/login` | PARTIAL (Q-006 account shape) | Implement request + token extraction; ignore `account` object. No account model dependency. |
| `GET /auth/sessions` | PARTIAL (abilities enum/customer schema issue) | Parse defensively; expose fields needed by UI: id/name/created/last used if present; do not trust ability enum. |
| `DELETE /auth/sessions` | APPROVED_SHAPE | Implement fully. |
| `DELETE /auth/sessions/current` | APPROVED_SHAPE | Implement fully. |

## 7. Risks / open questions / conflicts

| ID | Risk | Impact |
| --- | --- | --- |
| R-T02-1 | Specs DRAFT; F01 DRAFT | Blocks implementation start. |
| R-T02-2 | Q-006 account/session shape unresolved | Login/session models must be defensive; no account-driven routing. |
| R-T02-3 | Q-003 sign-up/recovery absent | UI must not imply unavailable flows. |
| R-T02-4 | Outbox not implemented (T-08) | T-SEC-02 requires keeping unsent actions on 401; implement contract/port and no-op/in-memory hook until T-08. Do not fake persistence. |
| R-T02-5 | Router/gate owned by T-03 | T-02 may expose auth state but avoid full navigation architecture duplication. |
| R-T02-6 | "Retry sign-out once on reconnect" needs connectivity/outbox-ish hook | Keep minimal: local clear immediate; best-effort remote revoke when connectivity returns can be deferred to T-08/outbox integration if approved, but must be documented. |

## 8. Commands that prove done (implementation phase)

```powershell
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter test test/features/auth_session/
flutter test test/core/storage/
```

## 9. Handoff / plan summary

Plan only; no code changed. After owner approval and spec approval, implement T-02 before T-03. Keep account shape ignored (Q-006), no sign-up/recovery (Q-003), token secure-only, 401 keeps outbox contract.
