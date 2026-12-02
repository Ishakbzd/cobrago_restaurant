# DECISIONS.md: decisions and open questions (Restaurant app)

| Property | Value |
| --- | --- |
| Version | 0.2 |
| Date | November 29, 2026 |
| Status | DRAFT. Only the owner marks an entry APPROVED. |

How to use: the agent never edits an APPROVED entry. A change is proposed as a new entry. An open question stays OPEN until the owner answers it; the answer is copied here with the date. A question answered by a backend decision is moved to section 4 with the decision number.

## 0. Reconciliation with the backend decisions (November 29, 2026)

The backend file received on November 29 is identical to the earlier `DECISIONS.md` (no new entries), so this pass re-read all of D-001 to D-189 and the backend questions against every open question of this app. Four questions were answered (Q-010, Q-015, Q-016, Q-020, moved to section 4) and ten were narrowed to their remainder (Q-002, Q-003, Q-004, Q-005, Q-007, Q-009, Q-011, Q-012, Q-013, Q-017), and thirteen new inherited decisions (I-24 to I-36) were added. Section 5 lists where the decisions and the files received disagree.

## 1. Inherited decisions (binding, from the backend and product documentation)

Sources are in `PROJECT_DOCUMENTATION/00_PROJECT_DEFINITION/SOURCES.md`.

