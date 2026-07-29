# WeSureTask — Payroll Management App

A production-quality iOS payroll management application built with **SwiftUI**, **MVVM + Clean Architecture**, and **Core Data**, working **100% offline** with zero third-party dependencies.

---

## Project Overview

WeSureTask lets a business create payroll runs, each containing any number of employees with their wages and tax-exemption status. The app calculates taxes and net pay per employee, aggregates payroll totals, and persists everything locally so it survives app restarts — while a mock network layer simulates syncing with a remote payroll service.

## Architecture

The app follows **MVVM** with a **Repository pattern**, **protocol-oriented dependency injection**, and a clear separation of layers:

```
┌──────────────────────────────────────────────────┐
│  Views (SwiftUI)                                 │
│  PayrollList · CreatePayroll · PayrollDetail     │
└───────────────────────┬──────────────────────────┘
                        │ @Published state
┌───────────────────────▼──────────────────────────┐
│  ViewModels (@MainActor, ObservableObject)       │
└───────────────────────┬──────────────────────────┘
                        │ PayrollRepositoryProtocol
┌───────────────────────▼──────────────────────────┐
│  PayrollRepository (offline-first sync)          │
├────────────────┬─────────────────────────────────┤
│ NetworkService │  PayrollLocalStore              │
│ Protocol       │  Protocol                       │
│ (MockNetwork-  │  (CoreDataManager →             │
│  Service)      │   PersistenceController)        │
└────────────────┴─────────────────────────────────┘
```

Key principles applied:

- **Dependency Injection** — constructor injection everywhere; `AppDependencyContainer` is the single composition root. No view model ever instantiates its own dependencies.
- **Protocol-Oriented Programming** — the repository depends on `NetworkServiceProtocol` and `PayrollLocalStoreProtocol`, making every layer independently mockable.
- **SOLID** — single-responsibility types, protocol abstractions for inversion of control, and small, focused extensions.
- **No business logic in Views** — all calculations live in `TaxCalculator`; all formatting lives in `CurrencyFormatter` / `DateFormatter` extensions.
- **Single singleton** — only `PersistenceController.shared` (the Core Data stack), per Apple convention.

## Folder Structure

```
WeSureTask/
├── Application/          # App entry point + composition root (DI container)
├── Models/               # Employee, Payroll, AppError (value types, Codable)
├── ViewModels/           # One view model per screen
├── Views/
│   ├── PayrollList/      # Screen 1: list, row, empty state
│   ├── CreatePayroll/    # Screen 2: form + employee card
│   ├── PayrollDetail/    # Screen 3: breakdown + summary
│   └── Components/       # PrimaryButton, SummaryCard, ToastView
├── Repositories/         # PayrollRepository + protocol
├── Networking/           # NetworkServiceProtocol + MockNetworkService
├── Persistence/          # Core Data stack, model, entities, manager
├── Utilities/            # TaxCalculator, formatters, haptics
├── Extensions/           # View helpers (keyboard, toast)
└── Resources/            # Asset catalog

WeSureTaskTests/          # Unit tests + test doubles
```

## How to Run

1. Open `WeSureTask.xcodeproj` in **Xcode 16 or later**.
2. Select the **WeSureTask** scheme and any iPhone simulator (iOS 17.0+).
3. Press **⌘R** to run, or **⌘U** to run the unit tests.

No configuration, API keys, or package resolution required.

## Features

### Screen 1 — Payroll List
- Every payroll row shows the creation date, employee count, and total amount.
- Pull-to-refresh, loading indicator, error alerts, and a friendly empty state.
- Search payrolls by date, sort newest/oldest, swipe-to-delete with a confirmation dialog, and a toast after saving.
- `NavigationStack`-based navigation to details.

### Screen 2 — Create Payroll
- Add unlimited employee cards; delete any card before saving.
- Each card has a name field, a decimal-pad wages field, and a tax-exempt toggle.
- Inline validation on every field; **Save is disabled** until every employee is valid and at least one exists.
- Keyboard toolbar with a **Done** button, correct keyboard dismissal, live running total, and haptic feedback.

### Screen 3 — Payroll Detail
- Per-employee breakdown: name, total wages, taxes, and net pay (with an "Exempt" badge where relevant).
- Payroll Summary card: Total Wages, Total Taxes, and Total Net.
- **The Total Taxes row is hidden when total taxes equal zero.**

## Offline Support

The app is **offline-first**:

- Core Data is the source of truth; the UI always reads from the local store.
- Saves and deletes commit locally first, then sync to the (mock) remote service on a best-effort basis — a network failure never loses data.
- On fetch, the repository performs a two-way sync: remote-only payrolls are cached locally, local-only payrolls are pushed up.
- Everything survives killing and relaunching the app.

## Tax Logic

Implemented entirely in `TaxCalculator`:

| Condition                                | Tax          |
|------------------------------------------|--------------|
| wages > 1,000 **and** not exempt          | wages × 5%   |
| wages ≤ 1,000 **or** exempt               | 0            |

- `net = wages − tax`
- Payroll totals are the sums of each employee's wages, taxes, and net.

## Testing

23 unit tests (⌘U) covering:

- **TaxCalculator** — the 1,000 boundary (exactly 1,000 → no tax; 1,000.01 → taxed), exemption in all wage ranges, 5% rate, zero wages, and aggregations.
- **Payroll calculations** — computed totals, Codable round-trip, empty payroll, and a 10,000-employee payroll.
- **PayrollRepository** — save/fetch/delete round-trips against a real in-memory Core Data stack, offline fallback when the network fails, and two-way sync (remote→local caching, local→remote push) using spy/failing test doubles.

## Screenshots

| Payroll List | Create Payroll | Payroll Detail |
|--------------|----------------|----------------|
| _placeholder_ | _placeholder_ | _placeholder_ |

## Future Improvements

- Edit an existing payroll and individual employees.
- Real backend integration (the `NetworkServiceProtocol` seam is already in place) with conflict resolution and background sync.
- `NSPersistentCloudKitContainer` for cross-device sync.
- Localization of currency, dates, and strings for additional locales.
- Snapshot/UI tests for the three screens.
- Export payrolls to PDF/CSV.
- Configurable tax rules (rates, thresholds, brackets) driven by a policy object.
