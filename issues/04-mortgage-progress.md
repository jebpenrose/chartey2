# 04: Mortgage progress view

**What to build:** An authenticated Mortgage Progress view showing the trusted mortgage history as a readable weekly effective-balance chart and a source-backed detail table.

**Blocked by:** 01: Authenticated application shell and source snapshot

**Status:** ready-for-agent

## Required architecture

- The mortgage snapshot and weekly series must be loaded and transformed using DuckDB-WASM in the Svelte web layer. Svelte renders the chart/table; it does not implement mortgage sampling, carry-forward, filtering, or loan-end calculations outside DuckDB for source-of-truth analytics.
- Pure functions may calculate loan-end-date input validation and render positioning, but the source mortgage data remains in DuckDB-WASM and browser query results must drive the chart.
- Backend mortgage responsibility is limited to returning raw, coherent mortgage snapshot rows.

## Weekly chart

- [ ] Begin at the first available mortgage source transaction and never invent history before it.
- [ ] Generate one Monday point per week through the latest source-boundary Monday.
- [ ] Carry the latest prior effective-balance source value forward across missing weeks.
- [ ] Never backward-fill a source value before the first mortgage row.
- [ ] Point selection does not filter or rewrite the mortgage table.
- [ ] Selecting a chart point highlights the underlying source snapshot row(s) associated with that point/plateau.
- [ ] The chart can expand across the detail/table area and restore to the original layout.
- [ ] The chart is keyboard/click selectable and clearly communicates selected state.

## Date axis correction

- [ ] Horizontal labels show each month once in three-character form: Jan, Feb, Mar, and so on.
- [ ] January, or an otherwise clearly required year boundary, shows the year underneath the month label.
- [ ] Do not repeat the year on every month.
- [ ] Month labels do not overlap. Use month ticks, chart width, or a compact responsive tick strategy that resolves every text collision.
- [ ] A date label may omit redundant year text while accurately preserving the plotted date and hover/selected detail.

## Detail table

- [ ] Show repayment date, effective balance, and calculated loan end date.
- [ ] Keep all mortgage snapshots visible when a chart point is selected.
- [ ] Sort/display source snapshots deterministically.
- [ ] Format effective balance in AUD where space permits.

## Loan-end calculation

- [ ] Calculate loan end using an NPER-equivalent fortnightly formula from effective balance, annual interest rate, and fortnightly payment.
- [ ] Convert the fortnightly count to a date in a predictable, documented way.
- [ ] A paid-off/effective-balance zero case may return the repayment date only if that behavior is an explicit testable rule.
- [ ] Invalid or non-finite inputs, negative/zero payments, payment insufficient to cover interest, or an invalid NPER/calculated result return no date rather than an invented forecast.
- [ ] Invalid inputs, the calculation attempt/value, and the erroneous result are logged to the browser console as one diagnostic object or equivalent low-level detail.
- [ ] Invalid rows must not prevent valid rows or the chart/table from rendering.

## Tests

- [ ] Focused DuckDB/pure tests cover first-source Monday boundaries, missing weeks, forward carry, month ticks, duplicate points, year labels, no backward fill, and non-overlapping label assumptions.
- [ ] Mortgage calculation tests cover valid zero-interest, positive-interest, paid-off, zero/negative payment, insufficient-payment, non-finite, and erroneous-result cases.
- [ ] Browser tests verify chart/table rendering, point highlighting, expand/restore, valid and invalid loan-end display, and console diagnostics.
