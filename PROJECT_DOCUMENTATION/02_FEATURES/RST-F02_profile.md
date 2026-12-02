# Restaurant profile: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F02 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/profile/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-2 (profile). The restaurant sees and edits its details.

## 2. Actors and rules
Restaurant only, for its own profile. Which edits are allowed depends on approval state, enforced by the server (Q-013). The restaurant cannot change its approval status.

## 3. Screens and flow
A profile page: name, description, phone, email, building number, street, optional map coordinates, logo (display only until Q-007), and read-only approval and pause state. An edit form with Save. Building number is the main address reference.

## 4. Routes used
Rows 5 and 6 (APPROVED_SHAPE). Editable fields and limits are in the contract map.

## 5. Domain
Entity `RestaurantProfile` (including `approvalStatus`, `isPaused`, suspension fields). Contract `ProfileRepository`. Use cases `GetProfile`, `UpdateProfile`. The profile entity is the source for the gate screen and for `store_status` and `approval`.

## 6. Presentation
`ProfileBloc`: `ProfileRequested`, `ProfileEdited`, `ProfileSaveRequested`; states loading, loaded (cached marker), editing, saving, failure.

## 7. Offline behavior
Reads come from the cache with an offline marker. Edits are not queued (P-04): saving offline shows the offline message.

## 8. Errors
422 shows field errors; 403 refreshes the profile and may show the gate screen.

## 9. Tests
Use cases; fixture parse of `RestaurantResource`; repository caching; Bloc editing and failure; widget field limits (name 150, phone 20, street 150).

## 10. Acceptance criteria
- Given a profile, when the restaurant changes the phone and saves, then the new value shows.
- Given no connection, when the restaurant saves, then nothing is sent and the message says so.

## 11. Open questions
Q-007, Q-008, Q-013.
