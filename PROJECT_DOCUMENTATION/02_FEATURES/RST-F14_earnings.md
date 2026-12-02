# Earnings and statistics: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F14 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/earnings/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-9: daily, weekly and monthly earnings, charts, best-selling and highest-value dishes, net earnings after the 10 percent commission.

## 2. Status: BLOCKED
No Restaurant API route returns earnings or statistics, and the backend defers them until the owner supplies requirements, recipients and periods (D-139). The only money view available is the payout statement list (RST-F10). This feature is not implemented until the owner answers Q-009.

## 3. What the owner needs to decide
Whether earnings and statistics are in v1; the route or routes; the period, the metrics (earnings, order counts, top dishes by quantity and by value), and whether net means after commission.

## 4. When approved
A read-only dashboard fed by cached responses, a Bloc per period, fixtures first; the chart package is chosen then and added to `TECH_STACK.md`.

## 5. Open questions
Q-009.
