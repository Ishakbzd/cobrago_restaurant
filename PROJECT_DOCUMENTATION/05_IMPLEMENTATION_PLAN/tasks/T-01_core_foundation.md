# T-01: core foundation (network, envelope, error mapping, Result, Clock, Money, redacting logger)

| Property | Value |
| --- | --- |
| Task | T-01 |
| Status | DRAFT - plan awaiting owner approval |
| Mode | plan-task (read-only planning; no application code created) |
| Planned by | agent session, 2026-12-01 |
| Depends on | T-00 approved and complete; owner approval of this plan; approval gates below |

## 0. Approval gates and blockers (must resolve before `implement-task`)

- **Spec status blocker:** Referenced specs are DRAFT: `ARCHITECTURE.md`, `TECH_STACK.md`, `TDD_STRATEGY.md`, `ERROR_MAP.md`, `OFFLINE_AND_SYNC.md` (context only), `API_CONTRACT_MAP.md` (route context; T-01 creates no route data sources), `DESIGN_SYSTEM.md` (not directly used). `plan-task` requires APPROVED specs before implementation. Do not implement until owner approves required specs.
- **T-00 dependency:** T-01 assumes T-00 skeleton, lint, env config, and test layout exist. If T-00 is not done, T-01 cannot be executed safely.
- **Protected areas:** `core/network` (envelope parser, auth interceptor, idempotency interceptor) and `core/error` (error_code mapper) are protected by AGENTS.md - "Use them; if one must change, write the proposal in `DECISIONS.md` and stop." Creating them the first time is implementation of protected core; this plan requires explicit owner approval before implementation touches these areas.
- **Dependency rule / purity:** `Clock` and `Money` belong in `core/time` and `core/money` (or equivalent pure core locations) and must be pure Dart with no Flutter/Dio/JSON/storage. Error mapping and Result must not depend on features.
- **No backend assumptions:** Base URL/prefix `/api/v1/restaurant` is from ARCHITECTURE; no backend behavior beyond approved docs. Envelope fields are inherited I-19.
- **Timeout values:** ARCHITECTURE says "Timeouts are explicit (values proposed at T-01)". This plan proposes concrete default values for owner review; they are not approved until owner accepts.

## 1. Stories / scope

From `IMPLEMENTATION_ORDER.md` T-01: "Core: Dio factory, envelope parser, error mapper, `Result`, `Clock`, `Money`, logging". Needs approved: Architecture. Can start before shape questions: Yes.

Scope:
- `Result<T>` sealed type (`Success`/`Failure`) in `core/error` (or `core/result` - location to follow architecture conventions; plan proposes `core/error/result.dart` or dedicated `core/result/` but keep imports clean and dependency rule).
- Domain/app failure types per `ARCHITECTURE.md` section 9 and `ERROR_MAP.md`.
- `error_code`-first mapper from backend envelope/HTTP status/Dio exception to `Failure`, per `ERROR_MAP.md`.
- Dio factory in `core/network` with base URL from build-time config, `/api/v1/restaurant` prefix, HTTPS only, explicit timeouts.
- Interceptors in order per `ARCHITECTURE.md` section 6: (1) auth - bearer token injection hook (token source abstraction; secure storage implementation is T-02, so use port/interface); (2) idempotency - adds `Idempotency-Key` only when caller supplies key, never invents/reuses for retry; (3) envelope - unwraps success/data/meta, converts error envelope to typed exception with `error_code`, `errors`, HTTP status; (4) logging with redaction.
- Envelope parser/types for success and error envelopes (I-19).
- `Clock` abstraction in `core/time` with system/default implementation and test fake support.
- `Money` value object in `core/money`: integer cents + currency (CAD), no `double`, equality, parsing/formatting helpers as needed (UI formatting care - no hard-coded user-facing strings).
- Redacting logger in `core/logging`: levels, redaction of tokens/passwords/customer names/phone numbers/addresses; no `print`.

Out of scope:
- Secure token storage implementation (T-02) - only port/interface for auth interceptor.
- Session expiry handling/navigation (T-02/T-03).
- Outbox/sync (T-08) - but idempotency interceptor must be compatible with caller-supplied keys.
- Alert engine (T-04).
- Feature data sources/models/repos.
- Any route-specific parsing beyond generic envelope/error handling.
- Creating files inside `core/alert/` or `core/sync/`.

## 2. Acceptance criteria

