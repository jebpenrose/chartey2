# Chartey Detailed Design

## 1. Purpose and scope

Chartey is a private-household financial dashboard backed by a PostgreSQL data warehouse. It provides:

- authentication and session management;
- coherent source-snapshot loading;
- Spending by Category analysis, filtering, pivoting, and transaction drill-down;
- mortgage progress and loan-end calculations;
- proposing and atomically uploading category assignments;
- refresh protection for pending browser work; and
- a single-container HTTP/HTTPS deployment.

This document describes the implemented layers and the interfaces at every meaningful touch point. The architectural rule is that the backend is a security and source-data boundary, while the browser owns interactive reporting and in-memory analytics.

## 2. Layer map

```text
Browser tab / Svelte UI
  ├─ Route pages and components
  ├─ Reactive state stores
  ├─ Pure domain helpers
  └─ DuckDB-WASM analytics
           │ /api/* JSON + signed HttpOnly cookie
           ▼
SvelteKit Node server
  ├─ Same-origin static/SSR shell
  └─ /api/* reverse proxy
           │ loopback HTTP
           ▼
FastAPI application
  ├─ Authentication/session
  ├─ Source-snapshot API
  └─ Assignment-upload API
           │ SQLAlchemy
           ▼
PostgreSQL warehouse
  ├─ dev.spending / dev.spending_type (read)
  ├─ dev.mortgage (read)
  ├─ dev_staging.category (read)
  ├─ dev_staging.stg_uncategorised (read)
  └─ ingest.transaction_assignment (write)
```

In development, the Node and Python processes listen on separate ports. In a container, the Node entrypoint supervises FastAPI on loopback and is the only externally listened-to process.

## 3. User-interface layer

### 3.1 Responsibilities

The UI is implemented with SvelteKit 5 and Svelte runes. It is responsible for:

- collecting credentials and showing login errors;
- routing authenticated users among Spending, Mortgage, and Assignments;
- displaying the current account and logout control;
- displaying refresh/loading/error/empty states;
- rendering and reacting to filters and selections;
- keeping pending assignments and tab-local locks; and
- formatting and presenting financial results.

The UI must not know warehouse credentials or construct SQL against PostgreSQL.

### 3.2 Route and layout responsibilities

| Component | Responsibility | Key touch points |
|---|---|---|
| `/` | Redirect the tab to `/spending`. | SvelteKit navigation |
| `/login` | Login form, generic error display, and return to requested route after authentication. | `session.login()`; `/api/login`; `next` query parameter |
| `(app)/+layout.svelte` | Auth guard, shared header/navigation, refresh action, logout, session-expiry handling, and pending-work prompt. | `session`, `sourceSnapshot`, `pendingAssignments`, `pendingWorkGuard` |
| `(app)/spending/+page.svelte` | Spending filters, pivot display, row/column selections, keyboard navigation, and drill-down. | `spendingAnalytics`, `pivot` helpers, `TransactionList`, pending assignments |
| `(app)/mortgage/+page.svelte` | Weekly mortgage chart/table, chart-point selection, and chart expansion. | `spendingAnalytics`, `mortgage` helpers, `MortgageChart` |
| `(app)/assignments/+page.svelte` | Uncategorised queue, pending-list management, category proposals, and upload. | `pendingAssignments`, assignment API, category and snapshot state |

The app layout owns the only global refresh/navigation/logout guards. A pending assignment is never silently discarded for these actions.

### 3.3 Rendering components and responsibilities

- `TransactionList` owns local drill-down narrative filtering, column sorting, resize widths, and category edits for an aggregate selection.
- `MortgageChart` renders the weekly series and exposes chart-point selection and expansion controls.
- `pending-work` UI is modal state owned by `pendingWorkGuard`; it exposes Upload, Discard, and Cancel outcomes.

Components pass data in by props and emit behavior through callbacks or shared singleton state. Components do not perform API calls or warehouse access directly, except through explicit client modules/store methods.

## 4. Frontend state and domain layer

### 4.1 Session state

`session.svelte.ts` provides the tab's reactive session state:

- `username: string | null`;
- `loaded: boolean`;
- `refresh()` — calls `GET /api/session`;
- `login()` — calls the login API and updates username; and
- `logout()` — calls the logout API and clears username.

The app layout refreshes session state on mount and redirects unauthenticated users to `/login`. The API client globally converts the first unexpected authenticated `401` into a session-expiry action: discard pending work, clear username, and redirect back to the requested route.

### 4.2 Source snapshot state

`sourceSnapshot` is a single tab singleton in `snapshot.svelte.ts`. It owns:

- `data: SourceSnapshot | null`;
- `loading`, `error`, and `commonCategories`; and
- `load()`, which fetches one snapshot and atomically replaces the browser analytics tables only after the fetch and DuckDB import succeed.

