# 06: Atomic assignment upload and duplicate handling

**What to build:** An authenticated Upload action that commits the complete current-tab pending assignment batch to `ingest.transaction_assignment` atomically, with precise duplicate and conflict reporting.

**Blocked by:** 05: Pending category assignment workflow

**Status:** ready-for-agent

## Required architecture

- The browser submits the pending batch through a typed API client over `/api/assignments/upload`.
- All browser category data and uncategorised identities may be held/validated in DuckDB-WASM and Svelte state, but database identity and transaction rules remain authoritatively implemented by the backend assignment module.
- The frontend must run local duplicate validation before an HTTP request when duplicate identities are present in the pending collection.
- PostgreSQL writes are one transaction; no partial batch may commit.

## Identity and sign conversion

- [ ] Every authenticated household account may upload assignments.
- [ ] Identity is `(recorded_date, narrative, amount)` only. Category and database ID do not participate in duplicate identity.
- [ ] Recorded dates accept and normalize the frontend ISO value and legacy slash date values consistently. Ambiguous or invalid dates are rejected before persistence.
- [ ] Amounts are normalized to a stable decimal precision for identity comparison.
- [ ] The browser application displays purchases as positive values. At API/upload processing, invert display amounts back to warehouse signs before insert.
- [ ] A category edit from the transaction list or Assignments view submits the same warehouse-sign amount corresponding to the original transaction identity.
- [ ] Test mode verifies sign conversion without touching the real warehouse.

## Duplicate and conflict rules

- [ ] Detect duplicate identities inside one pending batch before database access.
- [ ] Reject the entire batch if any local duplicate exists, including repeated identity with a different category.
- [ ] Query existing assignment rows and reject by the same normalized identity regardless of an attempted category difference.
- [ ] Return every available existing field and every attempted value in duplicate conflict detail.
- [ ] Local and database duplicate results expose enough fields to identify the conflicting transaction without exposing credentials.
- [ ] Individual conflicting entries can be removed from the pending collection and valid entries retried without discarding unrelated entries.

## Transaction semantics

- [ ] Open exactly one database transaction for the complete batch.
- [ ] Complete all duplicate checks before inserting any row.
- [ ] Commit only when every insert succeeds.
- [ ] Roll back all inserts for local validation failures, database conflicts, and unexpected SQL/persistence failures.
- [ ] Leave pending assignments untouched after a failed upload so the user can correct and retry.
- [ ] On successful upload, immediately clear the pending collection and lock the uploaded transaction identities for the current tab.
- [ ] A successful upload must not automatically refresh source data or imply that warehouse rebuild/refresh has occurred.
- [ ] Mark summaries stale after successful upload until a completed source refresh.

## Error behavior

- [ ] Duplicate/database conflicts return a conflict status and structured detail: message plus conflicts array.
- [ ] Other persistence failures return low-level technical detail and a recoverable server status.
- [ ] The browser shows low-level upload errors and writes an actionable diagnostic to the browser console, but never credentials or connection secrets.
- [ ] Pydantic/input validation errors are handled consistently and do not partially write assignments.

## Tests

- [ ] Unit tests cover normalized identity, local duplicates, sign conversion, invalid dates/amounts, and conflict shaping.
- [ ] Disposable-PostgreSQL integration tests verify successful writes, local duplicate rejection before DB access, existing duplicate rollback, and retry after correction.
- [ ] Simulate a mid-batch persistence failure and prove no row remains committed.
- [ ] Browser tests verify both upload entry points, immediate pending clear, locks, stale messaging, conflict display, individual conflict removal, and no implicit source refresh.
