# Restaurant app: API contract map

| Property | Value |
| --- | --- |
| ID | RST-API |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `ERROR_MAP.md`, `../../DECISIONS.md`, `../00_PROJECT_DEFINITION/SOURCES.md` |

Base URL: `/api/v1/restaurant`. Authentication: bearer token with the `restaurant` ability on every route except `POST /auth/login`. Envelope: inherited decision I-17 to I-19.

## 1. Shape status

| Status | Meaning | What the app may implement |
| --- | --- | --- |
| APPROVED_SHAPE | Request and response are defined in the approved OpenAPI | Everything: model, data source, repository |
| PARTIAL | The request is defined but the response `data` is an unspecified object, or it reuses a wrong schema | The request side and use case; the response model waits for the owner (Q-005, Q-006) |
| PENDING_SHAPE | No approved shape | Domain, use case and Bloc against a fake repository only |

All 41 routes exist in the OpenAPI. 28 are APPROVED_SHAPE, 13 are PARTIAL, none is PENDING_SHAPE. Schemas labelled DRAFT in the OpenAPI (profile, documents) are used as written but flagged in the owner review.

## 2. Routes

| # | Method and path | Feature | Use case (proposed) | Request | Response | Key | Queued offline | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `POST /auth/login` | F01 | `SignIn` | `identifier`, `password`, `device_name` (optional) | `token`, `account` (reuses the customer schema: Q-006) | n/a | No | PARTIAL |
| 2 | `GET /auth/sessions` | F01 | `ListSessions` | none | Array of sessions (abilities enum lists only `customer`: Q-006) | n/a | No | PARTIAL |
| 3 | `DELETE /auth/sessions` | F01 | `SignOutEverywhere` | none | Success envelope | n/a | No | APPROVED_SHAPE |
| 4 | `DELETE /auth/sessions/current` | F01 | `SignOut` | none | Success envelope | n/a | No | APPROVED_SHAPE |
| 5 | `GET /profile` | F02 | `GetProfile` | none | `RestaurantResource`: `id`, `name`, `description`, `phone`, `email`, `building_number`, `street`, `latitude`, `longitude`, `logo_path`, `approval_status`, `approval_submitted_at`, `approved_at`, `rejection_reason`, `suspended_at`, `suspension_reason`, `is_paused`, `paused_at` (schema is labelled DRAFT in the OpenAPI) | n/a | Cached read | APPROVED_SHAPE |
| 6 | `PATCH /profile` | F02 | `UpdateProfile` | Any of: `name` (max 150), `description`, `phone` (max 20), `email`, `building_number` (max 20), `street` (max 150), `latitude`, `longitude` | `RestaurantResource` | Sent (P-05) | No | APPROVED_SHAPE |
| 7 | `POST /approval-request` | F03 | `SubmitForApproval` | none (allowed when `not_submitted` or `rejected`) | `RestaurantResource` with status `pending` | Sent | No | APPROVED_SHAPE |
| 8 | `GET /documents` | F03 | `ListDocuments` | none | Array: `id`, `restaurant_id`, `type`, `original_name`, `mime_type`, `size_bytes`, `status`, `rejection_reason`, `created_at` | n/a | Cached read | APPROVED_SHAPE |
| 9 | `POST /documents` | F03 | `UploadDocument` | multipart: `type`, `file` (Q-012) | 201, one document (as above) | Sent | No | APPROVED_SHAPE |
| 10 | `GET /hours` | F04 | `GetHours` | none | Array: `id`, `day_of_week` (0 to 6), `opens_at`, `closes_at` (HH:MM:SS), `is_closed` | n/a | Cached read | APPROVED_SHAPE |
| 11 | `PUT /hours` | F04 | `ReplaceHours` | `hours`: array of `day_of_week`, `is_closed`, `opens_at`, `closes_at` (replaces the whole week) | Array of hours | Sent | No | APPROVED_SHAPE |
| 12 | `GET /menu-items` | F05 | `ListMenuItems` | none | Array of `MenuItemResource`: `id`, `restaurant_id`, `category`, `name`, `description`, `price_cents`, `image_path`, `is_available`, `daily_limit`, `sort_order` | n/a | Cached read | APPROVED_SHAPE |
| 13 | `POST /menu-items` | F05 | `CreateMenuItem` | `name` (max 150), `price_cents` (integer, 0 or more); optional `category` (max 80), `description`, `image_path`, `is_available`, `daily_limit`, `sort_order` | 201, menu item | Sent | No | APPROVED_SHAPE |
| 14 | `GET /menu-items/{menuItem}` | F05 | `GetMenuItem` | none | Menu item | n/a | Cached read | APPROVED_SHAPE |
| 15 | `PATCH /menu-items/{menuItem}` | F05 | `UpdateMenuItem` | Same fields as create | Menu item | Sent | No | APPROVED_SHAPE |
| 16 | `DELETE /menu-items/{menuItem}` | F05 | `DeleteMenuItem` | none | Success envelope | Sent | No | APPROVED_SHAPE |
| 17 | `PATCH /menu-items/{menuItem}/availability` | F05 | `SetItemAvailability` | `is_available`, `daily_limit` | Menu item | Sent | Yes | APPROVED_SHAPE |
| 18 | `GET /menu-items/{menuItem}/option-groups` | F06 | `ListOptionGroups` | none | Array: `id`, `menu_item_id`, `name`, `is_required`, `min_select`, `max_select`, `sort_order` | n/a | Cached read | APPROVED_SHAPE |
| 19 | `POST /menu-items/{menuItem}/option-groups` | F06 | `CreateOptionGroup` | `name` (max 100); optional `is_required`, `min_select`, `max_select`, `sort_order` | 201, option group | Sent | No | APPROVED_SHAPE |
| 20 | `PATCH /option-groups/{optionGroup}` | F06 | `UpdateOptionGroup` | Same fields | Option group | Sent | No | APPROVED_SHAPE |
| 21 | `DELETE /option-groups/{optionGroup}` | F06 | `DeleteOptionGroup` | none | Success envelope | Sent | No | APPROVED_SHAPE |
| 22 | `GET /option-groups/{optionGroup}/options` | F06 | `ListOptions` | none | Array: `id`, `option_group_id`, `name`, `price_delta_cents`, `is_available`, `sort_order` | n/a | Cached read | APPROVED_SHAPE |
| 23 | `POST /option-groups/{optionGroup}/options` | F06 | `CreateOption` | `name` (max 100); optional `price_delta_cents` (integer, may be 0), `is_available`, `sort_order` | 201, option | Sent | No | APPROVED_SHAPE |
| 24 | `PATCH /options/{option}` | F06 | `UpdateOption` | Same fields | Option | Sent | No | APPROVED_SHAPE |
| 25 | `DELETE /options/{option}` | F06 | `DeleteOption` | none | Success envelope | Sent | No | APPROVED_SHAPE |
| 26 | `GET /order-requests` | F07 | `ListOrderRequests` | query `status`, `page`, `per_page` | Array of order requests, item shape unspecified (Q-005); `meta` | n/a | Cached read | PARTIAL |
| 27 | `POST /orders/{order}/accept` | F07 | `AcceptOrderRequest` | none (`{order}` is the OrderRequest id, Q-004) | Order resource, fields unspecified (D-126, Q-005) | Required | No (P-03) | PARTIAL |
| 28 | `POST /orders/{order}/reject` | F07 | `RejectOrderRequest` | `rejection_reason` (optional, max 500) | Order resource, fields unspecified (D-126, Q-005) | Required | No (P-03) | PARTIAL |
| 29 | `GET /orders` | F08 | `ListOrders` | query `status`, `page`, `per_page` | Array of orders, item shape unspecified (Q-005); `meta` | n/a | Active list cached | PARTIAL |
| 30 | `GET /orders/{order}` | F08 | `GetOrder` | none | Order with label data (customer display name), shape unspecified (Q-005) | n/a | Cached while active | PARTIAL |
| 31 | `POST /orders/{order}/preparing` | F08 | `MarkPreparing` | none | Order resource, fields unspecified (D-126, Q-005) | Required | Yes | PARTIAL |
| 32 | `POST /orders/{order}/ready` | F08 | `MarkReady` | none | Order resource, fields unspecified (D-126, Q-005) | Required | Yes | PARTIAL |
| 33 | `PATCH /status` | F09 | `SetAcceptingOrders` | `accepting_orders` (required boolean), `reason` (optional, max 500) | Object, unspecified (Q-005) | Sent | Yes | PARTIAL |
| 34 | `GET /payout-statements` | F10 | `ListPayoutStatements` | `page`, `per_page` | Array, item shape unspecified (Q-005); `meta` | n/a | Cached read | PARTIAL |
| 35 | `GET /payout-statements/{statement}` | F10 | `GetPayoutStatement` | none | Statement with commission lines, shape unspecified (Q-005) | n/a | Cached read | PARTIAL |
| 36 | `GET /complaints` | F11 | `ListComplaints` | `page`, `per_page` | Array: `id`, `order_id`, `category`, `status` (`resolved`), `resolution`, `resolved_at`; `meta` | n/a | Cached read | APPROVED_SHAPE |
| 37 | `GET /complaints/{complaint}` | F11 | `GetComplaint` | none | "Restricted restaurant complaint resource", unspecified (Q-005) | n/a | Cached read | PARTIAL |
| 38 | `GET /reports` | F12 | `ListMyReports` | `page`, `per_page` | Array of reports: `id`, `customer_id`, `context_type`, `context_id`, `reason`, `description`, `status`; `meta` | n/a | Cached read | APPROVED_SHAPE |
| 39 | `POST /reports` | F12 | `ReportCustomer` | `customer_id`, `context_type` (`order`), `context_id`, `reason` (1 to 100), `description` (optional) | 201, report | Sent | No | APPROVED_SHAPE |
| 40 | `POST /devices` | F13 | `RegisterDevice` | `platform` (`ios` or `android`), `token` | 201, success envelope | n/a | Own retry | APPROVED_SHAPE |
| 41 | `DELETE /devices/{token}` | F13 | `RevokeDevice` | path `token` | Success envelope | n/a | Own retry | APPROVED_SHAPE |