- AC-T01-01: `Result<T>` is sealed with `Success<T>` and failure-carrying failure variant(s) matching `ARCHITECTURE.md` section 9; failures carry no user-facing message text.
- AC-T01-02: Failure types include at minimum those named in ARCHITECTURE section 9: `NetworkFailure`, `UnauthenticatedFailure`, `ForbiddenFailure`, `NotFoundFailure`, `InvalidStateFailure`, `ConflictFailure`, `ValidationFailure(fields)`, `PaymentDeclinedFailure`, `IdempotencyMismatchFailure`, `RateLimitedFailure`, `ServerFailure`, `UnknownFailure`.
- AC-T01-03: Error mapper reads `error_code` first, then HTTP status fallback; unknown `error_code` maps by HTTP status class; backend `message` is never surfaced as UI text. Mapping covers all codes in `ERROR_MAP.md` table.
- AC-T01-04: Dio factory creates a single configured Dio instance with base URL from build-time config, prefix `/api/v1/restaurant`, HTTPS enforced, explicit timeouts. Interceptor order is auth, idempotency, envelope, logging.
- AC-T01-05: Auth interceptor adds bearer token from an injected abstraction when available; does not log token; does not implement secure storage.
- AC-T01-06: Idempotency interceptor adds `Idempotency-Key` header only when the request carries a caller-supplied key (e.g., via request options/extra). It never generates a key for retries and never overwrites an existing caller key unexpectedly. Behavior is compatible with T-08 outbox reuse.
- AC-T01-07: Envelope interceptor unwraps success envelopes (`success`, `data`, `meta`) and converts error envelopes to typed exceptions containing `error_code`, `errors`, HTTP status; handles non-envelope/ malformed responses safely.
- AC-T01-08: `Clock` is injected/abstract; no production code under test uses `DateTime.now()` directly. Provides UTC-aware now/access as needed.
- AC-T01-09: `Money` stores integer cents and currency (CAD default as per ARCHITECTURE), no `double` in representation or arithmetic; supports value equality and safe construction from cents.
- AC-T01-10: Redacting logger redacts tokens, passwords, customer names, phone numbers, addresses; supports levels; used by logging interceptor; no `print`.
- AC-T01-11: `flutter analyze` and `flutter test` pass; tests written first per TDD.

## 3. Exact tests to write first (TDD order, per layer)

### Domain/pure core first

| Order | Layer | Test | Intent / red-green note |
| --- | --- | --- | --- |
| 1 | core/money | `test/core/money/money_test.dart` - "stores integer cents and currency without double" | Fails until Money exists; asserts `Money(cents: 1250, currency: 'CAD')` etc. |
| 2 | core/money | `money_test.dart` - "value equality compares cents and currency" | Equatable/value semantics. |
| 3 | core/money | `money_test.dart` - "rejects or guards invalid currency/cents as decided" (if guards added) | Keep minimal; avoid over-design. |
| 4 | core/time | `test/core/time/clock_test.dart` - "system clock returns utc-aware now through abstraction" / "fake clock returns controlled time" | Proves injectable Clock contract. |
| 5 | core/error | `test/core/error/result_test.dart` - "Success carries value" / "Failure carries domain failure" | Sealed Result behavior. |
| 6 | core/error | `test/core/error/failures_test.dart` - "failures have value equality and carry no message text" | Covers failure types. |

### Error mapping / envelope (data-facing core, still pure where possible)

| Order | Layer | Test | Intent |
| --- | --- | --- | --- |
| 7 | core/network/error mapping | `test/core/error/error_mapper_test.dart` - maps each `error_code` in ERROR_MAP.md to expected Failure | Table-driven over ERROR_MAP.md codes: VALIDATION_ERROR, UNAUTHENTICATED, FORBIDDEN, NOT_FOUND, INVALID_STATE, CONFLICT, PAYMENT_DECLINED, RESTAURANT_UNAVAILABLE (422 module code case), IDEMPOTENCY_MISMATCH. |
| 8 | core/network/error mapping | "unknown error_code maps by HTTP status class" | 4xx/5xx/other fallback. |
| 9 | core/network/error mapping | "no response/timeout maps to NetworkFailure" | DioException/no response. |
| 10 | core/network/error mapping | "429 maps to RateLimitedFailure", "5xx maps to ServerFailure" | Status fallback. |
| 11 | core/network/error mapping | "backend message is not exposed by Failure" | Ensure Failure has no message field used for UI; mapper ignores message for display. |

### Network/data-source layer tests

