# Restaurant app: offline behavior and sync

| Property | Value |
| --- | --- |
| ID | RST-OFFLINE |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `ARCHITECTURE.md` section 6, `ALERTS.md`, `../03_API/ERROR_MAP.md`, D-062 (inherited decision I-09) |

## 1. Goal

The restaurant's wifi will sometimes drop. Money and time make most actions unsafe to replay late, so this app queues only a small set of low-risk actions and is honest about everything else.

## 2. What is queued and what is not

| Action | Queued when offline? | Why |
| --- | --- | --- |
| Preparing, ready | Yes | Low risk; the restaurant is standing at the stove |
| Item availability (in stock or out) and daily limit | Yes | Single-field update |
| Pause and resume accepting orders | Yes | Single action |
| Accept, reject | No (P-03) | Time-limited (10 minutes) and accepting captures the payment; the alert keeps ringing |
| Menu item create, edit, delete; option groups and options | No (P-04) | Multi-field edits can conflict |
| Profile, hours, approval request, documents | No | Need confirmation from the server |
| Report a customer | No | Low volume; requires an order context |
| Sign-in, sign-out, sessions | No | Need the server (sign-out always clears locally) |
| Device registration | Own retry on reconnect | Not a user action |
| Reads | Cached last good response, marked "offline, last updated" | |

## 3. Outbox record

One row per queued action: local id; restaurant id; action type; target id (order or menu item); payload (frozen); idempotency key (created once, reused on every retry); status; attempts and next attempt time; created at (device clock, for display and ordering only); last failure type. The payload and key never change after creation.

## 4. Lifecycle

```
pending -> sending -> done (row removed)
              |-> pending (retry: no network, timeout, 5xx, 429)
              |-> superseded (server already past the target; removed quietly)
              |-> rejected (server refused it: shown to the restaurant)
              '-> blocked (an earlier action on the same target was rejected)
```

First in, first out per target; one request in flight at a time.

## 5. When the worker runs

On enqueue; when connectivity returns; when the app resumes; when the session is valid again; on a timer while rows exist. A connectivity hint is not proof: the first request decides.

## 6. Outcomes of a send attempt

| Outcome | Action |
| --- | --- |
| 2xx | Remove the row; refresh the board |
| No response, timeout, 5xx | Keep, retry with exponential backoff and jitter, same key |
| 429 | Keep, wait, retry |
| 401 | Pause the outbox; session expired; rows kept |
| 403 | Pause; refresh the profile (suspension or approval may have changed) |
| 404 | Mark `rejected` |
| 409 INVALID_STATE | Refresh the order. If it is already at or past the target mark `superseded`; otherwise `rejected` |
| 409 CONFLICT | The same request is still running on the server: wait and retry with the same key (I-24) |
| 422 | Mark `rejected` (a correction is needed) |
| 422 IDEMPOTENCY_MISMATCH | `rejected`, logged as an app defect; never rewrite the payload |

"Already at or past the target" is a pure domain function per action type (T-OFF-03).

## 7. What the restaurant sees

The order screen shows the confirmed server state plus a clearly marked overlay of pending steps ("waiting to sync"). A persistent indicator shows offline status and the number of pending actions. A `rejected` action opens a clear message with one next step. The app never claims a step is confirmed before the server said so.

## 8. Read cache

The last good profile, hours, menu, active orders and statements are stored locally with the fetch time and shown with an offline marker. The order history is not cached (proposal), because it holds customer data that is only needed while viewing.

## 9. Sessions and accounts

Rows belong to the restaurant that created them. A different restaurant signing in on the same tablet does not send them; the new user sees them as "pending actions from another account" and may keep or discard them (proposal, decided at T-08). Sign-out warns when unsent actions exist.

## 10. Order requests are not queued, but must not be lost

Because accept and reject are not queued, an incoming request with no connection cannot be answered. The alert keeps ringing, the banner states that there is no connection, and the restaurant is told what to do (Q-024). When the connection returns the request is either still `placed` and can be answered, or already expired.

## 11. Known limits and risks

1. Queued preparing and ready steps are stamped when the server receives them (Q-023).
2. A request can expire while the tablet is offline; the customer is released by the server, and the app shows "expired" afterward.
3. No background sync in v1: the queue runs while the app is open.

## 12. Tests

T-OFF-01 to T-OFF-03, T-IDEM-01, T-IDEM-02, T-SEC-02, plus restart persistence, backoff with `fakeAsync`, ordering per order, account switch.