Counts: APPROVED_SHAPE 28, PARTIAL 13.

## 3. Server rules the app mirrors (display only)

| Topic | Rule |
| --- | --- |
| Order request | `placed` to `accepted`, `rejected`, `expired` (10 minutes) or `cancelled` (by the customer). Accept needs: restaurant approved, not suspended, not paused, open now, request not expired. |
| Order | `accepted` to `preparing` to `ready` (then `completed` by delivery). |
| Approval | Submit only from `not_submitted` or `rejected`. |
| Hours | `closes_at` earlier than `opens_at` crosses midnight and belongs to the row's day. |

Diagrams: `../04_STATE_MACHINES/STATE_MACHINES.md`.

## 4. Fields the screens need from PARTIAL responses (a request to the owner, not a contract)

| Screen | Needed |
| --- | --- |
| Order request card | Request id, status, `expires_at`, lines (name, quantity, selected options, line note), customer note, subtotal and total, delivery address building number, customer display name, customer id (for reporting) |
| Order detail and label | Order id, status and timestamps, lines with options and notes, customer note, customer display name, order reference for the driver, totals, label data |
| Payout statement | Week start and end, status (pending, in progress, paid), payment reference, gross food subtotal, commission, adjustments, net amount, commission lines per order |
| Store status | `accepting_orders`, `is_paused`, `paused_at`, reason |
| Complaint detail | Order reference, category, resolution, resolved at |

## 5. Rules for changing an entry

A route entry changes only through an approved decision. When a shape is approved, update this file first, add the fixture, then follow the TDD order.
