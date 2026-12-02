# Sign-in and session: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F01 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/auth_session/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-1 (log in and out). Sign-up, email and phone confirmation and account recovery have no routes in the Restaurant API (Q-003), so they are not part of this feature until the owner answers.

## 2. Actors and rules
Restaurant only. One login per restaurant (I-14). The token carries the `restaurant` ability only (I-18). A restaurant signs in, then submits its information for approval (I-01).

## 3. Screens and flow
1. **Sign-in:** identifier, password, one primary button; field errors; throttling shown calmly.
2. **Sessions (settings):** device sessions with name, created and last used; "Sign out this device" and "Sign out everywhere", each confirmed.
3. **Session expired:** returns to sign-in with a short explanation; unsent actions are kept (T-SEC-02).
4. After sign-in the router sends the restaurant to the order board, or to the gate screen when not approved or suspended (RST-F03).

## 4. Routes used
Rows 1 to 4 of the contract map. `device_name` is optional.

## 5. Domain
Entities `AuthState`, `DeviceSession`. Contract `AuthRepository`. Use cases `SignIn`, `SignOut`, `SignOutEverywhere`, `ListSessions`, `RestoreSession`, `ObserveAuthState`. The token never enters the domain.

## 6. Presentation
`AuthBloc` (`AppStarted`, `SignInSubmitted`, `SignOutRequested`, `SignOutEverywhereRequested`, `SessionExpiredSignalled`) and `SessionsBloc`.

## 7. Offline behavior
Sign-in needs a connection. Sign-out always succeeds locally; server revocation is retried once on reconnect. The confirmation warns about unsent actions.

## 8. Errors
422 field errors; 401 on sign-in shows "Check your sign-in details" without saying which part; 429 try-again; network offline message. Elsewhere a 401 means session expired.

## 9. Tests (TDD order)
Use cases with a fake repository; sign-in fixture parse (token read, `account` ignored until Q-006); repository maps 401, 422, 429; token store contract test; `AuthBloc` sequences; no token in logs (T-SEC-01); expiry keeps the outbox (T-SEC-02).

## 10. Acceptance criteria
- Given valid details, when the restaurant signs in, then the token is stored securely and the order board or gate screen shows.
- Given an expired session with unsent actions, when the same restaurant signs in again, then the actions are still queued.
- Given sign-out with no connection, when confirmed, then the local session is cleared at once.

## 11. Open questions
Q-003, Q-006.
