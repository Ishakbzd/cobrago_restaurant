# Restaurant app: design system and UI rules

| Property | Value |
| --- | --- |
| ID | RST-DESIGN |
| Version | 0.1 |
| Date | November 29, 2026 |
| Owner | Tech Lead |
| Status | DRAFT |
| Related | `ARCHITECTURE.md`, `TDD_STRATEGY.md`, `TECH_STACK.md`, `../../.agents/skills/THIRD_PARTY.md`, `../../DECISIONS.md` (Q-025) |

Anything not supported by an approved source is OPEN or PROPOSED. No design inputs (wireframes, brand colors, a design system) exist yet; this document fixes the rules, not the look.

## 1. Purpose and sources

The UI follows Google's Material Design 3, applied through the vendored skill `material-design-3-ui` (see `.agents/skills/THIRD_PARTY.md`). The skill is advisory: this document, `AGENTS.md` and the approved specs win over it, and the official Material 3 guidance at m3.material.io wins over both when they disagree. The skill speaks of Android, Compose and `dp`; this document maps it to Flutter.

## 2. Mapping to Flutter

| Material 3 idea | In this app |
| --- | --- |
| Semantic color roles | `ThemeData.colorScheme` roles (`primary`, `onPrimary`, `surface`, `surfaceContainer`, `outlineVariant`, `errorContainer`, and so on). Widgets read roles; no raw `Color(0x...)` literal outside `core/theme` |
| Typography roles | `ThemeData.textTheme` roles (display, headline, title, body, label). No hard-coded font sizes in widgets |
| Shape and elevation | Component themes in `core/theme`; tonal surfaces instead of shadows; no maximum corner radius everywhere |
| Components | Flutter's Material 3 widgets (`FilledButton`, `FilledButton.tonal`, `OutlinedButton`, `TextButton`, `IconButton`, `FloatingActionButton`, `NavigationBar`, `NavigationRail`, `SegmentedButton`, `SearchBar`, `Chip` variants, `Card`, `ListTile`, `SnackBar`, `Dialog`, `BottomSheet`). Material 3 is on by default in current Flutter, so no extra UI package is needed |
| Window size classes | Compact below 600 logical pixels, medium 600 to 839, expanded 840 and above, read with `LayoutBuilder` or `MediaQuery`; structure changes (bar to rail, single pane to list-detail), not just stretching |
| Design tokens | One theme file set in `core/theme` is the only place values live; screens depend on roles |
| States | Every interactive widget defines default, pressed, focused, hovered where relevant, selected, disabled, loading, error and empty |
| Motion | Meaningful only (state change, hierarchy); honors the system reduced-motion setting |

## 3. Rules (from the skill, kept short)

1. Start from the user's task and hierarchy, then style. Components are chosen by behavior, not by shape.
2. Use containment (cards) only where it groups something; do not wrap every row.
3. One clear primary action per screen; secondary and destructive actions are visibly different.
4. A chip is not a button; tabs are for related views, not unrelated destinations; at most one FAB, only for a main constructive action.
5. Never communicate state by color alone.
6. Material 3 Expressive is optional and proposed OFF for v1 (calm baseline), decided by the owner (Q-025).

## 4. Accessibility baseline (release requirement)

- Touch targets of at least 48 by 48 logical pixels.
- Text and control contrast: 4.5 to 1 for text, 3 to 1 for large text and component boundaries, checked on the real theme pairs, not assumed.
- Logical focus order and visible focus; every icon-only control has a semantic label.
- The layout survives system text scaling up to 200 percent without clipped or overlapping text.
- Reduced motion honored; errors explain how to recover; no information carried only by color.

## 5. Restaurant app specifics

- **Device and use:** a tablet on a kitchen counter, read at arm's length, used with wet or busy hands. Orientation is Q-001.
- **Targets:** at least 48dp everywhere; proposal: 56dp or more for Accept, Reject, Start preparing and Ready.
- **Navigation:** a navigation rail on medium and expanded widths with the destinations Orders, Menu, Hours and profile, Payouts, Complaints; a navigation bar on compact widths. The order board is the home destination.
- **Order board:** a list-detail layout on expanded widths: the waiting requests and active orders on the left, the selected order on the right. The new-order banner (`ALERTS.md`) is high contrast and persistent, never a snackbar.
- **Dialogs and confirmation:** menu item deletion uses a confirmation dialog; accepting and rejecting do not (speed matters), but they can be undone only by the server rules, so the buttons are clearly separated.
- **Status communication:** order and approval status are text plus an icon, never color alone. Countdowns show numbers.
- **Menu editing:** forms follow `forms-and-input.md`: inline field errors, price entered in dollars, availability as a switch with a visible label.
- **Dark theme:** optional (Q-025).

## 6. Tests (named, in `TDD_STRATEGY.md` order)

| ID | Test |
| --- | --- |
| T-UI-01 | Every pair of theme color roles that carries text or an icon meets the contrast ratio (a unit test over `ColorScheme`) |
| T-UI-02 | No raw `Color(` literal and no hard-coded font size outside `core/theme` (a source check) |
| T-UI-03 | Interactive widgets on the main screens have a tap target of at least 48 by 48 |
| T-UI-04 | Main screens render without overflow at text scale 2.0 |
| T-UI-05 | Icon-only controls expose a semantic label |
| T-UI-06 | Layouts switch structure at the compact, medium and expanded widths where this document says they do |

## 7. What the owner must decide (Q-025)

Brand colors (a seed color or a full palette); dark theme in v1; dynamic color (proposed off, the brand leads); Material 3 Expressive (proposed off); icon set; and the Inuktitut font in the Customer app. Until answered, `core/theme` holds a neutral Material 3 theme built from a placeholder seed, and no screen depends on specific brand values.
