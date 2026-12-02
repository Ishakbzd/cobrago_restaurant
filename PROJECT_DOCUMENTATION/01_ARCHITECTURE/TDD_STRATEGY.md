# Restaurant app: TDD strategy

| Property | Value |
| --- | --- |
| ID | RST-TDD |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |

## 1. The loop

Red, green, refactor, for every behavior: write a failing test that states the behavior, watch it fail for the right reason, write the least code that passes, then clean up with the tests green. A task ends only with tests that were actually run. Tests are never edited, skipped or deleted to make a build pass.

## 2. Order of work inside a feature

1. **Domain first:** entities and value objects, then each use case against a fake repository (pure Dart).
2. **Data next:** model parsing against JSON fixtures; data source against a stubbed Dio; repository implementation (mapping, failures, outbox decisions) against fake data sources.
3. **Bloc:** `bloc_test` for every event and state transition with fake use cases.
4. **Presentation:** widget tests for each state the restaurant can see: loading, empty, content, failure, offline, pending sync.
5. **Integration:** one flow test per vertical slice with Dio stubbed at the adapter and an in-memory database.

## 3. What each layer proves

| Layer | Must prove | Does not test |
| --- | --- | --- |
| Domain | Value equality, derived values (time left, legal next step, `AlertPolicy`), use case parameters and failures | Anything with Flutter |
| Models | Parse every field of the approved fixture; tolerate absent optional fields; reject malformed required fields | Business rules |
| Data sources | Path, method, headers (bearer, Idempotency-Key), body | Mapping to entities |
| Repositories | Model to entity, `error_code` to failure, outbox decisions, refresh after success | UI |
| Blocs | Every event gives the expected state sequence; double taps are dropped; failures carry the right failure | Widgets |
| Widgets | Each state renders the right controls, large targets, localized text, disabled actions while in flight | Business rules |
| Alert engine | `AlertPolicy` over time with fake clock and fake player | Real audio hardware |
| Outbox | Ordering, retry with backoff, key reuse, conflict handling, restart persistence | UI |

## 4. Contract fixtures

- Each approved route has a JSON fixture in `test/fixtures/api/<route>/`, copied from the approved OpenAPI example or written to match its schema.
- Routes or fields marked PENDING in `03_API/API_CONTRACT_MAP.md` have no fixture and no data source; their use cases and Blocs are tested with fake repositories. When the owner approves a shape: fixture first, then model and data source.
- Error fixtures exist for every `error_code` in `03_API/ERROR_MAP.md`.

## 5. Time, randomness and ids

Never call `DateTime.now()`, `Random` or `Uuid` directly in code under test. Inject `Clock` and an id generator. Timer-based behavior (polling, alert silence, expiry countdown, backoff) is tested with `fakeAsync`.

## 6. Naming and structure

`test/` mirrors `lib/`. File `foo.dart` has `foo_test.dart`. A test name states behavior: `"accept is not offered after the request has expired"`. Builders create test objects (`anOrderRequest()`, `anOrder()`).

## 7. Critical test list (named, mandatory)

| ID | Test |
| --- | --- |
| T-SEC-01 | The token is never written to logs or non-secure storage |
| T-SEC-02 | A 401 clears the session but keeps the outbox |
| T-SEC-03 | A restaurant that is not approved or is suspended sees only the gate screen |
| T-RULE-01 | No control exists to approve, suspend or reactivate the restaurant |
| T-RULE-02 | Accept and reject are offered only for `placed`, unexpired requests |
| T-RULE-03 | Only the legal next order step is offered (preparing, then ready) |
| T-RULE-04 | No cancel control exists for an accepted order |
| T-RULE-05 | No ratings are shown anywhere |
| T-IDEM-01 | A retried action reuses its original Idempotency-Key and body |
| T-IDEM-02 | A double tap creates one action |
| T-OFF-01 | Accept and reject are never queued, and the alert keeps ringing on failure |
| T-OFF-02 | Preparing and ready taken offline persist across a restart and sync in order |
| T-OFF-03 | A 409 that shows the server is already past the target drops the queued action quietly |
| T-ALERT-01 to 07 | The alert tests in `ALERTS.md` |
| T-MONEY-01 | Money never uses floating point; a typed price of 12.50 becomes 1250 cents |
| T-UI-01 to 06 | The UI tests in `DESIGN_SYSTEM.md` |
| T-HOURS-01 | A range with `closes_at` earlier than `opens_at` is shown as crossing midnight, without time zone conversion |
| T-L10N-01 | No user-visible string is hard-coded |

## 8. Definition of done (per task)

Acceptance criteria met; tests written first and passing; `flutter analyze` clean; format clean; coverage floor held; no hard-coded text; no new dependency; no change to a protected file without an approved decision; STATUS.md updated; final report with real command output.

## 9. Device testing

Before release: a pass on the real tablet on a restaurant's wifi: wifi loss during an incoming request, volume low or muted, app backgrounded and brought back, a request expiring while the app is offline, label printing, sign-in after the session expires.
