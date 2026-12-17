# Vehicle History

Offline-first Flutter app to track the full service history of one or more
vehicles — maintenance, refuelling, expenses, inspections, deadlines and
documents — with optional Google Drive backup and per-vehicle reports (PDF
export planned).

## Overview

A single-user, offline-first mobile app (Android first, built with Flutter so
iOS stays possible later) for keeping a complete digital history of one or more
vehicles. It replaces the paper service booklet and the shoebox of receipts:
log maintenance, repairs, refuelling, inspections, expenses, legal deadlines and
documents, then see per-vehicle reports and reminders with phone
notifications (PDF export is planned). Data lives on the device and can be backed up to Google Drive to
move between phones.

## Key features

- Multiple vehicles — cars, vans, motorcycles and mopeds — each linked to an
  owner, with documents attached to vehicles and owners (document expiry
  dates: planned)
- Make and model picked from a bundled offline catalogue, or typed by hand
- Unified log of dated entries: maintenance, repairs, refuelling, expenses,
  inspections, legal deadlines, notes — each with mileage, cost and photos
- Fuel consumption by the full-tank chain, from the odometer km of each
  refuel (bi-fuel LPG / CNG vehicles keep one chain per fuel), with the
  amount / volume / price triangle in the refuel form
- Independent odometer history with its rules
- Per-vehicle Reports tab: consumption with an explicit coverage line, fuel
  spend by month, distance over time — filtered by dates or odometer range
- Units of measurement (km / miles, litres / gallons, …) with SI storage
- Reminders per vehicle from a fixed catalogue of maintenance and legal
  items, with km- and/or time-based intervals ("first of the two wins") or a
  single due date: the manufacturer's reference criterion kept next to any
  custom one (with its reason), postpone with a reason, a change history,
  status computed on every read, closed only through an entry; loaded from
  the manual by a documented procedure
- Archived vehicles, a 30-day Trash and an audit log
- Local phone notifications for date-based deadlines, at a time of day
  chosen in Settings (km-based ones are highlighted in the app)
- Planned: measurement checks with thresholds from the vehicle manual; PDF
  reports (expenses, by type, fuel, general) for resale
- Optional Google Drive backup with a version guard; two account-linking modes
  (system account picker and manual OAuth for an app-only account)
- Multilingual UI: Italian, Spanish, English

## Tech stack

Flutter · Riverpod · go_router · Drift (SQLite) · Google Drive (googleapis) · google_sign_in /
flutter_appauth · flutter_secure_storage · flutter_local_notifications · gen_l10n

## Project structure

```
lib/            # application code (see CLAUDE.md for the full layout)
Docs/           # Spanish conceptual documentation (source of truth)
CLAUDE.md       # development guide and rules (English)
```

## Documentation

The full concept and design decisions live in [`Docs/`](Docs/) (in Spanish).
Start from [`Docs/plan/00_documento_base.md`](Docs/plan/00_documento_base.md).
Development rules and conventions are in [`CLAUDE.md`](CLAUDE.md) (in
English).

## Language policy

- Code, identifiers and comments: **English**
- User-facing strings: **externalised** (IT / ES / EN)
- Conceptual documentation (`Docs/`): **Spanish**

## Status

Current version `0.16.0+22`, database schema v11. The roadmap (next steps, delivery
history, versioning) lives in the planner, [`Docs/plan/02_planner.md`](Docs/plan/02_planner.md)
(in Spanish); each step's decisions are in its PRD under [`Docs/plan/prd/`](Docs/plan/prd/).

## Credits

- **Vehicle data by [VehiclesDB](https://vehiclesdb.com) (CC BY 4.0), built
  from official public registers.** The make / model catalogue in
  `assets/catalog/` is a projection of a pinned VehiclesDB release; its
  licence and the upstream register notices are in
  `assets/catalog/LICENSE.md` and `assets/catalog/ATTRIBUTION.md`, and are
  shown in the app under About → licences.
- **Country names from [Unicode CLDR](https://cldr.unicode.org)**, under the
  Unicode License v3 (`assets/countries/LICENSE.md`).

These data files keep their own licences; the "all rights reserved" notice
below covers the rest of the repository.

## License

No licence is granted. All rights reserved.

This is a personal project published for reference only: the source can be
read, but it may not be reused, redistributed or derived from without explicit
written permission. The absence of a licence file is deliberate, not an
oversight.
