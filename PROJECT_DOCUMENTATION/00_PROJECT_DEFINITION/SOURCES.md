# Restaurant app: source documents

| Property | Value |
| --- | --- |
| ID | RST-SOURCES |
| Version | 0.1 |
| Date | November 27, 2026 |
| Status | DRAFT |

This project is self-contained. Its documents quote what they need from the sources below, with the rule or decision number. The sources are owned elsewhere and are read-only for this project. If a source changes, update the affected files here through a decision entry.

| Source | Snapshot | Used for |
| --- | --- | --- |
| COBRAGO User Story Document v1 (Restaurant stories R-1 to R-12, sections 3, 4.2, 6, 10, 11, 12) | v1 | Scope, screens, restaurant behavior |
| COBRAGO Software Design Document (backend) | v1.0, November 11, 2026 | Architecture context, API boundaries |
| Backend documentation set: `BUSINESS_RULES`, `ACTORS`, `API_CONVENTIONS`, ADRs (016, 017, 020, 021), `_common.yaml`, `restaurant.yaml`, and module and component specs for Restaurants, Orders, Settlements, Support, Notifications | Files dated up to November 25, 2026 | Rules, contracts, state machines |
| Backend `DECISIONS.md` and `STATUS.md` | Up to November 27, 2026 | Decision numbers (D-xxx) cited in this project |
| Restaurant app route table (41 routes, generated November 27, 2026 from `route:list`) | November 27, 2026 | The route list and which routes lack an approved OpenAPI shape |
| Pre-Code Phases guide (internal) | Current | Documentation approach |

Rule on conflicts: the live route table says what exists; the approved OpenAPI and approved Level 3 specs say what a route accepts and returns; where they disagree, record the conflict in `DECISIONS.md` and do not choose.
