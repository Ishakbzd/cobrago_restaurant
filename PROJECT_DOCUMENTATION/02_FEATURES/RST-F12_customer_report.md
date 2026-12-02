# Report a customer: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F12 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/customer_report/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-11, report a customer.

## 2. Actors and rules
Restaurant only, from one of its own orders (`context_type` is `order`). Reason 1 to 100 characters, optional description, no fixed reason list (I-12). A restaurant sees only its own reports.

## 3. Screens and flow
From an order detail: "Report customer": reason, optional description, send. A "My reports" list with reason, date and status (`open` or `reviewed`).

## 4. Routes used
Rows 38 and 39 (APPROVED_SHAPE). The customer id comes from the order (Q-021).

## 5. Domain
Entities `CustomerReport`, `ReportStatus`. Contract `ReportRepository`. Use cases `ReportCustomer`, `ListMyReports`.

## 6. Presentation
`ReportFormBloc`, `MyReportsBloc`.

## 7. Offline behavior
Not queued; the list is cached.

## 8. Errors
404 foreign order; 422 reason length.

## 9. Tests
Fixture parse; reason length 1 to 100; use cases; Bloc states.

## 10. Acceptance criteria
- Given an order, when the restaurant sends a reason of 30 characters, then a report appears as open.
- Given a reason of 101 characters, when it sends, then a field error shows and nothing is sent.

## 11. Open questions
Q-021.
