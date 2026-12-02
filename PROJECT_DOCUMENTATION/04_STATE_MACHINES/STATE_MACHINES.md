# Restaurant app: state machines

| Property | Value |
| --- | --- |
| ID | RST-STATES |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `../03_API/API_CONTRACT_MAP.md`, `../01_ARCHITECTURE/ALERTS.md`, `../01_ARCHITECTURE/OFFLINE_AND_SYNC.md` |

The server owns every transition; the app offers only the next legal action and treats the server answer as final. Status values are stable strings from the backend, never translated text.

## 1. Order request

```
placed -> accepted   (restaurant accepts: the Order is created, payment captured)
placed -> rejected   (restaurant rejects: hold voided)
placed -> expired    (10 minutes without an answer, by the server)
placed -> cancelled  (by the customer, before acceptance)
```

| From | Restaurant action | To | Route |
| --- | --- | --- | --- |
| placed | "Accept" | accepted | `accept` |
| placed | "Reject" (optional reason) | rejected | `reject` |

The restaurant never causes `expired` or `cancelled`. Accept and reject are offered only while the request is `placed` and `expires_at` is in the future (as last read from the server).

## 2. Order

```
accepted -> preparing -> ready -> completed (by the delivery)
   '---------'-----------'------> cancelled (admin only, after the COO's phone decision)
```

| From | Restaurant action | To | Route |
| --- | --- | --- | --- |
| accepted | "Start preparing" | preparing | `preparing` |
| preparing | "Ready" | ready | `ready` |

Ready alerts the dispatcher on the server. The restaurant has no cancel control.

## 3. Approval

```
not_submitted -> pending -> approved
      ^             |-> rejected -> pending (the restaurant may submit again)
      '-------------'
approved -> suspended (admin) -> approved (admin)
```

| From | Restaurant action | To | Route |
| --- | --- | --- | --- |
| not_submitted or rejected | "Submit for approval" | pending | `approval-request` |

Approve, reject, suspend and reactivate are admin actions and do not exist in the app (T-RULE-01).

## 4. Store status

`accepting_orders` true or false (pause and resume), set by the restaurant. Ordering is also blocked by the server outside working hours, when suspended, or when not approved; those are shown but not controlled.

## 5. New-order alert (client only)

```
idle -> ringing (any waiting `placed` request)
ringing -> silenced_30s -> ringing (if still waiting)
ringing | silenced_30s -> idle (all answered, expired or cancelled)
ringing -> degraded (sound cannot play: visual fallback)
any -> offline_warning (no connection)
```

Details and tests: `../01_ARCHITECTURE/ALERTS.md`.

## 6. Session

```
signed_out -> signed_in_approved | signed_in_gated (not approved or suspended)
signed_in_* -> session_expired -> signed_in_* (same restaurant, outbox kept)
signed_in_* -> signed_out (warns if unsent actions exist)
```

## 7. Outbox action

```
pending -> sending -> done
              |-> pending (retry) | superseded | rejected -> (dependents) blocked
```

Rules: `../01_ARCHITECTURE/OFFLINE_AND_SYNC.md` sections 4 and 6.
