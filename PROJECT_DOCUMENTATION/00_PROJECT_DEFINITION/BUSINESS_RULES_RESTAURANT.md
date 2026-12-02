# Restaurant app: business rules (extract)

| Property | Value |
| --- | --- |
| ID | RST-BR |
| Version | 0.1 |
| Date | November 27, 2026 |
| Status | DRAFT |

An extract of the backend rules the Restaurant app must respect. The rule number is the backend's (see `SOURCES.md`). The client enforces a rule only to guide the user; the server always decides.

| Rule | What it means for the app |
| --- | --- |
| BR-010 | An OrderRequest becomes an Order only when the restaurant accepts. |
| BR-030 | An order contains items from one restaurant; there is no minimum order. |
| BR-031 | An OrderRequest exists only after a successful payment hold; the restaurant never handles payment. |
| BR-032 | A `placed` request expires after 10 minutes and the hold is released. |
| BR-033 | After acceptance only an admin cancels, after the COO's phone decision. |
| BR-034 | Accepting creates the Order and a DeliveryRequest and captures the payment. |
| BR-035 | Order steps by the restaurant: preparing, ready. Ready moves the delivery request to awaiting assignment and alerts dispatch. |
| BR-038 | No cash for Eats. |
| BR-039 | Restaurants cannot approve or suspend themselves. |
| BR-063 | Commission is 10 percent of the food subtotal, a setting copied onto each order. |
| BR-064 | The restaurant is the seller of food and remits GST on the food subtotal. |
| BR-068 | A rejection voids the hold. |
| BR-076 | Idempotency key on state-changing calls. |
| BR-081 | Restaurant payouts are weekly: food subtotals minus commission, plus or minus adjustments. Status pending, in progress, paid, with a reference. Weeks run Monday 00:00 America/Iqaluit to the next Monday 00:00 (stored as UTC). |
| BR-084 | The restaurant is alerted by repeating FCM push and in-app alert; no SMS fallback. |
| BR-091 | The Restaurant token carries the `restaurant` ability only. |
| BR-094 | Real operations are audit-logged on the server. |
| D-031 | Hours past midnight: `closes_at` earlier than `opens_at` belongs to the row's day. |
| D-055 | Rejection reason is optional free text, max 500 characters. |
| D-171 | Resolved complaints only, no description and no customer contact; report a customer with a reason of 1 to 100 characters. |
| D-029 | The daily limit counts units in non-cancelled orders on the current Iqaluit calendar day, checked at order request creation. |
| D-056 | `logo_path` is on the public disk; no signed URL. |
| D-126 | Accept, reject, preparing and ready return the order resource. Expiry job runs every minute. |
| D-150 | Pause and resume use `PATCH /restaurant/status`; no automatic resume. |
