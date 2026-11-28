# 01: Authenticated application shell and source snapshot

**What to build:** A runnable Chartey application that authenticates configured household accounts, loads one coherent source snapshot from PostgreSQL, and presents a shared authenticated shell for all reporting views.

**Blocked by:** None

**Status:** ready-for-agent

## Required architecture

- The backend is FastAPI/Python and is deliberately limited to authentication, session handling, snapshot loading, and assignment upload.
- The Svelte/SvelteKit web layer must use DuckDB-WASM for reporting analysis. DuckDB-WASM is a mandatory implementation choice, not optional, and later frontend issues must replace snapshot data into browser-side tables before querying it.
- Keep database credentials and raw SQL access out of the browser.
- Package-time and runtime configuration must come from environment variables; never hard-code household credentials or warehouse values.

## Acceptance criteria

- [ ] The application boots with the repository's documented development workflow and exposes Spending by Category, Mortgage Progress, and Assignments navigation in an authenticated shell.
- [ ] Static household accounts are configured as username to bcrypt-hash mappings. `CHARTEY_ACCOUNTS_FILE` may be used when shell/environment quoting makes inline hashes unsafe.
- [ ] Login uses generic invalid-credential feedback for unknown users and wrong passwords; unknown-user verification must not reveal username existence through the response or materially obvious timing behavior.
- [ ] Login failure is lightly rate-limited by a configurable in-process attempt count and time window. The defaults may remain five attempts in sixty seconds unless requirements supersede them.
- [ ] A successful login creates a signed, expiring persistent session cookie. It is HttpOnly, uses configurable lifetime (default thirty days), configurable Secure behavior, and SameSite=Lax.
- [ ] Logout invalidates the browser session and removes the active user's shell state.
- [ ] `GET /api/session` reports the active username or null without leaking authentication internals.
- [ ] `GET /api/snapshot` is authenticated and returns the full source snapshot: spending, categories, mortgage, and uncategorised transactions in one logical load.
- [ ] A real snapshot read opens one database connection and reads all required source datasets together. A snapshot read failure is returned as a low-level, actionable API error rather than silently returning partial data.
- [ ] Test-data mode loads a disposable in-memory snapshot and must not call `create_engine()` or open a database connection. It is suitable for local development and browser tests.
- [ ] The browser API client sends credentials/cookies and never receives or stores database credentials.
- [ ] The shared app layout shows the current username and Login or Logout action. An unauthenticated user is redirected to login and, after login, returned to the originally requested authenticated route.
- [ ] Empty source data is distinguishable from loading and error states. Views show an explicit “No data is available”-style empty result.
- [ ] Source snapshot rows and category metadata are inserted into mandatory DuckDB-WASM tables in a coherent snapshot replacement operation before any view executes analysis.
- [ ] At least the login, logout, session, authenticated snapshot, unauthenticated redirect, and test-data safety behavior has automated coverage.

## Implementation notes from implementation review

- The browser must not use independent page-level snapshot copies. Use one shared reactive snapshot store/singleton and replace its data only on a successful load or explicit refresh.
- Navigation between views must not refetch or replace the snapshot merely by mounting a page.
- A failed snapshot load must not erase previously loaded data. First-load errors may replace the empty view with an error; later refresh failures are handled by the refresh workflow in issue 07.
- The thin API client is the only browser module that should construct external API URLs and interpret HTTP status codes.
- CORS may be used for separate development servers, but the packaged container should serve frontend and `/api/*` as one origin through a proxy.

## Verification

- Backend tests cover configuration, bcrypt authentication, generic failures, rate limiting, signed tokens, snapshot loading, and test-data database safety.
- Frontend browser tests cover login redirect, successful login, navigation, username display, logout, snapshot empty states, and credential/session behavior.
- Run the smallest relevant test set before broad guardrails.
