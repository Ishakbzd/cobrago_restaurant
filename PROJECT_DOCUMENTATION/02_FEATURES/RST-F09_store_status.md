# Pause and resume: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F09 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/store_status/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-8, pause new orders.

## 2. Actors and rules
Restaurant only. The restaurant sets `accepting_orders` with an optional reason (max 500). A paused restaurant receives no new requests. There is no automatic resume (I-30). Requests already placed cannot be accepted while paused; they can be rejected or they expire.

## 3. Screens and flow
A clear switch on the order board: "Accepting orders" or "Paused", with an optional reason field when pausing. The paused state shows a persistent banner so it is never forgotten.

## 4. Routes used
Row 33 (PARTIAL: the response shape is unspecified, Q-005). Profile `is_paused` mirrors it.

## 5. Domain
Entity `StoreStatus`. Contract `StoreStatusRepository`. Use case `SetAcceptingOrders`.

## 6. Presentation
`StoreStatusBloc`: `StatusRequested`, `AcceptingToggled(reason)`; droppable.

## 7. Offline behavior
Queueable (P-04). The banner shows "waiting to sync".

## 8. Errors
403 refreshes the profile; 422 shows the reason length error.

## 9. Tests
Use case; request body; queue on network failure with key reuse; Bloc double tap; banner appears when paused.

## 10. Acceptance criteria
- Given an accepting restaurant, when it pauses, then the banner shows and the server state follows.
- Given no connection, when it pauses, then the action is queued and visible as waiting.

## 11. Open questions
Q-005.
