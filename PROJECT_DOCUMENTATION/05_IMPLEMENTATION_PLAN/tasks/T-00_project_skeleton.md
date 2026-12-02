# T-00: project skeleton, lints, CI gate commands, build-time environments

| Property | Value |
| --- | --- |
| Task | T-00 |
| Status | DRAFT - plan awaiting owner approval |
| Mode | plan-task (read-only planning; no application code created) |
| Planned by | agent session, 2026-12-01 |
| Depends on | Owner approval of this plan; approval gates listed below |

## 0. Approval gates and blockers (must resolve before `implement-task`)

- **Spec status blocker:** `plan-task` requires the specs for the task to be APPROVED. The following referenced documents are currently DRAFT: `AGENTS.md` is the repo rule file (not a spec status in the index), `PROJECT_DOCUMENTATION/00_INDEX.md`, `01_ARCHITECTURE/ARCHITECTURE.md`, `01_ARCHITECTURE/TECH_STACK.md` (P-01 still PROPOSED in `DECISIONS.md`), `01_ARCHITECTURE/TDD_STRATEGY.md`, `01_ARCHITECTURE/DESIGN_SYSTEM.md`, `05_IMPLEMENTATION_PLAN/IMPLEMENTATION_ORDER.md`. **Do not start implementation until the owner marks the required specs APPROVED and approves P-01 / the stack.**
- **Q-001 partially answered, not closed:** Owner provided: "target tablets and OS, orientation, foreground only during opening hours". This does not fully answer Q-001 as written in `DECISIONS.md`: which tablets and OS (Android, iOS, both), minimum versions, orientation (portrait/landscape/both), and whether kiosk/always-on mode is wanted. The plan assumes the owner answer means: tablet form factor; OS/minimum versions still to be confirmed; orientation still to be confirmed; foreground-only during opening hours (not full kiosk). **Owner must confirm exact OS targets, minimum versions, and orientation before T-00 is implemented.**
- **Q-025 partial:** Owner said "design is a neutral Material 3 theme" - aligns with `DESIGN_SYSTEM.md` fallback. Q-025 remains OPEN for brand colors, dark theme, dynamic color, expressive, icon set. T-00 may only create the neutral placeholder theme scaffold per `DESIGN_SYSTEM.md` section 7.
- **Protected files:** `pubspec.yaml` is a protected file (AGENTS.md). CI files are protected. Changing them requires owner review / approved decision as stated in AGENTS.md. This plan proposes the minimal changes needed; owner approval of this plan is required before editing protected files during implementation.
- **Git:** the workspace is not a git repository (`git status` returned fatal). `resume-session` and write-ahead/commit rules assume git. Owner should decide whether to initialize git as part of T-00 or separately. This plan assumes git initialization is in scope for T-00 only if owner approves; otherwise commit-after-file-group rule cannot be satisfied.
- **Existing skeleton:** `flutter create` skeleton exists (`lib/main.dart` counter app, `test/widget_test.dart`, default `pubspec.yaml`, `analysis_options.yaml`, Android/iOS folders). T-00 must replace/refactor skeleton carefully; the default widget test currently passes.

## 1. Stories / scope

From `IMPLEMENTATION_ORDER.md` T-00: "Project skeleton, folders, lints, CI gate commands, build-time environments". Needs approved: Stack, Q-001. Can start before shape questions: Yes.

Scope covered by this plan:
- Establish clean-architecture folder layout per `ARCHITECTURE.md` section 4, including empty placeholder structure for `core/alert` and `core/sync` directories only as layout readiness (no implementation files inside them, per task instruction).
- Configure linting/analysis baseline (`very_good_analysis` proposed in TECH_STACK; confirm exact lint package/version at implementation after approval).
- Define CI gate commands and add CI configuration files (protected) if owner approves.
- Define build-time environment configuration for `dev`, `staging`, `prod` using `--dart-define-from-file` as proposed in TECH_STACK.
- Replace Flutter counter skeleton with minimal app bootstrap entry points (`main.dart`, `app.dart`) consistent with architecture, without implementing features.
- Add test scaffolding conventions (`test/` mirrors `lib/`, `test/fixtures/`, `integration_test/`).

Out of scope (explicit):
- Any feature implementation (T-02+).
- Any code inside `core/alert/` or `core/sync/` beyond directory presence/readiness if needed; instruction says "Keep the folder layout ready for core/alert and core/sync, but create nothing in them."
- T-02 or later.
- Adding dependencies not approved in `TECH_STACK.md`.
- Choosing OS/minimum versions/orientation not confirmed by owner.

## 2. Acceptance criteria

