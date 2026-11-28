# 05: Pending category assignment workflow

**What to build:** A shared current-tab pending-assignment workflow reachable from both transaction drill-down and the Assignments view, with no database write until the explicit Upload action in issue 06.

**Blocked by:** 03: Transaction drill-down and pivot selection

**Status:** ready-for-agent

## Required architecture

- All browser-side pending state and category assignment analytics use the mandatory DuckDB-WASM application state for uncategorised/category data. A Svelte reactive store may manage pending-entry state, but uncategorised ordering/ranking and category membership must be derived from DuckDB-WASM snapshot tables rather than separate ad hoc warehouse simulations.
- Pending assignments are not persisted to PostgreSQL by this issue.
- All category choices come from the source category dataset.

## Assignments view layout

- [ ] Place “Pending Assignments” above “Uncategorised Transactions” on the Assignments page.
- [ ] Allocate initial vertical space for ten pending entries.
- [ ] Once ten entries are shown, additional pending entries may increase the list height and push the Uncategorised table lower on the page. The layout must remain usable and must not hide existing pending entries in a nested 10-entry-only container.
- [ ] Show the pending review/remove controls even when no entries exist, with an explicit empty state.
- [ ] Uncategorised transactions are sorted newest recorded date first and alphabetically by narrative within a date.

## Category choices and pending identity

- [ ] Show the five most common categories first.
- [ ] Rank common categories by transaction count across the latest six available calendar months, with alphabetic tie-breaking; do not rank by amount.
- [ ] Place remaining categories alphabetically after the five common choices.
- [ ] An assignment is identified by `(recorded_date, narrative, amount)`, excluding category and database ID.
- [ ] Revising a pending assignment replaces the prior category choice for the same identity; it must never create competing choices for one transaction.
- [ ] Pending entries can be removed individually.
- [ ] Pending category edits from the transaction list and Assignments view are combined in one collection.
- [ ] Changes survive navigation/reload within the same browser tab by using tab-local `sessionStorage`; do not use `localStorage` or cross-tab synchronization.
- [ ] Uploaded transactions are locked for the current tab. The locked UI shows Locked rather than an active category control.
- [ ] Locks remain tab-local and are cleared only by a completed authoritative source refresh.
- [ ] Pending entries remain separate from source snapshot data and must not be mistaken for source/warehouse category changes.

## Amount and date integrity

- [ ] Date values in uncategorised rows and pending entries are ISO/calendar dates, never epoch integers.
- [ ] Display amounts use the application sign convention positive for purchases.
- [ ] The pending collection stores display values and/or a precise identity value that can be converted explicitly at upload time. A final upload must submit warehouse-sign values.

## Tests

- [ ] Unit tests cover identity, upsert revision, removal, common-category ranking order, uncategorised ordering, tab locks, and NULL category handling.
- [ ] Browser tests cover the pending-list position/layout, ten-entry initial capacity, entry from both transaction-list and Assignments views, latest-choice behavior, individual removal, and lock behavior.
- [ ] Use separate browser tabs/pages to prove pending entries and locks do not synchronize across tabs.
