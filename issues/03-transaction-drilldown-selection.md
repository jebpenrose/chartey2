# 03: Transaction drill-down and pivot selection

**What to build:** A transaction-list drill-down that explains exactly which source transactions contribute to selected pivot, annual, category, and month-total values.

**Blocked by:** 02: Spending pivot and reporting filters

**Status:** ready-for-agent

## Required architecture

- Transaction membership and all associated filtering/sorting must be implemented or resolved through mandatory DuckDB-WASM browser tables/queries. Svelte components display results but do not independently reconstruct totals or source membership.
- The backend must not receive drill-down aggregate definitions or execute per-cell SQL for the browser.

## Selection behavior

- [ ] A normal click replaces the selected pivot-cell set.
- [ ] Ctrl/Cmd-click adds or toggles a selected cell consistently; a standard multi-select interaction may remove an already selected cell.
- [ ] Keyboard users can navigate pivot rows/columns with arrow keys and select or toggle a cell with Enter/Space.
- [ ] Selecting an annual total expands to every transaction included in that calendar year's visible total.
- [ ] Selecting a far-right category total expands to every transaction included in that category's visible total.
- [ ] Selecting a month total row/column expands to every transaction counted in that month's total, including all displayed spending categories and excluding INCOME and INTEREST exactly as the pivot did.
- [ ] Selecting multiple cells displays the de-duplicated union of their contributing transactions.
- [ ] The same filters that produced the pivot apply to the transaction list. A selected transaction must never appear if it was excluded by person, narrative, date, Mid-Month, month, or category rules.
- [ ] Selecting a `NO CATEGORY` row includes transactions with NULL or blank category.
- [ ] The transaction list remains hidden until at least one cell is selected.

## List behavior

- [ ] The title explicitly identifies each selected category and reporting period.
- [ ] Columns show accurate recorded date, narrative, display-oriented amount, and person. The date is rendered from the received ISO/date value as a real date, never as a raw timestamp such as `1788739200`.
- [ ] The amount follows the application sign convention: purchases are positive and income/credit values are negative.
- [ ] Narrative filtering is case-insensitive.
- [ ] Clicking a column heading sorts that column. Consecutive clicks reverse ascending/descending direction and display a visible ▲/▼ indicator.
- [ ] Transaction columns can be resized, remain readable, and retain the chosen widths while the list is open.
- [ ] The list has independent vertical scrolling and sticky headings.
- [ ] A Close control hides the list and clears or visibly deselects the pivot selection.

## Assignment entry point

- [ ] Each transaction row can propose a category from the shared category list, but selecting in this view does not write to the database.
- [ ] An edit writes to the shared current-tab pending-assignment collection using identity `(recorded_date, narrative, amount)`; category and database ID are not identity fields.
- [ ] Revising a pending assignment retains only the latest category choice for that transaction.
- [ ] Before upload, the amount retained in the pending assignment must match the application display amount. At the upload boundary, it must be reversed back to the warehouse sign. The assignment submitted to `ingest.transaction_assignment` must therefore match warehouse sign/amount semantics.
- [ ] Uploaded transactions are shown as Locked in this view until an authoritative refresh clears the tab-local lock.

## Tests and regressions

- [ ] Unit tests cover selection replacement/toggling, annual expansion, category expansion, month-total expansion, date formatting input, and narrative sorting/filtering.
- [ ] Browser tests cover plain click, Ctrl/Cmd-click, keyboard selection, multi-cell union, every total type, close behavior, sorting, resizing, narrative filtering, and pending category edits.
- [ ] A test explicitly verifies that a displayed date is formatted as a calendar date and never as an epoch integer.
