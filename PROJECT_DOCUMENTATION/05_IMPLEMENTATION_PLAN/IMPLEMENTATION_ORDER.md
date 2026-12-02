# Restaurant app: implementation order

| Property | Value |
| --- | --- |
| ID | RST-PLAN |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `../../STATUS.md`, `../../DECISIONS.md`, `../03_API/API_CONTRACT_MAP.md` |

## 1. Principle

Build the part that must not fail first: receiving and answering orders. Then the setup screens. A task that needs a PARTIAL route builds domain, use case and Bloc first and waits for the owner for the response model.

## 2. Gates before any code

1. The owner approves the architecture, `TECH_STACK.md` (P-01), the alert design and this plan.
2. Q-001 (devices and orientation) is answered for T-00 and T-03.
3. Each feature spec is approved before its task starts (agents may not implement DRAFT specs).

## 3. Tasks

| Task | Content | Needs approved | Can start before the shape questions? |
| --- | --- | --- | --- |
| T-00 | Project skeleton, folders, lints, CI gate commands, build-time environments | Stack, Q-001 | Yes |
| T-01 | Core: Dio factory, envelope parser, error mapper, `Result`, `Clock`, `Money`, logging | Architecture | Yes |
| T-02 | Secure token store; sign-in, sign-out, sessions (F01) | F01 | Yes: ignore the `account` object until Q-006 |
| T-03 | App shell: router with guards, theme, localization, connection banner | F01 | Yes |
| T-04 | Alert engine in `core/alert` (policy, ports, banner state) | `ALERTS.md` | Yes: independent of route shapes |
| T-05 | Order requests: polling, board, accept, reject (F07) | F07 | Domain, Bloc and the accept and reject calls yes; list model waits for Q-005 |
| T-06 | Orders: preparing, ready, detail, history, label data (F08) | F08 | Preparing and ready yes; lists and detail wait for Q-005 |
| T-07 | Pause and resume (F09) | F09 | Request side yes; response waits for Q-005 |
| T-08 | Outbox core for the queueable actions | `OFFLINE_AND_SYNC.md` | Yes |
| T-09 | Profile and approval (F02, F03) | F02, F03 | Yes: APPROVED_SHAPE; documents wait for Q-012 |
| T-10 | Working hours (F04) | F04 | Yes; Q-014 refines |
| T-11 | Menu items and availability (F05) | F05 | Yes; picture upload waits for Q-007 |
| T-12 | Option groups and options (F06) | F06 | Yes |
| T-13 | Payout statements (F10) | F10 | Waits for Q-005 |
| T-14 | Complaints and customer report (F11, F12) | F11, F12 | Report: yes. Complaint detail waits for Q-005; customer id waits for Q-021 |
| T-15 | Push device registration (F13) | F13 | Yes |
| T-16 | Label printing | Q-011 | Waits for Q-011 |
| T-17 | Tablet testing on the restaurant's wifi, release readiness | All above | n/a |
| T-18 | Earnings and statistics (F14) | Q-009 | BLOCKED |
| T-19 | Bank information (F15) | D-189 | Out of scope |

## 4. Slices

| Slice | Contents | Proves |
| --- | --- | --- |
| S0 Foundation | T-00 to T-04, T-08 | Architecture, network, errors, auth, alert, outbox |
| S1 Orders | T-05, T-06, T-07, T-15 | A restaurant can receive, answer and fulfil orders end to end |
| S2 Setup | T-09 to T-12 | Profile, approval, hours, menu, options |
| S3 Money and support | T-13, T-14, T-16 | Payouts, complaints, reports, labels |
| S4 Release | T-17 (and T-18 if unblocked) | Field readiness |

Order follows P-06.

## 5. Per-task rule

Every task has its own task file listing the stories and acceptance criteria it covers, the tests to write first, the files it may touch, and the protected files it must not edit. The `plan-task` skill produces it; the owner approves it before `implement-task` starts.
