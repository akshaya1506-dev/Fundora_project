# Fundora — Community Fund Transparency

**Fundora** is a local community fund transparency application built with a **Flutter (Dart)** frontend and a zero-dependency **C++17** REST API backend. It centralizes community fund management, contributions, expenses, hash-linked transaction records, fund comparison, reports, and notifications inside a responsive navy blue, white, and light blue interface.

---

## 1. Application Name

**Fundora** (`Community Fund Transparency`)

- **Domain:** Local Community
- **Package Name (`pubspec.yaml`):** `fundora`
- **Version:** `1.0.0+1`
- **Source Template:** [SOCS-Elite-WR-2027/Common-Template](https://github.com/SOCS-Elite-WR-2027/Common-Template.git)
- **Project Repository:** [akshaya1506-dev/Fundora_project](https://github.com/akshaya1506-dev/Fundora_project)

---

## 2. Application ID

The actual Android Application ID configured in `android/app/build.gradle.kts` is:

```kotlin
namespace = "com.example.fundora"
applicationId = "com.example.fundora"
```

> **Note:** Release builds currently use Flutter's debug signing configuration (`signingConfigs.getByName("debug")`) for local testing and college demonstration. Configure a production keystore and a unique domain-owned `applicationId` before publishing to an app store.

---

## 3. Application Features

### Implemented Flutter Frontend Screens & Widgets
1. **Login & Authentication** (`lib/screens/login_screen.dart`, `lib/services/auth_service.dart`) — Email/password validation, salted SHA-256 hashing (`lib/core/utils/hash_helper.dart`), constant-time hash comparison, temporary lockout (30s after 5 failed attempts), CSPRNG session tokens, and Remember Me session expiration (24h standard / 30d remembered).
2. **Create Account / Sign Up** (`lib/screens/register_screen.dart`) — Member registration with name, email, community name, password confirmation, and validation.
3. **Home Page & Dashboard** (`lib/screens/dashboard_screen.dart`) — Summary KPI cards, balance overview, quick actions, and navigation shortcuts.
4. **Unique Modern UI Design** (`lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`) — Navy blue (`#0B2144` / `#071426`), white (`#FFFFFF`), and light blue/sky (`#38BDF8` / `#E0F2FE`) palette with light & dark modes, rounded cards, gradients, and smooth transitions (`animated_fade_slide.dart`, `loading_overlay.dart`).
5. **Left Sidebar Navigation** (`lib/widgets/app_sidebar.dart`, `lib/widgets/app_shell.dart`) — Collapsible sidebar on tablet/desktop screens and responsive drawer menu below `768px`.
6. **Community Fund Management** (`lib/screens/funds_screen.dart`, `lib/screens/fund_detail_screen.dart`) — View, manage, and inspect individual community funds.
7. **Contributions Management** (`lib/screens/contributions_screen.dart`) — Track and manage incoming community member contributions.
8. **Expense Tracking** (`lib/screens/expenses_screen.dart`) — Record and review outgoing expenses, vendors, and receipt references.
9. **Transaction History / Ledger** (`lib/screens/ledger_screen.dart`, `lib/widgets/verification_badge.dart`) — Unified chronological ledger with hash-linked verification badges.
10. **Fund Comparison** (`lib/screens/fund_comparison_screen.dart`) — Side-by-side comparison of community fund transparency and metrics.
11. **Reports and Analytics** (`lib/screens/reports_screen.dart`, `lib/widgets/analytics_charts.dart`) — Visual charts and financial summaries.
12. **Notifications** (`lib/screens/notifications_screen.dart`) — Categorized updates for contributions, expenses, fund updates, and announcements.
13. **Activity History** (`lib/screens/activity_history_screen.dart`) — Chronological record of user and fund activity.
14. **User Profile** (`lib/screens/profile_screen.dart`) — Displays authenticated user details and community membership.
15. **Settings & Theme/Role Controls** (`lib/screens/settings_screen.dart`) — Light/dark theme toggle, account/role information, and settings controls.
16. **Logout Functionality** (`lib/widgets/app_shell.dart`, `lib/services/auth_service.dart`) — Confirmation dialog that invalidates the active session token and returns to the login screen.
17. **Search & Filters** (`lib/screens/global_search_screen.dart`, `lib/widgets/filter_toolbar.dart`) — Cross-screen search and reusable filter toolbar.
18. **Responsive Android Interface** (`lib/widgets/responsive_layout.dart`) — Adapts layout smoothly across phone, tablet, and desktop/web viewports.

### Implemented C++17 Backend & Persistence
19. **C++17 REST API Server** (`backend/src/main.cpp`, `backend/src/ledger_engine.cpp`, `backend/src/hash_chain.cpp`, `backend/src/json_util.hpp`) — Zero-dependency HTTP/JSON server with CORS headers, Bearer token authentication, fund CRUD/archive/restore, contributions, expenses, transactions, notifications, reports, CSV export, and SHA-256 hash-chain audit verification.
20. **Persistent Database Storage** (`backend/src/database.cpp`, `backend/data/*.tbl`, `backend/data/schema.sql`) — Atomic write tab-escaped flat-file tables (`users.tbl`, `funds.tbl`, `contributions.tbl`, `expenses.tbl`, `transactions.tbl`, `notifications.tbl`, `meta.tbl`) accompanied by a SQLite 3 / PostgreSQL-compatible relational schema.

### Current Integration Notes (Verified Against Source Code)
- The **Flutter frontend** currently operates offline-first using in-memory `AuthService` and seeded sample data (`lib/database/seed_data.dart`).
- The following Flutter files are currently **comment-only stubs** awaiting full HTTP client/repository wiring to the C++ backend:
  - `lib/core/constants/app_constants.dart`
  - `lib/database/local_database.dart`
  - `lib/services/cpp_backend_service.dart`
  - `lib/services/fund_service.dart`
  - `lib/services/audit_service.dart`
  - `lib/screens/add_transaction_sheet.dart`
  - `lib/screens/create_proposal_sheet.dart`
  - `lib/screens/transaction_detail_screen.dart`
  - `lib/screens/proposal_detail_screen.dart`
- `test/widget_test.dart` still contains the default Flutter counter template test and needs to be replaced with Fundora widget tests.

---

## 4. End Users

1. **Community Members** — Register/log in, view community fund balances, track contributions and expenses, compare funds, inspect the hash-linked ledger, search records, and stay informed via notifications.
2. **Administrators** — Create, update, archive, and restore community funds; record verified contributions and expenses; manage settings and user roles; export CSV ledger reports; and verify hash-chain audit integrity.
3. **Project Evaluators** — Review the mobile UI/UX, inspect code quality across Flutter and C++, test authentication/navigation flows, inspect the database schema and REST API endpoints, and verify the built Android APK.

---

## 5. Technical Flow

### Architecture Overview

```text
+-----------------------------------+
|      Flutter (Dart) Frontend      |
|  - Screens (Dashboard, Funds,     |
|    Contributions, Expenses, etc.) |
|  - Widgets (AppShell, Sidebar,    |
|    Charts, Filters, Badges)       |
|  - Local AuthService & Seed Data  |
+-----------------+-----------------+
                  |  HTTP / JSON (planned via cpp_backend_service.dart)
                  |  Authorization: Bearer <token>
                  v
+-----------------------------------+
|      C++17 REST API Backend       |
|  - Default: http://127.0.0.1:8080 |
|  - main.cpp (TCP socket HTTP/1.1) |
|  - ledger_engine.cpp (business    |
|    logic & session management)    |
|  - hash_chain.cpp (SHA-256 chain) |
+-----------------+-----------------+
                  |  Atomic file writes (tmp -> rename)
                  v
+-----------------------------------+
|     Persistent Data Storage       |
|  - backend/data/*.tbl             |
|    (users, funds, contributions,  |
|     expenses, transactions,       |
|     notifications, meta)          |
|  - Reference SQL schema:          |
|    backend/data/schema.sql        |
+-----------------------------------+
```

### Actual C++ Backend API Endpoints (`backend/src/main.cpp`)

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/v1/health` | Service health check (`ok`, `service`, `version`) |
| `POST` | `/api/v1/auth/register` | Register a new user and issue session token |
| `POST` | `/api/v1/auth/login` | Authenticate user (constant-time salted SHA-256) |
| `POST` | `/api/v1/auth/logout` | Invalidate Bearer session token |
| `GET` | `/api/v1/auth/me` | Fetch active user from Bearer token |
| `GET` | `/api/v1/funds` | List all community funds |
| `GET` | `/api/v1/funds/{id}` | Get a single community fund |
| `POST` | `/api/v1/funds` | Create a new community fund |
| `PUT` / `PATCH` | `/api/v1/funds/{id}` | Update fund details |
| `POST` | `/api/v1/funds/{id}/archive` | Archive a community fund |
| `POST` | `/api/v1/funds/{id}/restore` | Restore an archived fund |
| `GET` | `/api/v1/contributions` | List all contributions |
| `POST` | `/api/v1/contributions` | Record a contribution and update fund balance |
| `GET` | `/api/v1/expenses` | List all expenses |
| `POST` | `/api/v1/expenses` | Record an expense and update fund balance |
| `GET` | `/api/v1/transactions` | List unified ledger transactions |
| `GET` | `/api/v1/notifications` | List notifications |
| `POST` | `/api/v1/notifications/{id}/read` | Mark a notification as read |
| `GET` | `/api/v1/reports/summary` | Aggregate summary report |
| `GET` | `/api/v1/reports/monthly` | Monthly inflow/expense/net report |
| `GET` | `/api/v1/reports/csv` | Export CSV ledger report |
| `GET` | `/api/v1/audit/verify` | Verify SHA-256 hash-chain integrity |

### End-to-End Application Workflow
1. **Launch:** App displays `FundoraLoadingScreen` briefly and checks `AuthService.currentSession`.
2. **Authentication:** Unauthenticated users land on `LoginScreen` (with navigation to `RegisterScreen`). Valid login/registration creates a session token and opens `AppShell`.
3. **Navigation:** Users move through Dashboard, Global Search, Funds, Contributions, Expenses, Transactions/Ledger, Reports, Activity History, Notifications, Profile, and Settings via `AppSidebar`.
4. **Data & Transparency:** Every contribution and expense updates balances and links into the SHA-256 hash chain for tamper-evident audit checks (`/api/v1/audit/verify`).
5. **Logout:** Selecting **Log Out** opens a confirmation dialog, clears the active session, and returns to `LoginScreen`.

---

## Technology Stack

- **Frontend:** Flutter (Dart SDK `>=3.3.0 <4.0.0`), Material Design
  - Packages (`pubspec.yaml`): `crypto: ^3.0.5`, `http: ^1.2.2`, `flutter_lints: ^4.0.0`
- **Backend:** C++17 (standard library + Winsock2 on Windows / POSIX sockets on Linux/macOS), CMake
- **Database:** Tab-escaped persistent `.tbl` files (`backend/data/`) + SQLite 3 / PostgreSQL-compatible `backend/data/schema.sql`
- **Android Build:** Gradle Kotlin DSL (`compileSdk = flutter.compileSdkVersion`, Java 17)

---

## Installation Requirements

- **Flutter SDK** (Dart `>=3.3.0 <4.0.0`)
- **Android Studio / Android SDK** (for running on emulator/device and building APKs)
- **CMake & C++17 compiler** (MSVC on Windows, GCC/Clang on Linux/macOS) to rebuild the backend
- **Git**

---

## Setup Instructions

### Safely Cloning the Common Template (if needed)
If you need to clone the original template without overwriting existing work, clone into a **new** folder name:

```powershell
git clone https://github.com/SOCS-Elite-WR-2027/Common-Template.git Fundora-Template
```

### Installing Flutter Dependencies
From the project directory containing `pubspec.yaml`:

```powershell
flutter pub get
```

---

## How to Run the Application

### 1. Run the C++17 Backend
On Windows (using the prebuilt executable or rebuilding with CMake):

```powershell
cd backend
cmake -B build
cmake --build build --config Release
.\build\Release\fundora_server.exe 8080
```

> **Note:** `backend/src/main.cpp` currently initializes `LedgerEngine` with the path `c:\Fundora\Common-Template\Source-Code\backend\data`. Update this path (or pass a relative path) if running the server from a different directory.

Verify the backend health endpoint:

```powershell
curl http://127.0.0.1:8080/api/v1/health
```

### 2. Run the Flutter Frontend
From the repository root:

```powershell
flutter run            # Connected Android device / emulator
flutter run -d chrome --web-port=8080
```

---

## How to Build the Android APK

```powershell
flutter build apk --release
```

The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

A prebuilt release APK (`app-release.apk`, 50,823,249 bytes / ~48.5 MiB) is also included at the root of this repository for convenient demonstration and installation:

```powershell
adb install -r app-release.apk
```

---

## GitHub Repository Information

- **Repository URL:** [https://github.com/akshaya1506-dev/Fundora_project](https://github.com/akshaya1506-dev/Fundora_project)
- **Default Branch:** `main`
- **Included Artifacts:** Complete Flutter source (`lib/`, `android/`, `web/`, `assets/`, `test/`), C++17 backend (`backend/`), SQL schema (`backend/data/schema.sql`), and release APK (`app-release.apk`).