- AC-T00-01: Repository has the folder layout described in `ARCHITECTURE.md` section 4, with `core/alert/` and `core/sync/` present as empty layout placeholders (no Dart implementation files created inside them).
- AC-T00-02: `analysis_options.yaml` enforces the approved lint baseline; `flutter analyze` reports no issues.
- AC-T00-03: `dart format --set-exit-if-changed .` passes.
- AC-T00-04: Build-time environment config exists for `dev`, `staging`, `prod` via `--dart-define-from-file` files; no secrets committed; config shape is documented in-file/comments minimally and consistent with TECH_STACK.
- AC-T00-05: CI gate command configuration exists (protected file change, owner-approved) covering at minimum format, analyze, test; coverage floor decision recorded (TDD/TECH_STACK propose floor - owner must confirm).
- AC-T00-06: Default Flutter counter app is removed/replaced by a minimal neutral Material 3 bootstrap (`main.dart` env bootstrap only, `app.dart` MaterialApp shell placeholder) that compiles and has no hard-coded user-facing business strings beyond temporary app title if unavoidable; all future strings must go through l10n (l10n scaffold may be minimal placeholder or deferred to T-03 per plan - see open question).
- AC-T00-07: `flutter test` passes after skeleton replacement; default counter test is removed/replaced with appropriate smoke test(s).
- AC-T00-08: No dependency added outside the approved TECH_STACK; `pubspec.yaml` changes are minimal and justified.

## 3. Exact tests to write first (TDD order)

T-00 is mostly infrastructure; tests focus on enforceable conventions and smoke behavior. Write failing tests first where applicable; for config/file-structure checks, use targeted Dart tests only if they add value and are stable. Do not create brittle tests that fight Flutter tooling.

| Order | Layer / type | Test name (proposed) | Purpose | Notes |
| --- | --- | --- | --- | --- |
| 1 | Tooling/smoke | `test/app_smoke_test.dart`: "app builds with neutral Material 3 theme" | Replace counter test; ensure `App`/bootstrap builds without counter behavior. | Write first after deciding minimal app shape; will fail until skeleton replaced. |
| 2 | Unit (core/config) | `test/core/config/build_environment_test.dart`: "reads expected dart-define keys for dev/staging/prod config shape" (if config class created) | Proves env config reads build-time defines and exposes required keys (e.g. API base URL key name). | Only create if T-00 introduces a small config reader; keep pure Dart where possible. Do not assert secret values. |
| 3 | Source/guard test (optional, lightweight) | `test/core/theme/no_raw_color_literal_test.dart` or defer to T-03/T-UI-02 | `DESIGN_SYSTEM.md` T-UI-02 is a release-quality guard; may be premature in T-00. | **Recommendation:** defer T-UI-02 enforcement to T-03/theme task unless owner wants it now; document deferral. |
| 4 | Integration/smoke | `integration_test/app_bootstrap_test.dart`: "app launches" | Minimal launch smoke on supported tablet target. | Depends on Q-001 device target; may be added as placeholder skipped only with owner-approved reason - better to keep runnable on default device. |

**TDD note:** For file moves/skeleton replacement, the "failing test" may be the replaced smoke test failing against old counter expectations or a new smoke test failing before `app.dart` exists. Record the red/green evidence during implementation.

## 4. Files to create / change (expected)

> Exact paths may be adjusted during implementation if needed, but must stay within architecture and this plan. Protected files marked.

### Create (planned)
- `lib/app.dart` - MaterialApp shell placeholder (neutral M3 theme, no router yet or minimal placeholder; T-03 owns router/guards/l10n wiring).
- `lib/core/config/` - build-time env/config reader (pure Dart where possible).
- `lib/core/theme/` - neutral Material 3 theme placeholder (seed-based, no brand values) per `DESIGN_SYSTEM.md` section 7.
- `lib/core/di/` - DI composition root placeholder (empty/minimal, no registrations beyond what T-00 needs).
- `lib/core/alert/.gitkeep` or equivalent empty placeholder **only if needed for empty dir tracking**; no Dart files inside `core/alert/`.
- `lib/core/sync/.gitkeep` or equivalent empty placeholder **only if needed for empty dir tracking**; no Dart files inside `core/sync/`.
- `lib/core/error/`, `lib/core/network/`, `lib/core/storage/`, `lib/core/l10n/`, `lib/core/router/`, `lib/core/time/`, `lib/core/money/`, `lib/core/logging/` - directory scaffolds as needed; avoid creating dead code. Prefer creating directories when first file is added, except alert/sync layout readiness requested by owner.
- `lib/features/` - empty root or with `.gitkeep` only if necessary.
- `test/app_smoke_test.dart` (replaces default counter test intent).
- `test/core/config/...` tests as needed.
- `test/fixtures/` - empty structure placeholder.
- `integration_test/app_bootstrap_test.dart` (minimal).
- Environment define files (location to confirm): e.g. `env/dev.json`, `env/staging.json`, `env/prod.json` or `dart_defines/` - **must not contain secrets**; contain API base URL and environment name only as approved.
- CI config: `.github/workflows/ci.yml` or project-chosen CI file - **protected CI file**.

