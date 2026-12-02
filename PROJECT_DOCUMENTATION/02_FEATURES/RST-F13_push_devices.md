# Push device registration: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F13 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/push_devices/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Cross-cutting. The tablet registers its FCM token so the backend can alert it for new orders (BR-084).

## 2. Actors and rules
Restaurant, signed in. Platform `ios` or `android`. FCM may run on fake credentials in the backend until the real provider phase.

## 3. Screens and flow
No dedicated screen. A settings row shows whether notifications are allowed. A push for a new order triggers an immediate refresh of the board; the alert follows the refreshed list, never the push payload alone (`ALERTS.md` section 3).

## 4. Routes used
Rows 40 and 41 (APPROVED_SHAPE).

## 5. Domain
Contract `DeviceRepository`; use cases `RegisterDevice`, `RevokeDevice`; port `PushTokenProvider`.

## 6. Presentation
A small service listens to token refresh, sign-in and sign-out signals; a push message handler calls the board refresh.

## 7. Offline behavior
Registration retries on reconnect; revocation on sign-out is best effort.

## 8. Errors
Logged, not shown.

## 9. Tests
Use cases; request bodies; token refresh registers once; sign-out revokes but never blocks; a push triggers one refresh and no alert by itself.

## 10. Acceptance criteria
- Given a signed-in restaurant with a token, when the app starts, then the token is registered once.
- Given a push, when it arrives, then the board refreshes.

## 11. Open questions
Q-017.
