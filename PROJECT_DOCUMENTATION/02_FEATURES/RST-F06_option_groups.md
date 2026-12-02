# Option groups and options: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F06 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/option_groups/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-4, option groups (required and optional, with price changes).

## 2. Actors and rules
Restaurant only. A group belongs to one menu item; `min_select` and `max_select` limit customer choices; an option has a price delta in cents (may be 0) and its own availability.

## 3. Screens and flow
From an item: list its groups; add or edit a group (name, required, min, max, order); open a group to list and edit its options (name, price change, availability, order); delete with confirmation.

## 4. Routes used
Rows 18 to 25 (APPROVED_SHAPE).

## 5. Domain
Entities `OptionGroup`, `Option`. Contract `OptionsRepository`. Use cases for list, create, update and delete of groups and of options. Pure function `isValidSelectionRange(min, max, isRequired)`.

## 6. Presentation
`OptionGroupsBloc` and `OptionsBloc`.

## 7. Offline behavior
Not queued; cached reads.

## 8. Errors
422 field errors; 404 refreshes.

## 9. Tests
`isValidSelectionRange`; money entry for deltas, including negative or zero (as the API allows); use cases; fixture parse; Bloc states; widget for required groups.

## 10. Acceptance criteria
- Given a required group with min 1 and max 1, when saved, then it appears marked required.
- Given an option with a +1.50 change, when saved, then 150 cents is sent.

## 11. Open questions
None beyond Q-013. Whether an option price delta may be negative is not stated: the form allows what the API accepts and shows the server's error.