| ID | Decision | Source |
| --- | --- | --- |
| I-01 | A restaurant signs in through its app, submits its information, and an admin approves it; only then can it use the menu and receive orders. | D-116 |
| I-02 | The restaurant submits itself for approval: `not_submitted` or `rejected` to `pending`. Admins approve or reject and may suspend. The restaurant cannot approve, suspend or reactivate itself. | D-118, BR-039 |
| I-03 | An order request stays `placed` for 10 minutes. Unanswered, it expires and the payment hold is released. | BR-032 |
| I-04 | Accepting creates the Order and captures the payment. Rejecting voids the hold; the rejection reason is optional (max 500 characters). | BR-034, D-041, D-055 |
| I-05 | After acceptance the restaurant moves the order to preparing, then ready. Ready alerts the dispatcher. | BR-035 |
| I-06 | After acceptance, cancellation is by phone, decided by the COO, and done by an admin. | BR-033 |
| I-07 | Opening hours are local wall-clock times in America/Iqaluit. `closes_at` earlier than `opens_at` means the range crosses midnight and belongs to the row's day. Ordering is blocked outside hours. | D-031, API_CONVENTIONS section 8 |
| I-08 | Alerts to the restaurant use FCM push and in-app only, repeating until acted on. No SMS fallback. The app polls over HTTP; no WebSockets. | D-067, BR-084, D-061 |
| I-09 | Offline actions are queued locally and synced with idempotency when the connection returns. | D-062 |
| I-10 | Commission is 10 percent of the food subtotal. Payouts are weekly statements settled by manual transfer with a payment reference. | ADR-011, ADR-006, D-064 |
| I-11 | A restaurant sees only resolved complaints about its own orders, never the description or customer contact. | D-171 |
| I-12 | A restaurant may report a customer from an order: reason 1 to 100 characters, optional description, no fixed reason list. | D-171 |
| I-13 | Ratings are visible only to customers and admins, not to restaurants. | User stories section 11 |
| I-14 | One login per restaurant and one location. No staff accounts, no multiple locations. | User stories sections 2 and 14 |
| I-15 | Menu items have a free-text `category`; there is no category entity. | `restaurant.yaml`, GAP_REPORT |
| I-16 | Restaurant coupons are created by admins in v1. | Story R-12 assumption, open item 11 |
| I-17 | Idempotency-Key on state-changing POST calls, stored per user for 24 hours; same key with another body gives 422 `IDEMPOTENCY_MISMATCH`. | API_CONVENTIONS section 6 |
| I-18 | The token carries the `restaurant` ability only. | BR-091 |
| I-19 | The backend returns English and stable `error_code` values. Envelope: `success`, `message`, `data`, `meta`, `error_code`, `errors`. Money is `{cents, currency}` in responses and integer cents in requests. | API_CONVENTIONS |
| I-20 | The standard rate limit is 60 requests per minute per authenticated user. Polling must stay inside it. | API_CONVENTIONS section 8 |
| I-21 | The Restaurant app is English only (owner, November 27, 2026). | Owner |
| I-22 | The Restaurant app is a fully separate project: nothing is shared with the Customer or Driver apps (owner, November 27, 2026). | Owner |
| I-23 | Stack direction: Dart and Flutter, Bloc, clean architecture, TDD (owner, November 27, 2026). | Owner |
| I-24 | A repeated Idempotency-Key with the same user, method, path and body returns the stored successful response unchanged. A request still running under that key gets 409 `CONFLICT` (a lock of about 60 seconds): wait and retry with the same key. Only 2xx responses are stored, so after a failure the key can be reused. The same key with a different body gives 422 `IDEMPOTENCY_MISMATCH`; a key over 100 characters gives 422 `VALIDATION_ERROR`. The sign-in endpoints do not use it. | D-105, D-024 |
| I-25 | The token lives 30 days with no refresh in v1; a 401 means sign in again. Failed sign-in is throttled to 5 attempts per identifier and IP per minute. A pending-approval, rejected, suspended or deactivated restaurant account may sign in; the protected endpoints refuse it, not the sign-in. The identifier is one field, an email or an E.164 phone. | D-095 |
| I-26 | A daily limit counts the units of that item in non-cancelled orders on the current Iqaluit calendar day, and is checked atomically when the order request is created, after the payment. | D-029 |
| I-27 | `logo_path` is on the public storage disk and needs no signed URL, so a logo displays from a public URL. | D-056 |
| I-28 | Accept, reject, preparing and ready act on `/restaurant/orders/{order}/...` and return the standard success envelope with the order resource. | D-126 |
| I-29 | `expires_at` is the placement time plus 10 minutes on the server clock. An expiry job runs every minute, so a request can still read `placed` for up to about a minute after `expires_at`; the app treats a past `expires_at` as expired for display and the server refuses the answer. | D-126, D-124, BR-032 |
| I-30 | Pause and resume use `PATCH /restaurant/status`. There is no automatic resume (no `resume_at` column). Acceptance is refused while the restaurant is paused, closed, not approved or suspended, including for requests already placed; those requests can then only be rejected or expire. | D-150 (1), D-124 |
| I-31 | The backend sends the restaurant a push and in-app notification `restaurant_order_placed`: "New order" / "A new order is waiting. Open the app to accept or reject it." It repeats until the order is acted on. No SMS fallback. | D-174, D-067, BR-084 |
| I-32 | Information and documents to submit are part of the approval flow: the restaurant submits them, an admin approves, and only then can it use the menu and receive orders. The `restaurant_documents` table is approved. This overrides the story note that approval documents are paper-only and out of scope. | D-116, D-118 |
| I-33 | Bank account data is out of scope. Payouts are manual transfers by a finance admin with a payment reference. | D-189, D-064 |
| I-34 | Restaurant statistics and earnings are deferred: no endpoints and no contracts until the owner supplies the requirements, recipients and periods. | D-139 |
| I-35 | The order label data carries the customer display name read through Identity and nothing else. | D-089, D-126 |
| I-36 | Real provider integrations (FCM, Stripe, Firebase, SMTP) are the owner's final phase; until then the backend runs on fakes, so a push may not reach a real tablet. | D-149, D-150 (9) |

## 2. Proposed client decisions (need owner approval)

| ID | Proposal | Reason |
| --- | --- | --- |
| P-01 | Adopt the package set in `01_ARCHITECTURE/TECH_STACK.md`. | Agents may not add dependencies without approval. |
| P-02 | A local alert engine (`core/alert`) plays a looping sound and shows a persistent banner for every `placed` request until it is answered or expires. | Story R-6: loud, repeating alert with no SMS fallback. |
| P-03 | Accept and reject are never queued offline. | The request can expire, and accepting captures money; a late replay is unsafe. |
| P-04 | Queueable offline: preparing, ready, item availability, pause and resume. Menu edits, hours and profile edits are not queued. | Low-risk single actions queue well; multi-field edits conflict. |
| P-05 | The app sends an Idempotency-Key on every mutating call, including PATCH and PUT. | Uniform handling; a repeat is harmless. |
| P-06 | Slice order: S1 orders and alert, S2 restaurant setup (profile, approval, hours, menu, options), S3 payouts and support. | The backend's first slice is "customer orders, restaurant accepts, driver delivers". |
| P-07 | The screen stays awake while the app is in the foreground. | A tablet on a counter must not sleep while orders can arrive. |

