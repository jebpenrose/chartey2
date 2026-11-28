# Chartey finance dashboard

Status: ready-for-agent

## Problem Statement

The household's financial data is already cleaned, deduplicated, joined, and published in a local PostgreSQL data warehouse, but the current reporting experience is tied to Power BI. The user needs a small private-network web application that presents spending and mortgage summaries, lets household members inspect the underlying transactions, and allows them to propose category assignments for uncategorised transactions.

The application must preserve the warehouse as the trusted source of published data. It must make reporting periods, filters, totals, assignment uploads, refresh behavior, and mortgage calculations explicit enough that the user can act on the displayed financial information without ambiguity.

## Solution

Build an authenticated Chartey web application served by one deployable container. The application reads published data from PostgreSQL, performs in-memory analysis and filtering in the browser, and presents three views: Spending by Category, Mortgage Progress, and Assignments.

The Spending by Category view presents a scrollable pivot with categories as rows and months as columns, supports filters and multi-cell selection, and opens the transactions contributing to selected cells. The Mortgage Progress view presents a weekly mortgage balance chart and mortgage snapshot table. The Assignments view presents uncategorised transactions and a session-level pending assignment list that can be atomically uploaded to the assignment table.

The application supports lightweight username/password authentication for separately configured household accounts, secure persistent sessions, source refresh from every authenticated view, configurable deployment settings, and HTTPS supplied by the application container when certificate configuration is available.

## User Stories