| Order | Layer | Test | Intent |
| --- | --- | --- | --- |
| 12 | core/network | `test/core/network/envelope_interceptor_test.dart` - "unwraps success envelope with data and meta" | Fixture-like inline JSON. |
| 13 | core/network | "converts error envelope to typed exception with error_code, errors, http status" | Includes `errors` field for validation. |
| 14 | core/network | "handles malformed/non-envelope response safely" | Maps to Unknown/Server/appropriate failure; no crash. |
| 15 | core/network | `test/core/network/auth_interceptor_test.dart` - "adds bearer token when token provider returns token" | Uses fake token provider port. |
| 16 | core/network | "omits authorization when no token" | Sign-in/pre-auth case. |
| 17 | core/network | `test/core/network/idempotency_interceptor_test.dart` - "adds Idempotency-Key when caller supplies key in request options" | Required by P-05/ARCHITECTURE. |
| 18 | core/network | "does not add Idempotency-Key when caller did not supply one" | Prevents accidental retry key invention. |
| 19 | core/network | "preserves caller-supplied key across interceptor pass" | No overwrite. |
| 20 | core/network | `test/core/network/dio_factory_test.dart` - "creates Dio with base url, /api/v1/restaurant prefix, https, explicit timeouts" | Uses test env config. |
| 21 | core/network | "registers interceptors in order auth, idempotency, envelope, logging" | Inspect interceptor list/order. |
| 22 | core/logging | `test/core/logging/redacting_logger_test.dart` - "redacts token/password/customer name/phone/address" | T-SEC-01 adjacent guard; no secrets/PII in log output. |
| 23 | core/logging | "supports log levels and does not use print" | If feasible via injected sink; otherwise verify via behavior. |

### Integration/smoke (core)

| Order | Layer | Test | Intent |
| --- | --- | --- | --- |
| 24 | integration | `test/core/network/dio_stack_integration_test.dart` (or integration_test if needed) - "Dio stack maps a 401 error envelope to UnauthenticatedFailure through interceptors" | Uses `http_mock_adapter` or Dio adapter stub; proves stack wiring. |

## 4. Files to create / change (expected)

### Create (planned)
- `lib/core/error/result.dart` (or `lib/core/result/result.dart`) - sealed `Result<T>`.
- `lib/core/error/failures.dart` - failure types.
- `lib/core/error/error_mapper.dart` - `error_code` first, HTTP fallback.
- `lib/core/error/exceptions.dart` (if needed) - typed network/envelope exceptions for interceptor-to-mapper boundary; keep internal to core/data.
- `lib/core/network/dio_factory.dart` - Dio creation/config.
- `lib/core/network/interceptors/auth_interceptor.dart`
- `lib/core/network/interceptors/idempotency_interceptor.dart`
- `lib/core/network/interceptors/envelope_interceptor.dart`
- `lib/core/network/interceptors/logging_interceptor.dart` (or logging wired via logger package adapter).
- `lib/core/network/envelope/envelope.dart` or parser helpers.
- `lib/core/network/api_request_options.dart` (or small constants) - request `extra` key name for idempotency key/caller metadata; must be documented and stable.
- `lib/core/time/clock.dart`
- `lib/core/money/money.dart`
- `lib/core/logging/app_logger.dart` / redacting logger implementation.
- `lib/core/config/app_environment.dart` (if not created in T-00) or extend T-00 config.
- Tests mirroring the above under `test/core/...`.
- `test/fixtures/api/errors/*.json` for error envelope fixtures (VALIDATION_ERROR, INVALID_STATE, CONFLICT, etc.) as needed.

### Change (planned)
- `lib/core/di/*` - register core singletons/factories as appropriate (Dio, Clock, logger, error mapper) following composition root rule. No global singletons outside `core/di`.
- `pubspec.yaml` - **PROTECTED**; only if T-01 needs dependencies already approved by TECH_STACK but not added in T-00 (`dio`, `equatable`, `uuid`, `logger`, `mocktail`, `http_mock_adapter` may be dev deps; confirm). Any addition must be in approved TECH_STACK.
- `analysis_options.yaml` - only if needed for generated/code style; avoid.
- `STATUS.md` - ledger updates.

### Must not change
- `core/alert/*`, `core/sync/*` (no files inside).
- `core/storage` secure token implementation (T-02).
- Feature code.
- Approved docs except task/status planning artifacts.
- Protected skills/AGENTS/DECISIONS content except reporting proposals.

## 5. Protected files / areas

