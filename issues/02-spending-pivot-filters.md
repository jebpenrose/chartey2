# 02: Spending pivot and reporting filters

**What to build:** An authenticated, accurate Spending by Category pivot with reporting-period controls and all aggregation performed in the browser through mandatory DuckDB-WASM analytics.

**Blocked by:** 01: Authenticated application shell and source snapshot

**Status:** ready-for-agent

## Required architecture

- This feature must use DuckDB-WASM in the Svelte web layer. Implement snapshot loading, filtering, period bucketing, ranking, aggregation, and transaction membership through browser-side DuckDB tables and queries.
- Pure TypeScript may be used for small dependency-free date/selection helpers and tests, but it must not be the final implementation of the reporting aggregation. Do not implement the pivot or mortgage/trends with ad hoc JavaScript arrays as an alternative to DuckDB.
- Backend responsibilities stop at providing raw snapshot rows. Do not move pivot filtering or aggregation into FastAPI.

## Amount and category rules

- Warehouse spending values are negative for purchases and positive for cash coming in. The application-facing Spending by Category presentation must invert warehouse `amount` values: purchases become positive and positive warehouse values become negative.
- Apply this conversion at the backend/API snapshot boundary consistently. The browser receives display-oriented values, then the assignment upload path must reverse those values before writing back to the warehouse so the warehouse receives the original sign.
- Exclude `INCOME` and `INTEREST` from the Spending by Category table. Both categories remain available in source data and Assignment category choices. The mortgage and assignment views must not be filtered by the spending pivot's category exclusions.
- `NULL` or blank categories belong in a `NO CATEGORY` row. They must contribute to pivot totals and remain resolvable in the transaction drill-down.

## Pivot layout

- [ ] Category rows are alphabetical.
- [ ] Calendar month columns are in chronological calendar order.
- [ ] Mid-Month periods use the half-open interval `[15th of start month, 15th of next month)`.
- [ ] Multi-year data is readable: show the year above January only when the year changes or when the layout is scrolled to a January column.
- [ ] Show annual totals after December when Annual is enabled in calendar mode. The behavior for Mid-Month mode must be explicit and consistent: suppress or clearly label periods that do not correspond to a single calendar year; do not invent a misleading annual total.
- [ ] Show a visible-month category total in the far-right column.
- [ ] Add a month total row at the bottom of the pivot. Selecting this row/column-level total must return all transactions counted in that month.
- [ ] All final total columns, including annual and category visible totals, are wide enough for at least six integer digits plus two decimal places.
- [ ] Stable-width columns do not shift as values change.
- [ ] Freeze/sticky the row headings and month/total headers while scrolling.
- [ ] Empty pivot cells display faint grey `0.00`.
- [ ] Pivot values omit `$` and AUD symbols.
- [ ] Outside the pivot, where space permits, monetary values use AUD formatting and include `$`.

## Initial view and reporting history

- [ ] The initial view starts from January 2023.
- [ ] The current visible year is scrolled into view when it exists in the source, but the earliest displayed boundary remains January 2023 unless source data starts later.
- [ ] The right edge ends at the last month with available spending data. Never synthesize future month columns.
- [ ] Category collapse and expand controls hide and restore the selected row's monthly values without changing source data.

## Filters

- [ ] Person filtering matches the exact selected person.
- [ ] Narrative filtering is a case-insensitive substring match.
- [ ] Mid-Month changes period bucketing without changing the transaction source membership.
- [ ] Start date is inclusive.
- [ ] End date is exclusive.
- [ ] Date input accepts exact ISO `YYYY-MM-DD` first and exact `dd/MM/YYYY` second.
- [ ] Reject `MM/dd/YYYY`, free-form dates, impossible dates, and otherwise ambiguous formats. Show a clear format error.
- [ ] If start and end become contradictory, clear the conflicting opposite bound, preserving the value just entered; do not leave a contradictory range.
- [ ] Multiple month selections compare matching months across years.
- [ ] Annual toggles annual-total columns only in a mode where they have unambiguous meaning.
- [ ] The person, narrative, date, Mid-Month, month, and Annual controls work together and re-query DuckDB rather than maintaining separate inconsistent aggregates.

## Ranking and calculations

- [ ] Rank the five common categories by transaction count over the latest available six-calendar-month window, with alphabetical category tie-breaking. Repeated ranking by dollar amount is not permitted.
- [ ] Include the same filtered source membership in category totals, period totals, month totals, annual totals, and the visible-right category totals.
- [ ] Add focused tests for date parsing, Mid-Month boundaries, conflicting bounds, calendar/multi-month filtering, category ordering, annual totals, NULL/NO CATEGORY totals, month totals, and excluded categories.
- [ ] Browser tests verify the visible layout, empty cells, freeze behavior, collapse/expand, the initial year/last-month position, and the working controls.

## Verification

- Automated DuckDB unit tests or DuckDB-backed integration tests must verify the calculations. Pure helper tests do not replace DuckDB query coverage.
- The disposable test fixture should span enough years/months and include multiple persons, NULL category data, INCOME, INTEREST, and sparse cells.