1. As a household member, I want to authenticate with my configured username and password, so that the private financial dashboard is not publicly accessible.
2. As a household member, I want separate accounts for each person, so that each person can use the application with their own credentials.
3. As a household member, I want a persistent secure session, so that I do not need to log in on every browser restart.
4. As a household member, I want the session lifetime to be configurable, so that the deployment can match the household's security preference.
5. As a household member, I want generic login failure feedback, so that invalid usernames cannot be discovered from the login response.
6. As a household member, I want lightweight rate limiting for repeated login failures, so that accidental or automated repeated attempts are constrained without permanently locking the account.
7. As a household member, I want the main navigation to link to Spending by Category, Mortgage Progress, and Assignments, so that I can move between the major financial views.
8. As a household member, I want the current user and Login or Logout action visible in the header, so that I know which account is active and can end its session.
9. As a household member, I want all visible application text to use a monospaced font, so that the dashboard has a consistent dense presentation.
10. As a household member, I want to refresh all source data from any authenticated view, so that every view can be brought to the same current warehouse snapshot.
11. As a household member, I want a failed refresh to leave the previous data visible, so that a temporary database problem does not erase a usable dashboard.
12. As a household member, I want a refresh failure to expose low-level technical details and browser-console diagnostics, so that I can investigate what needs fixing.
13. As a household member, I want pending assignments protected when refreshing, navigating away, or logging out, so that I do not lose work accidentally.
14. As a household member, I want the exact choice "Upload Assignments or Discard?" with Upload and Discard options, so that I can explicitly resolve pending work.
15. As a household member, I want Discard to remove every pending assignment in the current tab, so that I can abandon the complete pending batch deliberately.
16. As a household member, I want an empty view to say that no data is available, so that an empty result is distinguishable from a loading or rendering failure.
17. As a household member, I want to see spending categories in alphabetical order, so that the pivot is predictable to scan.
18. As a household member, I want categories displayed as rows and months displayed as columns, so that I can compare categories across time horizontally.
19. As a household member, I want month columns in calendar order, so that January through December are easy to compare.
20. As a household member, I want the year shown above each January column, so that multi-year data remains understandable while scrolling.
21. As a household member, I want annual totals after each December, so that I can compare a year's total with its component months.
22. As a household member, I want a total for each category across visible months, so that I can compare category totals in the current filtered presentation.
23. As a household member, I want category totals after the final annual total, so that totals have a consistent position in the pivot.
24. As a household member, I want to collapse a category row, so that I can reduce visual density while inspecting other categories.
25. As a household member, I want to expand a collapsed category row, so that its monthly totals become visible again.
26. As a household member, I want row and column headings frozen while the pivot scrolls, so that I can retain context in a large dataset.
27. As a household member, I want all pivot columns to have a stable width, so that horizontal comparisons do not shift as values change.
28. As a household member, I want empty pivot cells shown as faint grey 0.00 values, so that missing activity is numerically clear without competing with actual values.
29. As a household member, I want pivot values to omit the AUD dollar symbol, so that more months fit across the horizontal view.
30. As a household member, I want monetary values outside the pivot to use AUD and display `$` where space permits, so that amounts have a clear currency context.
31. As a household member, I want to filter spending by person, so that I can examine an individual's activity.
32. As a household member, I want to filter spending by a case-insensitive narrative substring, so that I can find relevant purchases.
33. As a household member, I want a Mid-Month filter, so that reporting can use periods beginning on the 15th rather than calendar months.
34. As a household member, I want a start-date filter, so that earlier transactions and summaries are excluded.
35. As a household member, I want an exclusive end-date filter, so that a boundary transaction is not double-displayed in a later range.
36. As a household member, I want date input to accept ISO `YYYY-MM-dd` and then `dd/MM/YYYY`, so that the supported formats are predictable.
37. As a household member, I want `MM/dd/YYYY` and other unsupported date formats rejected, so that an ambiguous date cannot alter the report silently.
38. As a household member, I want an invalid start and end range corrected by removing the conflicting opposite value, so that the filters cannot remain contradictory.
39. As a household member, I want to select multiple calendar months, so that I can compare the same months across consecutive years.
40. As a household member, I want an Annual month option, so that I can choose whether annual total columns remain visible.
41. As a household member, I want the application to start with the current year visible, so that the initial view is immediately useful.
42. As a household member, I want the displayed period to begin at January 2023, so that the migration's agreed reporting history is available.
43. As a household member, I want the last month with available spending data shown at the right edge, so that the report does not imply future data exists.
44. As a household member, I want a normal pivot click to replace the current selection, so that I can move quickly between individual cells.
45. As a household member, I want Ctrl-click to add a cell to the selection, so that I can inspect several cells together.
46. As a household member, I want keyboard navigation through pivot cells, so that selection is accessible without relying only on a pointer.
47. As a household member, I want selecting an annual total to show every transaction included in that year's total, so that I can explain the aggregate.
48. As a household member, I want selecting a category total to show every transaction included in the visible total, so that I can inspect the category's contributors.
49. As a household member, I want selecting multiple cells to show the combined contributing transactions, so that I can inspect a multi-cell comparison in one list.
50. As a household member, I want the transaction list hidden until a pivot cell is selected, so that the summary remains the primary view.
51. As a household member, I want the transaction list title to identify each selected category and period, so that the list's scope is clear.
52. As a household member, I want transaction columns for recorded date, narrative, amount, and person, so that I can understand each contribution.
53. As a household member, I want to sort transactions by clicking a column heading, so that I can find relevant rows quickly.
54. As a household member, I want consecutive sort clicks to reverse the order, so that I can switch between ascending and descending views.
55. As a household member, I want the sort direction indicated in the column heading, so that the current order is visible.
56. As a household member, I want to resize transaction columns, so that long narratives and numeric values remain readable.
57. As a household member, I want the transaction list to scroll independently with its headings fixed, so that the rest of the page stays usable.
58. As a household member, I want to filter the transaction list by a case-insensitive narrative substring, so that I can narrow a selected aggregate.
59. As a household member, I want to close the transaction list, so that I can return to an unobstructed summary.
60. As a household member, I want to edit a transaction's category from the transaction list, so that I can correct an individual item without leaving the context of its aggregate.
61. As a household member, I want to view mortgage progress from the first available mortgage transaction, so that the chart never invents history before the source data begins.
62. As a household member, I want a weekly Monday mortgage series, so that the chart is regular enough to show trends.
63. As a household member, I want missing weekly mortgage values carried forward from the most recent prior source value, so that the line represents the known effective balance.
64. As a household member, I want mortgage dates displayed on year and month axes, so that the chart remains legible over several years.
65. As a household member, I want to expand the mortgage chart into the transaction-list area and restore it, so that I can prioritize either trend or detail.
66. As a household member, I want the mortgage table to show repayment date, effective balance, and calculated loan end date, so that each source snapshot has useful context.
67. As a household member, I want the mortgage table to remain unfiltered when selecting a chart point, so that I can compare the selected point with all snapshots.
68. As a household member, I want invalid loan-end calculations to show no invented date, so that an invalid financial result is not mistaken for a forecast.
69. As a household member, I want invalid mortgage calculation inputs, calculation, and erroneous result logged in the browser console, so that I can diagnose source or formula problems.
70. As a household member, I want to see all uncategorised transactions sorted newest first and alphabetically within a date, so that the assignment queue is predictable.
71. As a household member, I want to choose a category from the category data, so that assignments use valid classifications.
72. As a household member, I want the five most common categories shown first, so that frequent choices are quick to select.
73. As a household member, I want the remaining categories alphabetically ordered, so that less frequent choices remain findable.
74. As a household member, I want edits from the transaction list and Assignments view combined in one pending assignment list, so that Upload covers all my work.
75. As a household member, I want only the latest choice retained when I revise a pending assignment, so that one transaction cannot create competing pending choices.
76. As a household member, I want to revise a pending assignment before upload, so that I can correct a mistake.
77. As a household member, I want a transaction locked after upload for the current tab, so that I cannot submit a second assignment for it in the same tab.
78. As a household member, I want a completed source refresh to clear temporary locks and be authoritative, so that the refreshed warehouse state controls what can be edited.
79. As a household member, I want assignment locks to remain local to the current tab, so that cross-tab synchronization complexity does not affect normal use.
80. As a household member, I want Upload to apply to every pending assignment, so that I can commit the batch in one action.
81. As a household member, I want all authenticated accounts allowed to upload, so that any household member can maintain categorisation.
82. As a household member, I want uploads to be atomic, so that a partial batch cannot leave uncertain results.
83. As a household member, I want a duplicate to be defined by recorded date, narrative, and amount, excluding category and ID, so that changing a category cannot create a second assignment for the same transaction.
84. As a household member, I want duplicate entries within one pending batch rejected before database access, so that I can correct the batch locally.
85. As a household member, I want an entire upload rejected when any duplicate exists, so that the batch remains retryable and consistent.
86. As a household member, I want duplicate rejection to show all available existing assignment fields and attempted values, so that I can identify the conflict.
87. As a household member, I want to remove individual conflicting pending assignments, so that I can retry valid assignments without discarding the whole batch.
88. As a household member, I want successful upload to clear pending assignments immediately, so that the UI does not offer the same assignment again.
89. As a household member, I want successful upload not to refresh source data, so that the application does not imply the manual warehouse rebuild has already run.
90. As a household member, I want a small purple heading above the spending pivot after upload, so that I know displayed summaries may be stale until source refresh.
91. As a household member, I want low-level technical upload errors shown to me and logged in the browser console, so that I can fix the underlying issue.
92. As a household member, I want source refresh to reload every view's source data, so that the application presents one coherent snapshot.
93. As a household member, I want a completed source refresh treated as authoritative, so that the application does not overlay or second-guess backend results.
94. As a household member, I want failed refreshes to preserve displayed data and pending assignments, so that a recoverable error does not destroy work.
95. As a household member, I want the application to warn prominently when HTTPS certificate configuration is missing, so that I know transport security is degraded.
96. As a household member, I want the application to remain functional when HTTPS configuration is missing, so that a private-network deployment can still be diagnosed and used.
97. As a household member, I want configurable deployment destinations and database settings, so that the development host is not treated as the final deployment target.
98. As a household member, I want the frontend and backend packaged in one container image, so that deployment is simple on the local network.

