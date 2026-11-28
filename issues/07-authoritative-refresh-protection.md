# 07: Authoritative refresh and pending-work protection

**What to build:** A shared source-refresh and pending-work guard that protects unsaved assignments across refresh, navigation, logout, and session expiry while keeping successful refresh behavior authoritative.

**Blocked by:** 06: Atomic assignment upload and duplicate handling

**Status:** ready-for-agent

## Required architecture

- One shared Svelte snapshot store owns the coherent source snapshot for all authenticated views.
- A completed refresh replaces the DuckDB-WASM browser tables transactionally and atomically. No view should overlay, merge, or second-guess backend snapshot results.
- Navigation alone must not cause source data to reload. Only mount-time first load or an explicit Refresh action is allowed to request a new snapshot.
- Pending assignment state remains tab-local and independent of source snapshot state.

## Shared refresh action

- [ ] Show Refresh in every authenticated view, from the shared app layout.
- [ ] Refresh reloads spending, categories, mortgage, and uncategorised data together.
- [ ] In-progress refresh disables repeated submission and indicates loading.
- [ ] Failed refresh preserves the previous visible view data and every pending assignment.
- [ ] Failed refresh exposes low-level technical detail in an alert and browser-console diagnostic.
- [ ] On first-load failure with no snapshot, show the snapshot error state. On later refresh failure, keep stale snapshot data visible and mark only that the refresh failed.

## Pending-work prompt

- [ ] If pending assignments exist before Refresh, navigation, or Logout, show exactly: “Upload Assignments or Discard?”
- [ ] Offer Upload, Discard, and Cancel actions.
- [ ] Discard removes every pending assignment in the current tab and proceeds with the original destructive action.
- [ ] Cancel cancels the original destructive action and leaves pending assignments intact.
- [ ] Upload attempts the complete batch but does not automatically continue the refresh, navigation, or logout action after success.
- [ ] Upload success clears pending assignments, marks affected summaries stale, and may require the user to issue Refresh explicitly.
- [ ] Upload conflicts/errors remain visible in the prompt and leave pending entries available for correction; the original action remains canceled until resolved.
- [ ] The prompt behavior is identical for navigation links and logout.

## Authoritative success

- [ ] On completed refresh success, replace all source state as one coherent new snapshot.
- [ ] Rebuild/rebind DuckDB-WASM tables from that snapshot rather than layering new results onto old browser tables.
- [ ] Clear temporary post-upload transaction locks.
- [ ] Clear the “refresh needed” stale-summary indicator.
- [ ] Remove stale pivot/transaction/chart selections that cannot be trusted against the new snapshot.
- [ ] Recompute current view category ranking and derived mortgage/pivot data.
- [ ] Do not upload or infer warehouse mutations during refresh.

## Stale summaries

- [ ] After a successful direct or guard-triggered upload that does not refresh source data, show a small purple heading above the Spending by Category pivot: “Refresh needed for updated summaries” or the exact agreed concise equivalent.
- [ ] The heading remains visible until a completed authoritative refresh clears it.

## Session expiry

- [ ] Any authenticated API `401` outside the login endpoint redirects to login while preserving the requested route for return after re-login, subject to the prompt/session policy.
- [ ] Session expiry discards unsaved pending assignments rather than carrying them into a different authenticated account/session.
- [ ] The browser/tab scope for assignments remains local; session expiry must not synchronize or merge pending work across tabs.

## Tests

- [ ] Browser tests cover refresh on every view, exact prompt wording, Upload/Discard/Cancel behavior, navigation/logout protection, stale heading, authoritative replacement, failure retention, and session expiry.
- [ ] Verify navigation/reload within a tab does not perform an implicit source refresh.
- [ ] Verify a failed refresh retains both old source data and pending assignments.
