# Quickstart: Explorar and Reportes (086)

This is the run guide for proving the feature works end to end. The behaviour is in [spec.md](spec.md); the screens, keys and routes are in [contracts/ui-contract.md](contracts/ui-contract.md).

## Prerequisites

- **Server**: mbe-api with spec 037's `/analytics` routes on the test tenant (`API_BASE_URL` in `.env.settings`).
- **Config**: `.env` with `MBE_POS_*` (the admin account), plus `.env.settings`.
- **Accounts**: the existing ones are enough:

| Account | Holds | Expected |
|---|---|---|
| admin (`MBE_POS_*`) | everything | every family in Explorar, every report |
| `MBE_QA085SALES_*` | 34, no cost, no SalesOrders | sales measures; no profit reports; rows not tappable (no SalesOrders READ) |
| `MBE_QA085SALESDETAIL_*` | 34 + 7, no cost | sales measures; rows open orders and lines |
| `MBE_QA085PAY_*` | 33 only | payments measures only; Reportes shows "No tienes reportes disponibles" |
| `MBE_TEST_*` (`qanoaccess`) | nothing | no Reportes or Explorar in the menu; addresses redirect home |

- **Step 0, the data**: as admin, `POST /api/v1/analytics/query` with `{"measures":["net_sales","gross_sales"],"dimensions":["salesperson"],"start":"<1st of this month>","end":"<today>","comparison":"previous_period","top":5}`. Note:
  - the row count;
  - whether `others` is present;
  - one row's `gross_sales`, for step 5.

## Automated checks

```bash
# unit + widget + goldens (never with the .env defines)
flutter test test/unit/features/analytics test/widget/features/analytics \
  test/unit/core/navigation test/unit/app/router \
  test/unit/core/errors/catalog_coverage_test.dart test/widget/core/widgets/data_table_view_test.dart \
  test/golden/analytics_explore_golden_test.dart

# live: every ready-made Explorar report equals the server's answer; drill sums reconcile
flutter test test/integration/explore_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env

# device walkthrough (macOS; keep the machine awake)
caffeinate -dims flutter test integration_test/explore_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

## Manual walkthrough

Do it on desktop, web and a phone.

1. **Menu** (FR-001): as admin, Análisis shows Tablero, Reportes, Explorar. As `qanoaccess`, the group is absent, and `#/analytics/explore` redirects home.
2. **Build a report** (US1): from empty, choose Ventas netas and Margen %, group by Sucursal, Este mes vs periodo anterior.
   - The table's cells, share, comparison, change, Otros and Total equal step 0's style of response for that definition.
   - Time it: under a minute (SC-006).
3. **Limits** (edge cases):
   - The 13th measure is disabled.
   - A 4th dimension is disabled.
   - A dimension that doesn't apply says why.
   - With Fecha, the grain offers five values.
   - Top N accepts 1–100.
4. **Notes**:
   - Group by Etiqueta: the overlap note appears.
   - Add Margen % with uncosted lines: the coverage note appears, and its link opens the lines without cost.
   - Choose a commissions measure by día: the grain note appears.
5. **Drill-down** (US3):
   - In Ventas brutas por Vendedor, tap a Ventas brutas cell. The sold lines list's amount equals the cell (SC-005).
   - In Ventas y devoluciones por vendedor, the Devoluciones cell opens refunds.
   - Otros and Total aren't tappable.
6. **Reportes** (US2):
   - Search "utilidad": three reports.
   - Open Utilidad por cliente: Explorar is set up, and SC-001 is at most two taps.
   - Open Más vendidos de un cliente: Explorar asks for the customer first.
   - Open Pedidos de un cliente o vendedor: the dialog, then orders. Change its period in the panel.
7. **Rights**:
   - As `qa085sales`: no profit reports, no cost measures, rows not tappable (SC-003).
   - As `qa085salesdetail`: rows open orders.
8. **Address** (US4):
   - Copy the address, then open it in a private window as admin: identical (SC-004).
   - Open it as `qa085sales`: cost measures dropped, with the note.
   - Edit the address to add `m=bogus`: ignored.
9. **Export** (FR-022): export XLSX, then PDF. The file has the rows, Otros and Total.
10. **Tablero** (US5):
    - Tap Ventas netas: Explorar opens with the KPI's measure and period. The total equals the card.
    - Go back: Tablero's choices are unchanged.
11. **Phone and large text** (US6): repeat steps 2, 5 and 6 at phone width and the largest text size.
    - The summary line is visible.
    - The table scrolls sideways inside itself.
    - Nothing is clipped.