## Implementation Decisions

- The application will use the latest generally available Svelte release for the frontend and Python for the backend. The Svelte MCP server must be consulted during frontend implementation.
- The backend remains minimal: authentication, source loading, atomic assignment upload, refresh coordination, and error reporting. PostgreSQL remains the existing source and assignment store; no data-preparation work is part of this feature.
- Browser-side analysis, filtering, summation, and pivot preparation use an in-memory DuckDB datastore.
- The application reads all source tables with the configured database account and writes only to `transaction_assignment`.
- Source tables include `dim_date`, `spending`, `spending_type`, `bank`, `most_recent_transaction`, `mortgage`, `stg_uncategorised`, and `category`. The existing warehouse relationships remain the source of joins.
- The Spending by Category pivot uses `spending.amount`, grouped through `dim_date.year_month` and category. It never derives reporting values from debit or credit columns because the warehouse has normalized `amount`.
- The pivot is a stable, scrollable grid with frozen headings, categories as rows, months as columns, collapsed category rows, annual totals, visible-month category totals, and native-style click/Ctrl-click plus keyboard selection.
- The Mid-Month transformation assigns each transaction to the half-open reporting interval beginning on the 15th and ending immediately before the next 15th. Calendar mode remains the default.
- Date parsing accepts exact ISO format first and exact `dd/MM/YYYY` second; American month-first input is not accepted. End-date filtering is exclusive, and conflicting date filters clear the opposite bound as specified.
- The five common-category shortcuts are recalculated at initial load and every source refresh from the six months ending at the maximum available `spending.recorded_date`, with alphabetical tie-breaking.
- Transaction-list selection is derived from the selected pivot cells and includes the union of all contributing source transactions. Its filters and sorting affect presentation only, not aggregate membership.
- A pending assignment is keyed by the duplicate identity `(recorded_date, narrative, amount)`. Category and database ID are excluded from that identity. The latest category choice replaces the earlier pending choice for the same identity.
- The transaction list and Assignments view share one pending assignment collection in the current tab. Upload validates the complete collection, rejects local or database duplicates, and commits atomically. Existing assignment context and attempted values are returned in duplicate errors.
- Upload success clears pending assignments, marks the displayed summaries as potentially stale, and does not trigger source refresh. A completed source refresh replaces the entire source snapshot and clears temporary post-upload locks.
- Refresh, destructive navigation, and logout require the exact pending-assignment decision "Upload Assignments or Discard?". Discard clears the entire current-tab pending collection. Session expiry discards unsaved pending assignments.
- Authentication uses separately configured account credentials with password hashes, secure persistent cookies, a default configurable 30-day session, generic invalid-credential responses, and lightweight rate limiting.
- The container serves HTTPS with configurable certificate and key files. If either is absent, it may serve HTTP with a prominent warning and must not block functionality. Database credentials remain server-side.
- Mortgage weekly values are sampled on Mondays from the source history, carrying the most recent prior effective balance forward and never creating values before the first source transaction. Loan end date is calculated with an NPER-equivalent fortnightly calculation from each row's annual interest rate, effective balance, and fortnightly payment.
- Invalid mortgage inputs or results leave loan end date blank and log the input values, calculation, and invalid result to the browser console without blocking the rest of the mortgage view.
- The frontend and backend are packaged into one container image, and deployment destination and source configuration remain configurable for the development host and future target.