### Change (planned)
- `pubspec.yaml` - **PROTECTED**. Add approved dependencies/dev_dependencies required by T-00/T-01 baseline as approved in TECH_STACK; remove `cupertino_icons` only if unused and approved; keep versions resolved at implementation. Do not add unapproved packages.
- `analysis_options.yaml` - **PROTECTED/config** (treat as protected-by-prudence; not explicitly listed but affects quality gate). Switch to `very_good_analysis` or approved lint set per TECH_STACK/P-01.
- `lib/main.dart` - replace counter bootstrap with environment bootstrap only.
- `test/widget_test.dart` - remove or replace default counter test.
- `README.md` - update minimally with setup/gate commands if appropriate (optional, non-protected).
- `.gitignore` - update for env files/secrets patterns as needed (careful not to ignore required define templates if used; prefer committing templates without secrets).
- `STATUS.md` - ledger updates (allowed).

### Must not change
- Approved docs under `PROJECT_DOCUMENTATION/` except creating task files in implementation plan tasks area is allowed as planning output? Task files are planning artifacts; this plan places them under `PROJECT_DOCUMENTATION/05_IMPLEMENTATION_PLAN/tasks/` as DRAFT planning docs. Owner should confirm location convention.
- `AGENTS.md`, `DECISIONS.md` (read-only; propose changes via report), skills.
- `core/alert/*` implementation, `core/sync/*` implementation - no files created inside.
- Protected core files not yet created; future `core/network`, `core/error`, `core/storage` implementations are T-01/T-02 concerns - T-00 should not implement them.

## 5. Protected files

| File / area | Why protected | Plan |
| --- | --- | --- |
| `pubspec.yaml` | Explicitly protected by AGENTS.md | Only change after owner approves this plan and P-01/stack; minimal diff; no unapproved deps. |
| CI files (`.github/workflows/*`, etc.) | Explicitly protected | Create/change only with owner approval; keep gate commands aligned with TECH_STACK/TDD_STRATEGY. |
| `AGENTS.md`, skills | Explicitly protected | No change. |
| `analysis_options.yaml` | Quality gate / lint baseline | Treat as high-sensitivity; include in owner review. |

## 6. Contract shape status

No API routes in T-00. N/A.

## 7. Risks / open questions / conflicts

| ID | Type | Detail | Blocks |
| --- | --- | --- | --- |
| R-T00-1 | Blocker | All referenced specs are DRAFT; P-01 not approved. `plan-task` requires APPROVED specs before implementation. | Implementation start |
| R-T00-2 | Missing decision | Q-001 incomplete: OS (Android/iOS/both), minimum OS versions, orientation, kiosk/always-on. User said "target tablets and OS, orientation, foreground only..." but did not specify values. | T-00 device config, CI/device matrix, integration test target |
| R-T00-3 | Process | Workspace is not a git repo. AGENTS requires commit after each file group and write-ahead/handoff in STATUS. | Commit discipline; resume-session git steps |
| R-T00-4 | Protected change | `pubspec.yaml` and CI files are protected; plan requires owner review. | Implementation |
| R-T00-5 | Scope ambiguity | "Create nothing in them" for `core/alert` and `core/sync` - empty directories may need `.gitkeep` for git tracking; creating `.gitkeep` is a file inside them. Plan proposes no Dart/code files; `.gitkeep` only if owner/git requires. | Minor |
| R-T00-6 | Dependency choice | TECH_STACK proposes `very_good_analysis` but current project uses `flutter_lints`. Switching lint package is a dependency change requiring P-01 approval. | `pubspec.yaml`, `analysis_options.yaml` |
| R-T00-7 | l10n timing | ARCHITECTURE says l10n in core; T-03 owns app shell localization. T-00 should avoid hard-coded user-visible strings but may need minimal l10n scaffold decision. | AC-T00-06 |
| R-T00-8 | Coverage floor | TECH_STACK/TDD_STRATEGY propose coverage floor at T-00; no value approved. | CI gate |

## 8. Commands that prove done (implementation phase)

All commands must be run and their real output recorded in the final report. Expected commands:

```powershell
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
# If CI config added, run the same commands CI runs locally.
# Build-time env smoke (after env files exist):
flutter build apk --debug --dart-define-from-file=env/dev.json  # only if Android target approved
# or appropriate target per Q-001
```

**Note:** Do not claim pass without running. Device-specific build/integration commands depend on Q-001 answer.

## 9. Handoff / plan summary

This plan is read-only. No application code, no pubspec/lib changes were made. Next step after owner approval: run `implement-task` for T-00 only, following TDD and write-ahead rules. Resolve blockers R-T00-1 to R-T00-4 first.
