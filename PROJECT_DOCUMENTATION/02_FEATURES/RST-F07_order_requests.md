# Order requests and the alert: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F07 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/order_requests/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Stories R-6 (new orders with a loud, repeating alert) and R-7 (accept within 10 minutes or reject).

## 2. Actors and rules
Restaurant only. A request is `placed` for 10 minutes (I-03). Accepting creates the order and captures payment; rejecting voids the hold, with an optional reason up to 500 characters (I-04). Accept needs the restaurant to be approved, not suspended, not paused and open (server-enforced). The app never expires or cancels a request. An expiry job on the server runs every minute, so a request can read `placed` for up to about a minute after `expires_at`: the app treats a past `expires_at` as expired for display and the server refuses the answer (I-29).

## 3. Screens and flow
1. **Order board (home):** waiting requests first, each with a countdown to `expires_at`, the lines with options and notes, the customer note, totals and the delivery address reference. Below, a short list of active orders (RST-F08).
2. **Answer:** large "Accept" and "Reject". Reject opens an optional reason field. After accept the card moves to the active orders.
3. **Alert:** the banner and sound from `ALERTS.md` follow the waiting set on every screen.
4. **Expired or cancelled:** the card shows "Expired" or "Cancelled by the customer" and drops from the waiting set on the next refresh.

## 4. Routes used
Rows 26, 27 and 28. The list item shape is PARTIAL (Q-005); accept and reject are APPROVED_SHAPE. The `{order}` id meaning is Q-004. Accept and reject need an Idempotency-Key.

## 5. Domain
Entities `OrderRequest`, `OrderRequestLine`, `RequestStatus`. Pure functions `timeLeft(request, now)`, `canAnswer(request, now)`. Contract `OrderRequestsRepository`. Use cases `ListOrderRequests`, `AcceptOrderRequest`, `RejectOrderRequest`, `WatchWaitingRequests` (polling stream). The waiting set feeds `core/alert`.

## 6. Presentation
`OrderRequestsBloc`: `BoardStarted`, `PollTicked`, `AcceptRequested(id)`, `RejectRequested(id, reason)`, `BoardStopped`. States: loading, board (waiting, activeSummary), answering(id), failure, offline(lastPoll).

## 7. Offline behavior
Not queued (P-03). With no connection the board shows the last data and the offline banner; the alert continues. See `OFFLINE_AND_SYNC.md` section 10.

## 8. Errors
409 refreshes the request and shows expired or changed; 402 shows the payment message and refreshes (Q-019); 422 restaurant unavailable shows why accepting is impossible; network keeps the alert ringing.

## 9. Tests (TDD order)
`timeLeft` and `canAnswer`; use cases; fixture parse (after Q-005); repository sends a fresh key per answer and reuses it on retry (T-IDEM-01); Bloc: double tap drops (T-IDEM-02), polling pauses offline and resumes, expired requests leave the set; widget: no accept on expired (T-RULE-02); alert tests T-ALERT-01 to 07 through the board.

## 10. Acceptance criteria
- Given a new placed request, when the poll returns it, then the board shows it, the alert starts, and a countdown runs.
- Given a placed request, when the restaurant accepts, then the card moves to active orders and the alert stops if no other request waits.
- Given a request past `expires_at`, when the board refreshes, then Accept and Reject are not offered.
- Given no connection, when a request is waiting, then the alert keeps ringing and the offline banner shows.

## 11. Open questions
Q-002, Q-004, Q-005, Q-017, Q-019, Q-024.