| File / area | Why protected | Plan |
| --- | --- | --- |
| `core/network` (envelope parser, auth interceptor, idempotency interceptor) | Explicitly protected by AGENTS.md | Implementation requires owner approval of this plan; after creation, future changes need DECISIONS proposal and stop. |
| `core/error` (error_code mapper) | Explicitly protected by AGENTS.md | Same as above. |
| `pubspec.yaml` | Protected | Only approved deps; owner review. |
| CI files | Protected | Unlikely in T-01; avoid. |

## 6. Contract shape status

T-01 builds generic infrastructure; it must not create route-specific data sources/models. Contract awareness:

| Area | Status | What T-01 may do | What waits |
| --- | --- | --- | --- |
| Envelope shape (I-19) | APPROVED by inherited decision | Implement generic envelope parser for `success`, `message`, `data`, `meta`, `error_code`, `errors`. | None, but keep tolerant to route-specific `data` shapes. |
| Error codes in `ERROR_MAP.md` | DRAFT doc, maps inherited/expected codes | Implement mapper table as specified; treat as owner-reviewable. | Owner approval of ERROR_MAP.md. |
| Route response DTOs (Q-005/Q-006 partial routes) | PARTIAL | No DTOs/data sources. Generic envelope only. | Feature tasks after shape approval. |
| Idempotency behavior (I-24, D-105, Q-020 resolved) | Inherited/resolved | Implement caller-supplied key header plumbing; handle 409 CONFLICT/422 IDEMPOTENCY_MISMATCH mapping. | Outbox retry policy in T-08. |
| Auth token transport | APPROVED direction | Bearer token interceptor via abstraction. | Secure storage and session lifecycle in T-02. |

## 7. Risks / open questions / conflicts

| ID | Type | Detail | Blocks |
| --- | --- | --- | --- |
| R-T01-1 | Blocker | Specs DRAFT; protected core areas require owner approval before implementation. | Implementation start |
| R-T01-2 | Design decision needed | **Timeout values**: ARCHITECTURE says "Timeouts are explicit (values proposed at T-01)". Proposal for owner review: connect 10s, send 15s, receive 20s; adjust for tablet-on-wifi after field testing. Must be confirmed before implementation. | AC-T01-04 |
| R-T01-3 | Design decision needed | **Idempotency request key transport**: propose `RequestOptions.extra['idempotencyKey']` (or a typed constant) set by repository/caller; interceptor reads it and sets `Idempotency-Key` header. This avoids interceptor inventing keys and supports outbox reuse. Owner/implementer must confirm exact key name during implementation. | AC-T01-06, T-08 compatibility |
| R-T01-4 | Design decision needed | **Result location**: ARCHITECTURE shows `Result<T>` in error model section; plan proposes `lib/core/error/result.dart` alongside failures. Alternative `core/result/`. Pick one and keep consistent. | imports/conventions |
| R-T01-5 | Dependency | `dio`, `equatable`, `uuid`, `logger`, `mocktail`, `http_mock_adapter` are in TECH_STACK (PROPOSED). Adding them touches protected `pubspec.yaml`. | implementation |
| R-T01-6 | Contract ambiguity | `RESTAURANT_UNAVAILABLE` is described in ERROR_MAP as "module code, 422" - mapper needs rule for distinguishing from generic 422 VALIDATION_ERROR. Plan proposes: if HTTP 422 and `error_code == 'RESTAURANT_UNAVAILABLE'`, map to a dedicated failure or `ValidationFailure` with a specific marker; ARCHITECTURE failure list does not include `RestaurantUnavailableFailure`. **Owner decision needed:** add `RestaurantUnavailableFailure` to failure set (requires ARCHITECTURE/ERROR_MAP alignment) or map to `ValidationFailure` with code metadata. Do not invent silently. | AC-T01-03, error model |
| R-T01-7 | Security | Logging interceptor must never log Authorization header, cookie, token, password, customer PII. Redaction rules need tests and careful default. | T-SEC-01 style confidence |
| R-T01-8 | Env/config | Base URL and HTTPS enforcement depend on T-00 env config shape. If T-00 not done, define minimal interface. | T-00 dependency |

## 8. Commands that prove done (implementation phase)

```powershell
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
# Focused core tests during development:
flutter test test/core/money/
flutter test test/core/time/
flutter test test/core/error/
flutter test test/core/network/
flutter test test/core/logging/
```

All outputs must be recorded in final report. Do not claim pass without running.

## 9. Handoff / plan summary

This plan is read-only. No application code, no pubspec/lib changes were made. T-01 creates protected core areas (`core/network`, `core/error`) and should be implemented only after T-00 is done and owner approves this plan. Resolve R-T01-2, R-T01-3, R-T01-6 before implementation.
