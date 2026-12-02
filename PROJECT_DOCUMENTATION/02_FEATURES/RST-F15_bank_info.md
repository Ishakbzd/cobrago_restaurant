# Bank information: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F15 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/bank_info/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-10, bank information.

## 2. Status: OUT OF SCOPE (D-189, D-064)
No Restaurant API route reads or writes bank details; payouts are manual transfers marked paid with a reference by finance (D-064). Bank account data is out of scope for v1 (D-189) and payouts are manual transfers recorded by finance (D-064). Nothing is implemented.

## 3. Notes (the decision is made; these stay true if it is ever reopened)
Whether the restaurant enters bank details in the app at all (sensitive data, retention, masking), or finance records them on the admin side. Financial account numbers must never be logged and, if the app ever handles them, never be stored beyond what the API requires.

## 4. Open questions
None: resolved by D-189 (out of scope).
