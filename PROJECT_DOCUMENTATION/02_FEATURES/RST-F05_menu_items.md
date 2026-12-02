# Menu items: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F05 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/menu_items/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Stories R-4 (menu items) and R-5 (out of stock in real time).

## 2. Actors and rules
Restaurant only, for its own menu. Prices are integer cents. `category` is free text (I-15). A daily limit and availability decide whether customers can order the item. The daily limit counts units in non-cancelled orders on the current Iqaluit calendar day and starts again at midnight (D-029); the app shows the availability the server reports and never counts. Menu use follows approval (I-01, Q-013).

## 3. Screens and flow
1. **Menu list:** items grouped by category, ordered by `sort_order`; each row shows name, price and an availability switch.
2. **Item form:** name, description, price (entered in dollars), category, daily limit, sort order, picture (Q-007). Delete asks for confirmation.
3. **Quick availability:** one tap on the row switch sets in stock or out of stock; a field sets the daily limit.
Ingredients and discount fields from the stories are not in the API (Q-008).

## 4. Routes used
Rows 12 to 17 (APPROVED_SHAPE).

## 5. Domain
Entity `MenuItem`. Contract `MenuRepository`. Use cases `ListMenuItems`, `GetMenuItem`, `CreateMenuItem`, `UpdateMenuItem`, `DeleteMenuItem`, `SetItemAvailability`. Value object `Money` for `price_cents`.

## 6. Presentation
`MenuBloc` (list, quick availability) and `MenuItemFormBloc` (create, edit, delete).

## 7. Offline behavior
Availability and daily limit are queueable (P-04). Create, edit and delete are not queued. Cached list with an offline marker.

## 8. Errors
422 field errors (name length, negative price). 404 refreshes the list.

## 9. Tests
Dollar entry to cents conversion (12.50 becomes 1250, T-MONEY-01); use cases; fixture parse; repository enqueue for availability; Bloc double tap (T-IDEM-02); widget grouping by category.

## 10. Acceptance criteria
- Given a price typed as 12.50, when saved, then 1250 cents is sent.
- Given an item in stock, when the restaurant switches it off, then it shows out of stock and, offline, shows "waiting to sync".
- Given an item deletion, when the restaurant confirms, then the item leaves the list.

## 11. Open questions
Q-007, Q-008, Q-013.
