# Orders: fulfilment, label and history: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F08 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/orders/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Stories R-7 (preparing, ready) and R-8 (print order label, order history).

## 2. Actors and rules
Restaurant only, for its own orders. Steps in order: preparing, then ready (I-05); ready alerts the dispatcher on the server. No cancel control for an accepted order (I-06, T-RULE-04). The label uses the order's label data, which carries the customer's display name only.

## 3. Screens and flow
1. **Active orders:** accepted, preparing and ready orders with one primary button for the legal next step ("Start preparing", then "Ready").
2. **Order detail:** lines, options, notes, customer note, status times, "Print label", "Report customer" (RST-F12).
3. **History:** past orders with status filter and pagination; read only.
Ordering cutoffs and preparation times are not in the API (Q-018).

## 4. Routes used
Rows 29 to 32. List and detail shapes are PARTIAL (Q-005); preparing and ready are APPROVED_SHAPE with an Idempotency-Key.

## 5. Domain
Entities `Order`, `OrderStatus`, `LabelData`. Pure function `nextLegalStep(OrderStatus)`. Contract `OrdersRepository`. Use cases `ListOrders`, `GetOrder`, `MarkPreparing`, `MarkReady`, `BuildLabel` (turns label data into a printable model).

## 6. Presentation
`ActiveOrdersBloc`, `OrderDetailBloc`, `OrderHistoryBloc`; printing behind a `LabelPrinter` port (Q-011).

## 7. Offline behavior
Preparing and ready are queueable: the screen shows the next step with "waiting to sync" and offers the following legal step from the overlay. Detail is cached while the order is active; history is not cached.

## 8. Errors
409 refreshes and shows "The order has changed"; 403 or 404 refresh the list.

## 9. Tests
`nextLegalStep`; use cases; fixture parse (after Q-005); repository enqueue and key reuse; Bloc overlay and double tap; widget shows exactly one primary step button (T-RULE-03) and no cancel (T-RULE-04); label model from sample label data.

## 10. Acceptance criteria
- Given an accepted order, when the restaurant taps "Start preparing", then it shows preparing and the next button is "Ready".
- Given a preparing order with no connection, when the restaurant taps "Ready", then it shows "waiting to sync" and syncs on reconnect.
- Given any order, when the detail is open, then no cancel control exists.

## 11. Open questions
Q-004, Q-005, Q-011, Q-018, Q-023.
