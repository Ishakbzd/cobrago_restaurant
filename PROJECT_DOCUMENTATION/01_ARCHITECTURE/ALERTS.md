# Restaurant app: the new-order alert

| Property | Value |
| --- | --- |
| ID | RST-ALERT |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | Story R-6, BR-084, D-067, `ARCHITECTURE.md` sections 6 and 12 |

## 1. Why it matters

A restaurant that misses a new order request lets it expire after 10 minutes; the customer is left waiting and the payment hold is released. The backend alerts the restaurant with a repeating FCM push and an in-app alert, with no SMS fallback (D-067). The backend push `restaurant_order_placed` ("New order" / "A new order is waiting. Open the app to accept or reject it.") repeats until the order is acted on (D-174, I-31). The app must therefore make a new request impossible to overlook and must never fail silently.

## 2. Behavior (proposed, P-02)

- **Trigger:** a request with status `placed` and a future `expires_at` that the restaurant has not answered.
- **Sound:** a loud sound repeats until every `placed` request is answered, has expired, or the restaurant taps "Silence for 30 seconds" (which silences but does not clear the banner; the sound resumes after 30 seconds if a request is still waiting).
- **Banner:** a persistent full-width banner on every screen: "New order, answer within <time left>", with the count of waiting requests and a button to open the board.
- **Never silent:** if the sound cannot play (volume zero, audio focus lost, permission), the banner turns into a high-contrast blinking state and a reminder is shown ("Turn the volume up"). The app checks that the media volume is above a minimum when the first request arrives and says so if it is not (Q-017).
- **Stops:** when the request is accepted, rejected, expired (by `expires_at` from the server) or cancelled by the customer.
- **Screen:** the screen stays awake while the app is in the foreground (P-07).
- **Connection lost:** a persistent "No connection: new orders may be missed" banner with the time of the last successful poll.

## 3. Sources of truth

The alert engine is driven only by the set of waiting requests that `OrderRequestsBloc` provides. A push message only triggers an immediate refresh; the alert never starts from a push payload alone, because the server's list is the truth. If a push arrives and the refresh fails, the engine shows a generic "Check for new orders" banner.

## 4. Where it lives

`core/alert`, protected. The domain exposes a pure `AlertPolicy` (given the waiting requests and the time, what should be playing and showing). The sound player and the wake lock sit behind ports implemented in `core/alert`, so the policy is tested without audio.

## 5. Background and closed app (OPEN, Q-017)

If the tablet app is in the background or closed, only FCM can reach it. Whether the push uses a high-priority channel with a looping sound, and whether the app is expected to run in the foreground at all times (kiosk use), is for the owner to decide. Until then the design assumes the app stays in the foreground during opening hours.

## 6. Tests (named)

| ID | Test |
| --- | --- |
| T-ALERT-01 | One `placed` request starts the sound and banner; answering it stops both |
| T-ALERT-02 | Two requests: the sound continues until both are answered or expired |
| T-ALERT-03 | An expired request (by `expires_at` and a server refresh) stops its part of the alert |
| T-ALERT-04 | "Silence for 30 seconds" silences, keeps the banner, and the sound resumes if a request is still waiting |
| T-ALERT-05 | A failing player turns on the visual fallback and a message |
| T-ALERT-06 | A push without a successful refresh shows the generic banner, not a fake request |
| T-ALERT-07 | Loss of connection shows the banner with the last poll time |