A failed refresh leaves `data` unchanged and only updates `error`. A successful refresh:

1. replaces all browser snapshot tables;
2. recomputes common category ranking;
3. sets the new snapshot as authoritative;
4. clears tab-local upload locks; and
5. clears the post-upload “refresh needed” indicator.

Every view may call or observe the shared snapshot, but only the explicit Refresh action initiates loading.

### 4.3 Pending-assignment state

`pendingAssignments` is tab-local state backed by `sessionStorage`, not `localStorage`.

It maintains:

- pending entries keyed by `(recorded_date, narrative, amount)`;
- uploaded-transaction locks keyed by the same identity; and
- a `needsRefresh` flag set after an upload that did not refresh source data.

Revising a pending assignment replaces the category for the existing identity. Duplicate identities are rejected before the API call. Upload success immediately discards the pending list and locks uploaded identities until an authoritative source refresh clears locks. Upload failure leaves every pending entry untouched.

`pendingWorkGuard` is the shared guard used by refresh, navigation, and logout. It has three outcomes:

- **Upload** — uploads pending entries but does not automatically continue the destructive action;
- **Discard** — clears pending entries and proceeds with refresh/navigation/logout; and
- **Cancel** — cancels the destructive action and leaves pending entries intact.

### 4.4 Pure domain interfaces

`pivot.ts` owns pure date, filter, selection, and pivot helpers. Important interfaces include:

- `SpendingRow` — transaction-level fields used throughout browser analytics;
- `SpendingFilters` — person, narrative, reporting mode, inclusive start date, exclusive end date, month selection, and annual-total preference;
- `Period` / `PeriodColumn` — reporting-period metadata;
- `PivotResult` — month/annual columns, category rows, period totals, and grand total;
- `CellSelection` — category plus period key; and
- `TransactionSortState` — sort column and direction.

`parseFilterDate` accepts exact `YYYY-MM-DD` or `dd/MM/YYYY`. It rejects ambiguous and malformed input. `resolveDateRange` ensures `start < end` by clearing the conflicting opposite value.

`pending-assignments.ts` owns the pure identity, upsert, revision, duplicate, and lock helpers. `mortgage.ts` owns mortgage loan-end validation/calculation.

## 5. Browser analytics layer

### 5.1 DuckDB-WASM responsibility

`SpendingAnalytics` owns a private asynchronous DuckDB-WASM database and connection. It replaces source tables from the latest snapshot using transactions, so the browser's in-memory warehouse view changes coherently.

The browser tables mirror the API snapshot:

- `spending`;
- `categories`;
- `mortgage`; and
- `uncategorised`.

The implementation serializes snapshot replacements and queries through an exclusive operation queue. It also excludes income-category rows from the spending and pivot table, while retaining those categories as valid assignment choices.

### 5.2 Analytics interfaces

The spending layer exposes operations at the following semantic boundary:

| Operation | Input | Output | Responsibility |
|---|---|---|---|
| `replaceSnapshot()` | `SourceSnapshot` | completion/error | Transactionally replace browser tables |
| `rankCommonCategories()` | optional date | category names | Rank most frequent categories for the recent six-month window |
| `buildPivot()` | `SpendingFilters`, category names | `PivotResult` | Apply filters and aggregate categories/periods |
| `transactionsForSelection()` | filters, periods, selected cells | `SpendingRow[]` | Resolve exactly which rows contribute to the selection |
| `categories()` | none | category names | Read assignment categories |
| `weeklyMortgageSeries()` | none | `WeeklyMortgagePoint[]` | Generate regular Monday points and carry prior balances forward |

The Spending view and its transaction drill-down both use the same filtered-row logic. This prevents the drill-down from claiming transactions that are not included by the visible aggregate.

### 5.3 Reporting behavior

- Calendar periods bucket by calendar month.
- Mid-month periods begin on the 15th of the start month and end immediately before the next month's 15th.
- Person and narrative filters are case-insensitive for narrative matching.
- The exclusive end date excludes boundary transactions.
- Category rows are alphabetical, and months are chronological.
- Annual columns occur after December when enabled.
- Category totals and period totals are calculated for the currently displayed presentation.
- Income categories are excluded from Spending by Category aggregates.

### 5.4 Mortgage behavior

The weekly series starts at a Monday derived from the first available mortgage date and ends at the latest Monday boundary. Missing Mondays carry forward the latest prior source balance. The table remains based on all source mortgage snapshots and is not filtered by chart-point selection.

`calculateLoanEndDate()` validates source balance/rate/payment inputs and the calculated result. Invalid inputs or results produce no invented date and log diagnostics in the browser console.

## 6. HTTP/API client layer

