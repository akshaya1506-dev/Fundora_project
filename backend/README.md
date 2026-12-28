# Fundora C++17 REST API Backend

Zero-dependency C++17 HTTP/JSON server providing authentication, community funds CRUD/archive, contributions, expenses, reports, CSV export, and SHA-256 hash-chain audit verification.

## Build & Run

```bash
cd Source-Code/backend
cmake -B build
cmake --build build --config Release
./build/fundora_server 8080
```

*(On Windows MSVC, run `.\build\Release\fundora_server.exe 8080`.)*

## Endpoints

| Method | Path | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/v1/health` | Service health check |
| `POST` | `/api/v1/auth/register` | Register a new user & issue session token |
| `POST` | `/api/v1/auth/login` | Authenticate user (constant-time salted SHA-256) |
| `POST` | `/api/v1/auth/logout` | Invalidate Bearer session token |
| `GET` | `/api/v1/auth/me` | Fetch active user from Bearer token |
| `GET` | `/api/v1/funds` | List all community funds |
| `GET` | `/api/v1/funds/{id}` | Get a single fund |
| `POST` | `/api/v1/funds` | Create a new community fund |
| `PUT` | `/api/v1/funds/{id}` | Update fund details |
| `POST` | `/api/v1/funds/{id}/archive` | Archive a fund |
| `POST` | `/api/v1/funds/{id}/restore` | Restore an archived fund |
| `GET` | `/api/v1/contributions` | List all contributions |
| `POST` | `/api/v1/contributions` | Record a contribution & update fund balance |
| `GET` | `/api/v1/expenses` | List all expenses |
| `POST` | `/api/v1/expenses` | Record an expense & update fund balance |
| `GET` | `/api/v1/reports/summary` | Aggregate summary report |
| `GET` | `/api/v1/reports/monthly` | Monthly inflow/expense/net report |
| `GET` | `/api/v1/reports/csv` | Export CSV ledger report |
| `GET` | `/api/v1/audit/verify` | Verify SHA-256 hash-chain integrity |
