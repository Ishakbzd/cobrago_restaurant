# STATUS.md: task ledger

The agent updates this file. It is the memory of the project across sessions. Status values: PENDING, BLOCKED (reason), IN PROGRESS (write-ahead note), DONE (commit and gate result), REVIEWED, VERIFIED (owner).

**Documentation set v0.1 (November 27, 2026): DRAFT.** Nothing is approved yet. No application code exists. The first action is the owner's review of `PROJECT_DOCUMENTATION/` and `DECISIONS.md` (open questions Q-001 onward).

| Task | Title | Status | Notes |
| --- | --- | --- | --- |
| T-00 | Project skeleton, lints, CI, flavors | DONE (implemented 2026-12-01; owner approved T-00/T-01) | Commit `d96dc34` (baseline), `dba49f0` (T-00). Files: `lib/main.dart`, `lib/app.dart`, `lib/core/theme/app_theme.dart`, `lib/core/config/app_environment.dart`, env JSONs, `analysis_options.yaml`, `pubspec.yaml`, CI workflow, tests. Gates: `dart format --set-exit-if-changed .` pass, `flutter analyze` pass, `flutter test` pass (22 tests at T-00+T-01 end). Protected files changed with owner approval: `pubspec.yaml`, `.github/workflows/ci.yml`. |
| T-01 | Core network, envelope, error mapping | DONE (implemented 2026-12-01; owner approved T-00/T-01) | Commit `d7d11d2`. Files: `lib/core/error/*`, `lib/core/network/*`, `lib/core/money/money.dart`, `lib/core/time/clock.dart`, `lib/core/logging/app_logger.dart`, core tests. Protected core areas created with owner approval: `core/network`, `core/error`. Design choices recorded: timeouts 10s/15s/20s; idempotency key via `ApiRequestOptions.idempotencyKey`; `RESTAURANT_UNAVAILABLE` mapped to `ValidationFailure` (no new failure type) pending owner spec decision. |
| T-02 | Secure storage and auth (login, sessions) | DONE (implemented 2026-12-02; owner approved, OQ proposals used) | Commit `fa53d14`. Added `core/storage/token_store.dart` (secure+in-memory), auth_session domain/data/bloc: sign-in/sign-out/sign-out-everywhere/list-sessions/restore; token extracted from login, account ignored (Q-006); session parsing defensive; 401 sign-in mapped by ErrorMapper; sign-out clears local token even on remote failure. Tests: token store, sign-in/out use cases, datasource/model/repo, AuthBloc. `flutter analyze` pass; `flutter test` 41 pass. Protected `pubspec.yaml` changed with approved deps (`flutter_secure_storage`, `flutter_bloc`, `bloc`, `bloc_concurrency`, `get_it`, `bloc_test`). Remaining: full sessions UI/page wiring, T-SEC-02 outbox retention contract integration (T-08), router/gate (T-03), Q-006 shape finalization. |
| T-03 | App shell: router, theme, localization | PENDING | Theme waits for Q-025 (design inputs) |
| T-04 | New-order alert engine (`core/alert`) | PENDING | Q-017 |
| T-05 | Order requests: list, polling, accept, reject (slice 1) | PENDING | List item shape is unspecified (Q-005); Q-004 |
| T-06 | Order fulfilment: preparing, ready, detail, history | PENDING | Q-004, Q-005 |
| T-07 | Store status: pause and resume | PENDING | Response shape unspecified (Q-005) |
| T-08 | Outbox (offline queue) core | PENDING | Only for the queueable actions in `OFFLINE_AND_SYNC.md` |
| T-09 | Profile and approval, including submit for approval | PENDING | Q-013 |
| T-10 | Working hours | PENDING | Q-014 |
| T-11 | Menu items and availability | PENDING | Q-007, Q-008 |
| T-12 | Option groups and options | PENDING | |
| T-13 | Payout statements | PENDING | Item shape unspecified (Q-005) |
| T-14 | Complaints and customer report | PENDING | Q-005 |
| T-15 | Push device registration (FCM) | PENDING | |
| T-16 | Label printing | PENDING | Q-011 |
| T-17 | Tablet testing over the restaurant's wifi, release readiness | PENDING | |
| T-18 | Earnings and statistics | BLOCKED | Deferred by D-139 until the owner supplies requirements (Q-009) |
| T-19 | Bank information | OUT OF SCOPE | Decided out of scope (D-189) |
