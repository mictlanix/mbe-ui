# Quickstart: Analytics Foundation (085)

This is the run guide for proving the feature works end to end. The behaviour is in [spec.md](spec.md), and the structure and keys are in [contracts/ui-contract.md](contracts/ui-contract.md).

## Prerequisites

- **Server:** mbe-api with specs 037 and 038's `/analytics` routes on the test tenant (`API_BASE_URL` in `.env.settings`).
- **Config:** `.env` with `MBE_POS_*` (the admin account), plus `.env.settings`.
- **Limited accounts:** add them to `tool/seed_test_accounts.py`, and run it after any DB reset:
  - `qa085payments`: ReceivedPayments (33) READ only. It should see the Cobranza section only.
  - `qa085salesnocost`: SalesByCustomer (34) READ only. It should see Ventas with no margin, cost-coverage or cost alerts.
  - Use `qanoaccess` (existing) for no access.
- **Step 0: the data.** As admin, call `GET /api/v1/analytics/dashboard?start=<1st of this month>&end=<today>`. Note one alert with a `detail` and its `count`/`amount`, and whether any alert's detail `total` exceeds 2,000 (for the PDF limit) or 10,000 (for a background export). If no detail is over 10,000, step 8's background branch is covered by widget tests only.

## Automated checks

```bash
# unit + widget + goldens (never with the .env defines)
flutter test test/unit/features/analytics test/widget/features/analytics \
  test/unit/core/navigation test/unit/app/router test/unit/core/files \
  test/unit/core/errors/catalog_coverage_test.dart test/widget/core/kpi_tiles_test.dart \
  test/golden/analytics_charts_golden_test.dart

# live repository test (read-only, plus one small XLSX export)
flutter test test/integration/analytics_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env

# device walkthrough (macOS; keep the machine awake)
caffeinate -i flutter test integration_test/analytics_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

Expected: all pass. The golden suite has known local failures on main; compare only the new chart and KPI goldens, and restore any rewritten `test/golden/failures` files afterwards.

## Manual walkthrough

1. **Menu and access.** As `qanoaccess`, Análisis is absent and `/#/analytics` redirects home. As admin, Análisis › Tablero is shown between Finanzas and Sistema. (FR-001, FR-002)
2. **Sections and figures.** As admin, on "Este mes", every family section appears, each loading on its own. Compare three KPIs and one chart's top row with the step 0 response: they are identical, formatted. (Story 1; SC-001, SC-003)
3. **Families by privilege.** As `qa085payments`, only Cobranza shows, with no placeholder for other sections. As `qa085salesnocost`, Ventas shows with no Margen or Cobertura de costo tile and no cost alerts, and the overdue-credit-orders alert (if it fires) shows its count with no chevron, because the account lacks SalesOrders (7) read. (Story 1 scenarios 1–2; SC-002)
4. **Choices.**
   - Tap "Mes pasado": every section reloads, and the scope line shows last month and its comparison.
   - In the filter panel, pick "Mismo periodo del año pasado" and one branch.
   - A custom range ending before it starts is refused with its message.
   - Quit and reopen the app: the choices are restored.
   - Sign in as another user: their own defaults show.
   (Story 2; FR-003–FR-008; SC-006)
5. **Alerts.** Open the alert noted in step 0. The drill-down's Documentos equals its count, and its amount sum equals its amount. Change the sort and the page: the sums don't change. "Por pagar vencido", when shown, isn't tappable. (Story 3; FR-016–FR-020; SC-005)
6. **Open a document.** Tap a row: the order, refund or other document opens on its own screen. Back returns to the drill-down on the same page. (FR-021; SC-004)
7. **Small export.** Export the drill-down to Excel: the file saves at once, with a descriptive name. Repeat on **web** (the browser downloads it) and on a phone. Also check that a fiscal document's "Descargar XML" now downloads on web. (Story 4 scenario 1; research R15)
8. **PDF limit and background export.** On a drill-down over 2,000 rows, PDF shows the limit note. On one over 10,000, export CSV, close the dialog and keep working: the "Archivo listo" notice appears with Descargar, and the file saves. (Story 4 scenarios 2–3; FR-025a; SC-008)
9. **Phone width.** Repeat steps 2, 4, 5 and 7 on an iPhone or Android device, or at 390 × 844: one column, chips scroll, nothing needs zooming. (Story 5; FR-026; SC-007)
10. **Largest text size.** At text size 4, Tablero, the drill-down and the export dialog don't clip at desktop widths. (§V)