## 3. Open questions

Status OPEN unless stated. "Narrowed" means a backend decision answered part of it; only the remainder is still asked. "Blocks" lists the tasks in `STATUS.md` that cannot finish without the answer.

| ID | Question | Blocks | Source of the gap |
| --- | --- | --- | --- |
| Q-001 | Which tablets and OS (Android, iOS, both), minimum versions, orientation, and is a kiosk or always-on mode wanted? | T-00, T-03 | No document says. |
| Q-002 | Polling interval for `GET /order-requests?status=placed` and for the open order list. Proposal: 5 seconds in the foreground (12 requests per minute) within the 60 per minute limit. The backend's own dispatch board polls every 15 seconds (D-185), a precedent for the slower lists. A new-order push also triggers a refresh. Narrowed. | T-05 | ADR-016 chose polling without an interval. |
| Q-003 | D-116 says a restaurant signs in through its app, submits information and documents, and an admin approves it. Sign-in exists. Sign-up, email and phone confirmation and recovery still have no routes. Are restaurant accounts created by an admin? Narrowed. | T-02 | Story R-1 vs route table |
| Q-004 | Accept and reject take `{order}` and act on an OrderRequest; preparing and ready act on an Order. D-126 says all four return the order resource. Is the Order id the same as the OrderRequest id, and what id does the app use after accept? Narrowed. | T-05, T-06 | `restaurant.yaml` |
| Q-005 | Response shapes are not defined for the order-requests list, orders list, order detail with label data, status update, payout statements (list and detail), the complaint detail, and the order resource returned by accept, reject, preparing and ready (`data` is unspecified). D-126 and D-150 say the paths were approved into `restaurant.yaml`; please approve one DTO per route. | T-05, T-06, T-07, T-13, T-14 | `restaurant.yaml` |
| Q-006 | `/auth/login` returns the customer `AccountResource` (type `customer`) for the restaurant too. What is the restaurant account shape? | T-02 | `restaurant.yaml`, `customer.yaml` |
| Q-007 | Logos display from a public URL (I-27). Still open: how are logos and menu pictures uploaded (no route), and what does a menu item `image_path` point to? Narrowed. | T-09, T-11 | Stories R-2, R-4 |
| Q-008 | Stories R-2 and R-4 need fields the API does not have: username, restaurant type, ingredients, discount flag and discount price. Are they in v1? | T-09, T-11 | `RestaurantResource`, `MenuItemInput` |
| Q-009 | D-139 defers restaurant statistics until the owner supplies requirements, recipients and periods (I-34). Please supply them, or confirm earnings and statistics are out of v1 (R-9). Narrowed. | T-18 | No route |
| Q-011 | Label printing (R-8): the label carries the customer display name only (I-35). Which printer and connection (Bluetooth, network, system print), paper size, and which other fields (order reference, lines, time)? Narrowed. | T-16 | Order detail returns label data, content unspecified |
| Q-012 | Approval documents are part of v1 (I-32), so the app shows a documents screen. Still open: the allowed `type` values, file types and size limits, and the multipart field names. Narrowed. | T-09 | Section 14 of the stories vs `restaurant.yaml` |
| Q-013 | After approval the restaurant can use the menu and receive orders (I-32). Which screens are available before approval (proposal: profile, hours, documents and the approval request) and while suspended? Narrowed. | T-09, T-10, T-11 | D-116, D-118 |
| Q-014 | Hours: is `day_of_week` 0 Sunday or 0 Monday? May a day have several ranges? How are overlapping ranges refused? | T-10 | `RestaurantHourResource` |
| Q-017 | Alert sound and behavior: the backend push copy is defined and repeats until acted on (I-31). Still open: the sound asset, volume policy when the tablet is muted, behavior when the app is in the background or closed (FCM channel), and whether a vibration or flash is wanted. Narrowed. | T-04 | Story R-6 |
| Q-018 | The default preparation time (30 to 40 minutes) is not in any route. Does the restaurant set it? | T-06 | Section 4.2 of the stories |
| Q-019 | If payment capture fails on accept (`PAYMENT_DECLINED`), does the request stay `placed`? What should the restaurant see? | T-05 | `AcceptOrder.md` |
| Q-021 | The restaurant needs the customer id to report a customer. Will the order DTO carry it? | T-14 | `POST /reports` |
| Q-022 | Crash reporting and analytics provider, if any. | T-17 | ADR-022 |
| Q-023 | Queued steps (preparing, ready) are stamped when the server receives them, not when pressed. Can the backend accept a client time? | T-08 | OFFLINE_AND_SYNC section 11 |
| Q-024 | When there is no connection for an incoming order, who should the restaurant call, and is that number shown in the app? | T-05 | Section 3.5 of the stories |
| Q-025 | No design inputs exist. Please decide: brand colors (a seed color or palette), dark theme in v1, dynamic color (proposed off), Material 3 Expressive (proposed off), the icon set. Until answered the app uses a neutral Material 3 theme. | T-03 and every screen | `DESIGN_SYSTEM.md` |

