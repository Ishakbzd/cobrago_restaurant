# Restaurant app: error map

| Property | Value |
| --- | --- |
| ID | RST-ERR |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `API_CONTRACT_MAP.md`, `../01_ARCHITECTURE/ARCHITECTURE.md` section 9, `../01_ARCHITECTURE/OFFLINE_AND_SYNC.md` section 6 |

The app reads `error_code` first, then the HTTP status as a fallback, and never shows the backend `message`. An unknown `error_code` maps to the failure of its HTTP status class.

## 1. Mapping

| `error_code` | HTTP | Failure | Restaurant sees (localization key, meaning) | Behavior |
| --- | --- | --- | --- | --- |
| `VALIDATION_ERROR` | 422 | `ValidationFailure` | `error.validation`: "Check the highlighted fields." Field errors from `errors` | Stay on the form |
| `UNAUTHENTICATED` | 401 | `UnauthenticatedFailure` | `error.session_expired`: "Please sign in again." On sign-in itself: `error.bad_credentials` | Keep outbox, go to sign-in |
| `FORBIDDEN` | 403 | `ForbiddenFailure` | `error.forbidden` or, when the profile shows not approved or suspended, the gate screen | Refresh the profile |
| `NOT_FOUND` | 404 | `NotFoundFailure` | `error.not_found`: "This item is no longer available." | Refresh the list |
| `INVALID_STATE` | 409 | `InvalidStateFailure` | `error.invalid_state`: "This order has changed. Showing the latest." For an expired request: `error.request_expired` | Refresh |
| `CONFLICT` | 409 | `ConflictFailure` | `error.conflict` | The same request is still running: wait and retry with the same key (I-24) |
| `PAYMENT_DECLINED` | 402 | `PaymentDeclinedFailure` | `error.payment_declined`: "The payment could not be captured, so the order was not accepted." | Refresh the request (Q-019) |
| `RESTAURANT_UNAVAILABLE` (module code, 422) | 422 | `ValidationFailure` | `error.restaurant_unavailable`: "You cannot accept orders right now (closed, paused or not approved)." | Show the status |
| `IDEMPOTENCY_MISMATCH` | 422 | `IdempotencyMismatchFailure` | `error.unexpected` | Log as an app defect |
| (none) | 429 | `RateLimitedFailure` | `error.try_again_soon` | Back off; polling slows down |
| (none) | 5xx | `ServerFailure` | `error.server` | Retry later |
| (none, no response) | n/a | `NetworkFailure` | `error.offline` | Queue only if the action is queueable |
| anything else | any | `UnknownFailure` | `error.unexpected` | Log |

Codes in the backend base set that a restaurant should not meet (coupon codes, `REFUND_AMOUNT_EXCEEDS`, `DRIVER_UNAVAILABLE`) fall to `UnknownFailure` by status.

## 2. Expected errors per route (from the approved specs)

| Route | Expected codes |
| --- | --- |
| `POST /orders/{order}/accept` | 404, 403 foreign request, 409 not `placed` or expired, 422 restaurant unavailable, 402 payment declined, 409 CONFLICT while the same key is still being processed |
| `POST /orders/{order}/reject` | 404, 403, 409 not `placed` |
| `POST /orders/{order}/preparing` | 404, 403, 409 not `accepted` |
| `POST /orders/{order}/ready` | 404, 403, 409 not `preparing` |
| `PATCH /status` | 403 not approved or suspended, 422 |
| `POST /approval-request` | 409 or 422 when the status is not `not_submitted` or `rejected` (exact code: confirm at T-09) |
| `PUT /hours` | 422 invalid ranges |
| `POST /menu-items`, `PATCH` | 422 field errors |
| `POST /reports` | 404 foreign order context, 422 |
| `POST /devices` | 401, 422 |
| `DELETE /devices/{token}` | 401, 404 |

## 3. Localization keys

Every key above exists in the ARB file with an English value. The set is fixed by this table; adding a key needs a line here first.