`api.ts` is the only frontend module that constructs external HTTP requests.

Common behavior:

- sends JSON requests with `credentials: 'include'`;
- includes `Content-Type: application/json`;
- throws low-level response detail for load/upload failures;
- detects authenticated `401` responses; and
- is configured to use `VITE_API_BASE_URL`, defaulting to `http://localhost:8000` in development.

In the container, `VITE_API_BASE_URL` is empty, so browser calls are same-origin and Node proxies `/api/*` to FastAPI.

### 6.1 API contracts

| Method | Route | Auth | Request | Success response |
|---|---|---|---|---|
| `GET` | `/api/health` | No | none | `{ status: "ok" }` |
| `POST` | `/api/login` | No | `{ username, password }` | `{ username }` + signed session cookie |
| `POST` | `/api/logout` | No | none | `{ ok: true }` + deleted session cookie |
| `GET` | `/api/session` | Cookie-optional | none | `{ username: string | null }` |
| `GET` | `/api/snapshot` | Yes | none | `SourceSnapshot` |
| `POST` | `/api/assignments/upload` | Yes | `{ assignments: PendingAssignmentPayload[] }` | `{ uploaded, identities }` |

`SourceSnapshot` contains:

- `is_empty: boolean`;
- `spending: Record[]`;
- `categories: Record[]`;
- `mortgage: Record[]`; and
- `uncategorised: Record[]`.

The API does not expose database connection information or credentials.

### 6.2 Sign/amount boundary

Warehouse spending and uncategorised amounts are represented in the warehouse as negative cash outflows. The backend reverses their sign on outbound snapshot data. The browser therefore receives positive spending values.

Before assignment upload, the browser sends positive display amounts. FastAPI reverses them back to warehouse sign and stores them as negative values. The identity remains `(recorded_date, narrative, amount)`; category is excluded.

### 6.3 Error contract

Snapshot errors are returned as `502` with low-level `detail` text. The UI preserves the previous snapshot and exposes the detail in a refresh alert and browser console where applicable.

Assignment errors are returned as:

- `409` for a duplicate conflict;
- `502` for database/persistence errors; and
- structured `{ message, conflicts }` conflict detail.

Every assignment failure leaves the frontend pending batch intact. Duplicate conflict detail includes existing assignment fields and attempted values where available.

## 7. FastAPI application layer

`main:create_app(config?)` is the composition root. It constructs configuration, authentication, sessions, and route handlers.

### 7.1 Request authentication boundary

- `current_user(request)` reads `chartey_session` and verifies the signed token.
- `require_user(request)` requires a valid account and returns `401` otherwise.
- Health remains intentionally unauthenticated and carries no account or database state.
- Login and logout set/delete an HttpOnly cookie.

The session token is signed and timestamped. The cookie lifetime, Secure flag, and SameSite=Lax behavior are configurable through application configuration.

### 7.2 Route responsibilities

- `/api/login` validates credentials and creates a session.
- `/api/logout` deletes the session cookie.
- `/api/session` reports whether the current cookie resolves to a user.
- `/api/snapshot` forces authentication and loads a coherent source snapshot.
- `/api/assignments/upload` validates Pydantic input, authenticates, normalizes sign, and delegates persistence.

The FastAPI layer does not calculate pivots, filter spending, or build mortgage charts.

## 8. Authentication and configuration layer

`config.py` loads environment configuration once:

- account username to bcrypt-hash mapping;
- account file fallback;
- session secret, lifetime, and cookie Secure flag;
- login rate-limit attempts and window;
- PostgreSQL URL; and
- test-data mode and log level.

Production requires a database URL unless test data is enabled. The configuration module fails startup with clear errors for missing database configuration or invalid values.

`auth.py` contains:

- bcrypt password verification;
- generic login failure text;
- a lightweight in-process rate limiter keyed by username plus client IP; and
- signed expiring session token creation and verification.

The rate limiter is intentionally process-local and is not distributed. It is adequate for a small, single-process household deployment.

Passwords and the session secret are never included in snapshot or SQL diagnostic output.

## 9. Source snapshot layer

`snapshot.py` defines the snapshot data structure and loader.

Real database loading:

1. creates a SQLAlchemy engine from `CHARTEY_DATABASE_URL`;
2. selects a PostgreSQL psycopg2 driver;
3. opens one connection;
4. executes spending, category, mortgage, and uncategorised reads; and
5. returns all four datasets as one `SourceSnapshot`.

The snapshot read is coherent at the application level because all reads occur through one connection and are returned together. SQL bound parameters and statements may be logged through the SQL logging module, never database credentials.

### 9.1 Source tables

