# Approval and documents: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F03 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/approval/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Stories R-1 (approval status) and R-3 (submit an approval request). The restaurant sees where it stands and submits itself for approval.

## 2. Actors and rules
The restaurant submits; admins approve, reject or suspend (I-02, T-RULE-01). Submission is allowed only from `not_submitted` or `rejected`. The story says legal documents are on paper, but information and documents are part of approval (D-116, D-118, I-32), so the app has a documents screen (limits: Q-012).

## 3. Screens and flow
A status screen reached from home or the gate screen:
- `not_submitted`: what to complete, and "Submit for approval".
- `pending`: "Waiting for approval", with the submission time.
- `rejected`: the rejection reason and "Submit again".
- `approved`: approved date.
- Suspended: the suspension reason and a note to contact COBRAGO (the contact number source is Q-024).
A documents section (list, upload) is part of the approval flow (I-32).

## 4. Routes used
Rows 7 to 9. Document `type` values and limits are Q-012.

## 5. Domain
Entities `ApprovalStatus`, `RestaurantDocument`. Contract `ApprovalRepository`. Use cases `SubmitForApproval`, `ListDocuments`, `UploadDocument`. Pure function `canSubmit(status)`.

## 6. Presentation
`ApprovalBloc`: `ApprovalRequested`, `SubmitRequested`, `DocumentPicked`; states per status, submitting, failure.

## 7. Offline behavior
Not queued. Read from the cache.

## 8. Errors
A submission in the wrong state is refused by the server; the app refreshes the profile.

## 9. Tests
`canSubmit` for every status; use cases; fixture parse; Bloc states; no control to approve, suspend or reactivate (T-RULE-01); gate screen for not approved or suspended (T-SEC-03).

## 10. Acceptance criteria
- Given status `not_submitted`, when the restaurant submits, then the status shows `pending`.
- Given status `rejected`, when the screen opens, then the reason shows and "Submit again" is offered.
- Given status `approved`, when the screen opens, then no submit action exists.

## 11. Open questions
Q-012, Q-013.
