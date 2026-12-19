# Implementation Plan: Payments analytics and CSV downloads

**Branch**: `089-payments-csv-downloads` | **Date**: 2026-12-18 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/089-payments-csv-downloads/spec.md`. It closes mictlanix/mbe-roadmap#99 and #105 and is part of mictlanix/mbe-ui#233.

## Summary

Specs 054/055's Pagos gains a payments summary, drill-down and export. A new Descargas CSV screen joins the Análisis group. The drill-down gains the `payments` kind, and Reportes gains two groups.

- **Pagos** (`/sales/payments`):
  - **KPI row:** Pagos (count), Cobrado and Reembolsos pagados from one analytics query over the list's period (research R2).
  - **Paged group:** each payment method's (or, with "Resumen por: Sucursal", each branch's) collected amount and count.
  - **Caption:** names list filters the summary can't apply (Verificación, the search box), the branch-only summary for a Payments Editor reader without 101, and that the summary counts money received as the cash cut does.
  - **No period:** the summary area reads "Elige un periodo para ver el resumen".
  - **Drill-down:** tiles open the `payments` detail (`collected` or `paid_out`), with CustomerPayments read (8).
  - **Exportar…:** every payment class matching the list, offered with a period and only when every active filter is expressible.
  - **Vendedor:** not built; the list route lacks the filter (R6, requested in R14).
- **Drill-down** (085): the `payments` kind gains columns, its read check (8) and row links to the payment.
- **Explorar** (086): `collected`, `payments`, `refunds_paid_out` and `store_credit_issued` cells open the `payments` detail (added by planning, see Spec changes).
- **Descargas CSV** (`/analytics/downloads`, new, gate 113): one range and branch, three file cards (Ventas `lines`, Pagos `payments`, Compras `purchases`, each shown with its rights), and Exportaciones recientes from 085's tracker (this session's jobs) with Descargar and Repetir.
- **Reportes:** groups Pagos recibidos (two entries to Pagos) and Descargas (one entry).

**The probe changed the spec in five places**, corrected in it (see Spec changes).

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47.7

**Primary Dependencies**: Riverpod 3 (generator), go_router (ShellSafeGoRouter), freezed, the generated `mbe_api_client` (built_value, dio), 085's analytics foundation (drill-down, export dialog, `ExportTracker`, file saver), 086's Reportes, 088's `ScreenTarget` needs.

**Storage**: none (online-only, §VII).

**Testing**: `flutter test` (unit, widget, golden), `test/integration/*_live_test.dart` against the dev server, `integration_test/` on macOS.

**Target Platform**: macOS, web, iOS, Android; back office.

**Project Type**: Flutter app, feature-first.

**Performance Goals**: the summary is one request per filter change; the server caches answers for 3 minutes.

**Constraints**: every figure from the server; rights mean absent; phone width and the largest text size; one vertical scroll per screen.

**Scale/Scope**: two screens touched or added (Pagos, Descargas CSV), one drill-down kind, five Reportes entries.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | **Sales:** the payments summary repository, provider and the Pagos changes stay in `lib/features/sales`; they import the drill-down path builder and export types from analytics' public files (as 088's accounts did). **Analytics:** Descargas CSV, the `payments` drill-down kind and the tracker change live in `lib/features/analytics`. No analytics → sales import is added (detail_columns already imports `payment_link_providers`). |
| **II. Riverpod** | Pass | The summary provider is autoDispose, keyed by a `PaymentsSummaryKey` without page or sort. The tracker stays keepAlive (085). |
| **III. Contract-driven API** | Pass | **Calls:** only the generated `AnalyticsApi`. **DTOs:** mapped to freezed entities. **Errors:** existing codes and routes (R10). **Server gaps:** one mbe-api issue (R14), never patched on the client. |
| **IV. Deny-by-default RBAC** | Pass | Every piece is absent without its right (R9); Descargas has its own route gate (113) ahead of the Análisis prefix gate. |
| **V. Material 3 / formatting** | Pass | **Components:** `CatalogFilterBar`, `showCatalogFilterSheet`, `KpiTileRow`/`KpiTileGroup`, `DataTableView`, `CatalogEntityPicker`, `ErrorBanner`, `ListMessageView`, 085's export pieces and date-range field. **Formatting:** money through `formattersProvider`, dates and ids mono, method names through `paymentMethodLabel`. |
| **VI. List and record surface** | Pass | Pagos stays a list with one KPI row; the "Resumen por" facet is in the panel; Exportar… is in the filter row; app-bar actions stay empty. Descargas CSV is one vertical scroll with its range at the top. |
| **VII. Online-only** | Pass | Nothing is cached; recent exports are the session's tracker. |

**Post-design re-check (after Phase 1):** Pass.
- **Additive changes to shared types:** `ExportTracker` gains `sourceOf(id)`; `ReportGroup` gains `pagos` and `descargas`; `kMeasureDetail` gains four entries; `canOpenDetail` and the detail columns gain `payments`; `NavBranch` gains index 49.
- **Every switch site is updated:** `canOpenDetail`, `detail_columns`, `reportGroupTitle`, `_routeGate`, the nav tree and `StatefulShellRoute` branches.

## Project Structure

### Documentation (this feature)

```text
specs/089-payments-csv-downloads/
├── spec.md
├── plan.md              # this file
├── research.md          # R1–R14 (probe, decisions, mbe-api request)
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── ui-contract.md
│   └── repository.md
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
lib/features/sales/
├── domain/entities/payments_summary.dart              # PaymentsSummaryKey, PaymentsSummary, SummaryBy
├── domain/repositories/payments_summary_repository.dart
├── data/payments_summary_repository_impl.dart          # POST /analytics/query
└── presentation/payments/
    ├── payments_filter.dart                            # + summaryBy (resumen)
    ├── payments_summary_provider.dart                  # canSeePaymentsSummary, keyOf(filter)
    ├── payments_summary_strip.dart                     # KPI row, group, caption, taps
    └── payments_list_screen.dart                       # strip, Exportar…, compact scroll, panel facet

lib/features/analytics/
├── domain/detail_query.dart                            # canOpenDetail(payments)
├── domain/measure_detail.dart                          # four payments measures
├── domain/payments_detail_link.dart                    # paymentsDetailQuery / Location
├── domain/ready_reports.dart                           # ReportGroup.pagos, .descargas, entries
├── domain/csv_download.dart                            # CsvFile (ventas, pagos, compras), rights, source
├── presentation/analytics_paths.dart                   # analyticsDownloadsPath
├── presentation/detail/detail_columns.dart             # payments columns and row link
├── presentation/export/export_tracker.dart             # sourceOf(id)
└── presentation/downloads/
    ├── downloads_screen.dart
    ├── downloads_range_bar.dart
    ├── csv_file_card.dart
    └── recent_exports_table.dart

lib/core/navigation/nav_destinations.dart               # NavBranch.analyticsDownloads = 49, Análisis entry
lib/app/router/app_router.dart                          # branch 49, _routeGate clause (113)
lib/l10n/app_es.arb, app_en.arb                         # new keys (compact one-line style)

test/unit/features/sales/payments_summary_*_test.dart
test/unit/features/analytics/{csv_download,payments_detail_link,ready_reports}_test.dart
test/widget/features/sales/payments_summary_strip_test.dart, payments_list_screen_test.dart (extended)
test/widget/features/analytics/downloads_screen_test.dart, detail (payments kind)
test/golden/payments_downloads_golden_test.dart
test/integration/payments_downloads_live_test.dart
integration_test/payments_downloads_quickstart_test.dart
```

**Structure Decision**: the summary belongs to the screen it extends (sales), as 088's collection figures belonged to accounts; Descargas CSV is analytics-owned, beside Exportar…'s tracker.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): R1 probe; R2 summary query; R3 "Resumen por"; R4 drill-down; R5 Exportar…; R6 Vendedor (deferred); R7 Descargas CSV; R8 Reportes; R9 rights; R10 errors; R11 layout; R12 test accounts; R13 data oddities; R14 the mbe-api request.
- [data-model.md](data-model.md): the summary key and result, the CSV file model, the drill-down link, the tracker addition.
- [contracts/ui-contract.md](contracts/ui-contract.md): Pagos, the drill-down's `payments` kind, Explorar, Descargas CSV, Reportes.
- [contracts/repository.md](contracts/repository.md): the summary repository, export calls, errors, fakes.
- [quickstart.md](quickstart.md): accounts, the server's figures, automated runs, manual walkthrough.

## Spec changes made by planning

1. **Vendedor is deferred:** `GET /customer-payments` has no salesperson filter (R1); per clarification Q2 it ships only if mbe-api adds it before tasks. US3 and FR-005 say so.
2. **"Resumen por" is a panel facet** (R3), offered only when the summary can span branches.
3. **Exportar… needs a period and expressible filters** (R5).
4. **The Descargas files hold what the server's export holds** (R1, R7); the canvas's columns are requested (R14). FR-010's column lists are the target, and each card describes the file as it is.
5. **Explorar's payments cells become tappable** once the `payments` kind exists (FR-021, added): four map entries, the same pattern 088 used for receivables.

Also recorded: payment flows have no history limit, so no 2025 note applies; the branch-only summary for a Payments Editor reader without 101 gets a caption.

## Known gaps (recorded, not built)

- Vendedor on Pagos (R6), until mbe-api ships the filter.
- Recent exports from earlier sessions (R7), until mbe-api lists the caller's exports.
- CSV columns short of legacy §38 (R1), until mbe-api adds them.
- Pagos' regular tier at 1280×800 with extra-large text leaves the table too little height (its footer overflows); clean at 1280×1000. Same layout as the other KPI-row list screens.
- The generated client fails on the catalog's new `units_in_value` measure (mbe-api #387), which breaks Explorar and Reportes on main as well; needs a client regeneration on a fix branch (found by T036). Fixed by PR #494, merged 2026-12-19.

## Complexity Tracking

None.
