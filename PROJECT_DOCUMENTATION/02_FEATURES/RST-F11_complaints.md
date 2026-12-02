# Complaint resolutions: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F11 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/complaints/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-11, see the resolution of complaints about the restaurant's orders.

## 2. Actors and rules
Read only. Only resolved complaints about own orders are returned; never the description or customer contact (I-11).

## 3. Screens and flow
A list (order reference, category, resolved date) and a detail with the resolution text.

## 4. Routes used
Rows 36 and 37 (list APPROVED_SHAPE, detail PARTIAL, Q-005).

## 5. Domain
Entity `ResolvedComplaint`. Contract `ComplaintsRepository`. Use cases `ListComplaints`, `GetComplaint`.

## 6. Presentation
`ComplaintsBloc` with pagination.

## 7. Offline behavior
Cached read.

## 8. Errors
Standard map.

## 9. Tests
Use cases; fixture parse of the list item; pagination; no description or contact field exists in the entity.

## 10. Acceptance criteria
- Given resolved complaints, when the list opens, then each shows its order, category and resolved date.

## 11. Open questions
Q-005.