| Dataset | Read source | Key fields |
|---|---|---|
| spending | `dev.spending` joined to `dev.spending_type` | date, narrative, negative amount, category, person |
| categories | `dev_staging.category` | name, description |
| mortgage | `dev.mortgage` | repayment date and balances/rate/payment |
| uncategorised | `dev_staging.stg_uncategorised` | date, narrative, amount, category/person/bank/method |

Test mode builds the same shape without opening PostgreSQL. It also includes income and uncategorised fixtures and an invalid mortgage payment to exercise edge paths.

## 10. Assignment persistence layer

`assignments.py` is responsible for assignment identity and atomic persistence.

An identity is:

```text
(recorded_date, narrative, amount)
```

Date parsing accepts ISO and legacy slash-separated values. Amounts are normalized to two decimal places. Database category and assignment ID are never part of identity.

The persistence algorithm is:

1. return an empty result for an empty batch;
2. reject repeated identities in the pending batch before database access;
3. open one SQLAlchemy transaction;
4. read existing assignments matching pending narratives;
5. compare normalized identities;
6. collect all existing-versus-attempted conflicts without inserting; and
7. if conflicts exist, raise and roll back;
8. insert every assignment; and
9. commit only after every insert succeeds.

Any unexpected database exception is surfaced as a low-level upload error and rolls back the entire transaction. Assignment SQL logging emits start/end markers around real upload transactions.

In test mode, `InMemoryAssignmentStore` implements the same identity and duplicate rules without PostgreSQL.

## 11. Container and deployment touch points

### 11.1 Build boundary

The Docker build has two stages:

- build the SvelteKit Node application;
- install the Python backend in a virtual environment; and
- combine the Node build, Node runtime dependencies, Python runtime, and entrypoint in one image.

The frontend API base is intentionally built with an empty default for same-origin container deployments. It does not need to know the final deployment hostname.

### 11.2 Runtime boundary

`entrypoint.mjs` is the single container process owner:

- spawns FastAPI on a loopback-only host/port;
- waits for `/api/health`;
- proxies `/api/*` to FastAPI;
- delegates all other requests to the SvelteKit Node handler;
- optionally terminates HTTPS from a certificate/key pair; and
- warns but continues in plain HTTP when TLS configuration is absent.

`deployment-config.mjs` resolves certificate/key pairing and external port:

- TLS requires both certificate and key; one-only configuration is rejected;
- default plain HTTP port is 8080;
- default HTTPS port is 8443; and
- `CHARTEY_PORT` overrides the default.

Backend environment variables pass unchanged to the supervised FastAPI process. A skip-backend-spawn option allows externalized development/test arrangements.

## 12. Refresh, upload, and navigation invariants

These invariants hold across views:

1. A source snapshot is shared by all authenticated views.
2. First view load fetches once; navigation does not independently refresh.
3. Only an explicit or successful guard-led refresh replaces snapshot data.
4. Failed refresh preserves the previous snapshot and pending assignments.
5. Refresh, navigation, and logout require an Upload/Discard/Cancel decision when pending work exists.
6. Upload never performs an automatic source refresh.
7. Successful upload clears pending entries and marks the page stale until an explicit refresh.
8. Successful refresh is authoritative and clears local locks and stale indicators.
9. Session expiry discards pending work and returns to login to prevent cross-state continuation.
10. Assignment locks are local to the current browser tab and do not attempt cross-tab synchronization.

## 13. Security and operational boundaries

- Browser users only receive raw reporting rows and assignment categories, never SQL credentials or secrets.
- CORS is used for separate development origins; same-origin proxying makes CORS unnecessary in the container.
- Session cookies are HttpOnly and optionally Secure; sessions are not stored in browser JavaScript.
- Login failures are generic and timing is masked for unknown usernames.
- Login attempts are rate-limited in each application process.
- Assignment conflict and persistence errors expose technical detail intentionally for diagnostics, but must never include credentials.
- Snapshot and assignment SQL logging excludes credentials and includes assignment transaction markers.
- The real database account is required to have read access plus write access only to `ingest.transaction_assignment`.
- HTTPS is optional for private-network recovery but must be explicitly configured for a transport-secured deployment.

## 14. Testing boundaries

The codebase separates testable concerns:

- pure pivot/date/selection/identity/mortgage helpers use frontend unit tests;
- Svelte state modules use browser unit tests and end-to-end fixtures;
- FastAPI routes and authentication use backend unit/integration tests;
- assignment duplicate and transaction behavior is tested with test-data and an optional disposable PostgreSQL fixture;
- Playwright exercises the complete browser workflow against separate dev servers; and
- container smoke tests verify HTTP/HTTPS, proxying, authentication, and the packaged views.

Any change to a boundary contract should update the corresponding API types, backend Pydantic model, frontend state behavior, and relevant tests together.