## Testing Decisions

- The primary acceptance seam is a user-facing end-to-end test through the authenticated web application: load a representative warehouse snapshot, interact with the pivot, inspect contributing transactions, create assignments from both entry points, and exercise upload, duplicate rejection, refresh, and discard flows. This seam should verify external behavior rather than component internals.
- The same end-to-end seam should cover authentication, navigation, independent transaction-list scrolling, frozen headings, filters, keyboard selection, Ctrl multi-selection, stale-after-upload messaging, and source-refresh error retention.
- Focused domain tests are appropriate for pure behavior that is expensive or brittle to validate only through the browser: calendar and Mid-Month interval boundaries, exclusive end-date filtering, category ranking over the six-month window, pivot totals, duplicate identity and batch atomicity, and NPER edge cases.
- Mortgage tests should cover the first available date boundary, Monday sampling, forward carry, zero or invalid payment conditions, insufficient payment relative to interest, and browser-console diagnostic payloads.
- Authentication tests should cover separate configured accounts, generic failures, rate limiting, persistent session expiry, secure cookie behavior, and pending-assignment discard on expiry.
- Database integration tests should use a disposable test database or fixture and must never connect to the real home-network warehouse. Upload tests must verify rollback when any duplicate or persistence error occurs.
- There is no existing application test suite or implementation prior art in this repository. New tests should establish the project-level end-to-end seam first, with focused tests added only where deterministic edge-case coverage is clearer.

## Out of Scope

- Cleaning, joining, deduplicating, categorising, or otherwise preparing warehouse data.
- Changing the existing warehouse schema or dbt transformation logic.
- Building a replacement for PostgreSQL or the warehouse's manual rebuild process.
- Predicting or overlaying category results before the trusted backend process publishes them.
- Cross-tab synchronization of pending assignments or transaction locks.
- Self-service account creation, password reset, roles, permissions beyond authenticated upload access, or permanent account lockout.
- Background source refresh, real-time collaboration, or concurrent load/write coordination.
- Currency conversion; the application uses fixed AUD.
- Additional Power BI feature parity beyond the explicitly defined views, filters, selections, charts, and assignment workflow.
- A requirement to make HTTP deployments secure; missing HTTPS is warned about but does not block functionality per the agreed private-network deployment policy.

## Further Notes

- The warehouse is the trusted source. A successful source refresh replaces the displayed snapshot; the application does not use local overlays to anticipate manual backend rebuild results.
- The first deployment target is the private home network, with the development host reachable through the configured `ssh castle` connection. The destination must remain configurable.
- The existing living requirements remain in the repository-level `SPEC.md`; this issue spec captures the clarified, implementation-ready feature contract and should be the reference for agent work.
