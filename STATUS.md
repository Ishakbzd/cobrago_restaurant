# STATUS.md: task ledger

The agent updates this file. It is the memory of the project across sessions. Status values: PENDING, BLOCKED (reason), IN PROGRESS (write-ahead note), DONE (commit and gate result), REVIEWED, VERIFIED (owner).

**Documentation set v0.1 (November 27, 2026): DRAFT.** Nothing is approved yet. No application code exists. The first action is the owner's review of `PROJECT_DOCUMENTATION/` and `DECISIONS.md` (open questions Q-001 onward).

| Task | Title | Status | Notes |
| --- | --- | --- | --- |
| T-00 | Project skeleton, lints, CI, flavors | IN PROGRESS (plan drafted 2026-12-01; awaiting owner approval; no code changes) | Plan: `PROJECT_DOCUMENTATION/05_IMPLEMENTATION_PLAN/tasks/T-00_project_skeleton.md`. Expected planning artifacts touched: that task file, `STATUS.md`. Blockers before implement-task: specs/TECH_STACK/P-01 approval, Q-001 specifics (OS/min versions/orientation), git init decision, protected-file approval for `pubspec.yaml`/CI. No app/lib/pubspec files created. |
| T-01 | Core network, envelope, error mapping | IN PROGRESS (plan drafted 2026-12-01; awaiting owner approval; no code changes) | Plan: `PROJECT_DOCUMENTATION/05_IMPLEMENTATION_PLAN/tasks/T-01_core_foundation.md`. Depends on T-00. Expected planning artifacts touched: that task file, `STATUS.md`. Blockers before implement-task: spec approval, protected-core approval (`core/network`, `core/error`), timeout/idempotency-key transport/RESTAURANT_UNAVAILABLE failure decisions. No app/lib/pubspec files created. |
| T-02 | Secure storage and auth (login, sessions) | PENDING | |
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