## 4. Resolved questions (answered by backend decisions)

| ID | Answer | Backend decision | Effect on this project |
| --- | --- | --- | --- |
| Q-010 | Out of scope for v1. Bank account data is not built; payouts are manual transfers recorded by finance. | D-189, D-064 | RST-F15 closed as out of scope; T-19 removed from the plan. |
| Q-015 | A daily limit counts units of the item in non-cancelled orders on the current Iqaluit calendar day, checked atomically at order request creation after payment. It starts again at Iqaluit midnight. | D-029 | RST-F05. The app shows the availability the server reports; it never counts. |
| Q-016 | Pause and resume use `PATCH /restaurant/status`; no automatic resume; acceptance is refused while paused, so placed requests can only be rejected or expire. | D-150 (1), D-124 | RST-F09, `STATE_MACHINES.md` section 4. |
| Q-020 | A repeat with the same key and body returns the stored success response; a request still running under the key returns 409 `CONFLICT` (retry the same key); a failure releases the key; a different body gives 422 `IDEMPOTENCY_MISMATCH`. | D-105, D-024 | `OFFLINE_AND_SYNC.md` section 6, `ERROR_MAP.md`, RST-F07. |

## 5. Findings: decisions versus the files received

| ID | Finding | Action |
| --- | --- | --- |
| F-1 | D-126 says accept, reject, preparing and ready return the order resource; the contract map had them as a bare success envelope. | Contract map rows 27, 28, 31 and 32 are now PARTIAL (13 PARTIAL, 28 APPROVED_SHAPE). |
| F-2 | The stories (R-3, section 14) say approval documents are paper-only and document upload is out of scope. D-116 and D-118 make documents part of approval, and the document routes exist. | RST-F03 includes the documents screen (Q-012 for limits). |
| F-3 | The stories (R-10) ask for bank information. D-189 puts bank accounts out of scope. | RST-F15 is out of scope. |
| F-4 | `DECISIONS_1.md` is byte-for-byte identical to the earlier `DECISIONS.md` (D-001 to D-189, no decision newer than November 26, 2026). | None. This pass reviewed all of it against every open question. |
| F-5 | The backend decision text calls the place-order route `POST /orders` (D-124); this is the Customer API and does not affect the Restaurant app, but shows that the decision text and the live route table differ in places. | Always follow the live route table for paths. |
| F-6 | The expiry job runs every minute (D-126), so the server can still show `placed` for up to about a minute after `expires_at`. | The alert and the board treat a past `expires_at` as expired (I-29); the server refuses the answer. |
