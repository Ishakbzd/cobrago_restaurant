# Working hours: feature specification

| Property | Value |
| --- | --- |
| ID | RST-F04 |
| Version | 0.1 |
| Date | November 27, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Folder | `lib/features/working_hours/` |
| Related | `../01_ARCHITECTURE/ARCHITECTURE.md`, `../03_API/API_CONTRACT_MAP.md`, `../04_STATE_MACHINES/STATE_MACHINES.md`, `../../DECISIONS.md` |

Anything not supported by an approved source is an OPEN QUESTION. Nothing here invents a business rule.

## 1. Purpose and stories covered
Story R-2, working hours. Ordering is blocked outside them (by the server).

## 2. Actors and rules
Restaurant only. Times are local wall-clock in America/Iqaluit and are never converted (I-07). `closes_at` earlier than `opens_at` crosses midnight and belongs to the row's day (D-031). The whole week is replaced at once.

## 3. Screens and flow
A weekly editor: one row per day, either closed or with an opening and closing time; a clear label when a range crosses midnight ("closes after midnight"). Save sends the full week.

## 4. Routes used
Rows 10 and 11 (APPROVED_SHAPE). Day numbering is Q-014.

## 5. Domain
Entity `WeekHours` (list of `DayHours`). Pure functions `crossesMidnight(day)`, `isValidDay(day)`. Contract `HoursRepository`. Use cases `GetHours`, `ReplaceHours`.

## 6. Presentation
`HoursBloc`: `HoursRequested`, `DayEdited`, `HoursSaveRequested`.

## 7. Offline behavior
Cached read; saving is not queued.

## 8. Errors
422 shows which day is invalid.

## 9. Tests
`crossesMidnight`; no time zone conversion anywhere (T-HOURS-01); full-week request body; Bloc editing; widget for a midnight-crossing range.

## 10. Acceptance criteria
- Given Friday 18:00 to 02:00, when shown, then it reads as crossing midnight and belongs to Friday.
- Given a closed day, when saved, then the day is sent as closed with no times.

## 11. Open questions
Q-014.
