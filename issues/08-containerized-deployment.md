# 08: Containerized deployment and operational hardening

**What to build:** A deployable single-container Chartey package with configurable database/authentication/transport/deployment settings, operational diagnostics, guardrails, and a real browser smoke test.

**Blocked by:** 01: Authenticated application shell and source snapshot; 02: Spending pivot and reporting filters; 03: Transaction drill-down and pivot selection; 04: Mortgage progress view; 05: Pending category assignment workflow; 06: Atomic assignment upload and duplicate handling; 07: Authoritative refresh and pending-work protection

**Status:** ready-for-agent

## Required architecture

- Frontend and backend remain in one deployable container image, but may run as separate processes inside that image.
- The Node/SvelteKit process is the only externally exposed process. It serves the frontend, terminates optional HTTPS, proxies `/api/*`, and supervises the loopback-only FastAPI process.
- Python/FastAPI remains loopback-only and never listens as a publicly exposed container interface.
- DuckDB-WASM remains mandatory in the browser; containerization must not move reporting aggregation back to Python or Node.

## Container runtime

- [ ] Use the Node/SvelteKit adapter-node build in a production runtime.
- [ ] Install/start FastAPI in the same image and supervise it through a documented entrypoint.
- [ ] Wait for FastAPI `/api/health` before declaring the container ready.
- [ ] `/api/health` is unauthenticated and carries no account/database details.
- [ ] The external Node process supports HTTP and optional HTTPS on configurable ports.
- [ ] HTTP defaults to port 8080 and HTTPS defaults to 8443 unless `CHARTEY_PORT` overrides it.
- [ ] When both TLS certificate and key files are supplied, terminate HTTPS using them.
- [ ] If exactly one TLS file is supplied, fail startup with a clear configuration error.
- [ ] If neither is supplied, remain operational and print a prominent repeated warning that transport is plain HTTP and must not be exposed to an untrusted network.
- [ ] The browser API base is same-origin in container builds, while separate development servers may use `VITE_API_BASE_URL`.

## Configuration and secrets

- [ ] Database URL, account hashes/account file, session secret/lifetime/cookie secure setting, and rate-limit settings come from environment variables.
- [ ] Database credentials and passwords are never hard-coded or returned to the browser.
- [ ] `CHARTEY_LOG_LEVEL` controls backend logging with clear validation.
- [ ] Deployment destination is always explicit; no IP or hostname may be final-target hard-coded.
- [ ] A deploy environment file may contain secrets and must never be committed or embedded in application source.
- [ ] Docker/Podman bind-mounted certificate/account files support the host runtime's permission/relabel requirements and are documented.

## SQL and transaction diagnostics

- [ ] Log every SQL statement issued by any application component to application/container console output.
- [ ] In SQLAlchemy/PostgreSQL paths, log SQL text and bound parameters; never log credentials or secret connection URL fields.
- [ ] Assignment-upload transaction SQL must be bracketed in the log by a blank line, then exactly:

```text
#### TRANSACTION ASSIGNMENT UPLOAD START
```

  followed by the transaction SQL/parameters, and ended with:

```text
#### TRANSACTION ASSIGNMENT UPLOAD END
```

- [ ] Markers surround the transaction attempt and remain identifiable even if the transaction rolls back.
- [ ] Docker/Podman `logs` exposes or makes the SQL stream directly accessible with no separate external logging dependency.
- [ ] Snapshot SQL and assignment SQL are both logged; test-data mode performs no real SQL and therefore has no real warehouse SQL to log.

## Deployment script

- [ ] Build and run workflows are documented for disposable test data and production-style settings.
- [ ] Deployment transfers the image over SSH/Podman/Docker tooling without a registry requirement and accepts an explicit target argument or environment variable.
- [ ] The deploy script copies its secret environment file to the target with appropriate permissions and restarts the named container.
- [ ] The deploy script polls `/api/health` and reports success/failure.
- [ ] Document the Podman SELinux `:Z` requirement if applicable.

## Verification and guardrails

- [ ] A smoke script builds the image and runs one plain HTTP container plus one HTTPS container with a generated certificate.
- [ ] The HTTP run asserts the missing-TLS warning.
- [ ] The container smoke Playwright test logs in through the real UI, verifies all three views, performs an assignment/category upload workflow, and logs out.
- [ ] Guardrails run backend lint/unit/integration tests, frontend lint/type/unit tests, secret safety checks, and a database-connection safety check.
- [ ] Integration tests use only the disposable local Postgres fixture, never the real home warehouse.
- [ ] Guardrails fail on unexpected Svelte/Python/lint errors and do not weaken checks by broadly suppressing diagnostics.
- [ ] SQL logging, including assignment start/end markers, has implementation tests or smoke/log assertions.

## Implementation review findings to preserve

- Build one image rather than compose or two externally accessible containers.
- Keep the deployment destination configurable and never bake a dev host as final production.
- Preserve browser-console and UI visibility of low-level refresh/upload errors where the application spec requires diagnostics.
- Preserve the in-container loopback proxy and same-origin `/api/*` behavior.
