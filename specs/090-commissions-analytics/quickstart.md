# Quickstart: Commissions analytics (spec 090)

## Accounts

- **admin** (`MBE_POS_*` in `.env`): every right.
- **qa090agent**: employee 17 (LAURA BUREOS ROLDAN, a commission agent), no grants, branch 51 → Mis comisiones only.
- **qa090commissions**: 112 read only, branch 51 → Comisiones with every agent (since mbe-api#395), no Descargas.
- **qanoaccess**: no commissions anywhere.

After a DB reset, create `qa090agent` with `employee_id 17` (POST /users) before the scratch `seed()` call, which creates users on employee 1 (research R14).

## Step 0: the server's figures

August 2026 (open, provisional), admin: 167,871.50 commission, 941 lines, base by agent from the query; agent 17: 25,763.59 / 232; label CONCRETOS 112,936.48 / 107; CLIENTE VITALICIO 165,095.03 / 679. September 2026 is closed and paid: 129,513.06. October–December have no lines. As `qa090commissions`: 25,763.59 / 518 (agents 17 and 76).

## Automated

```sh
flutter analyze
flutter test test/unit test/widget test/contract test/helpers
flutter test test/golden/commissions_analytics_golden_test.dart
# live, on its own:
flutter test test/integration/commissions_analytics_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
# macOS device:
caffeinate -dims flutter test integration_test/commissions_analytics_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

Expected: the live test checks, for August 2026, that the summary by agent equals spec 078's month per agent; that a label row's and a participation row's drill-down `sums.amount` and `total` equal the row; that the series marks September closed and August provisional; that `qa090agent` gets only agent 17 and is refused the month route; that `qa090commissions` gets `branchOnly`; and that a `commission_lines` CSV export's row count equals the detail's total.

## Manual walkthrough (desktop, web, phone)

1. **Comisiones, admin:** August 2026 → Provisional, KPI row = Step 0; Agrupar por Etiqueta and Participación; CONCRETOS opens 107 lines totalling 112,936.48.
2. **Closed month:** September 2026 → no Provisional; the audit line shows.
3. **Agent:** choose agent 17 → KPI 25,763.59; Agente leaves Agrupar por; the lines table shows.
4. **Chart:** Últimos 6 meses from April to September, August lighter, September solid; Abrir en Explorar opens the same series.
5. **Exportar…:** August CSV rows = 941.
6. **qa090commissions:** every agent and the same KPIs as admin, with no caption (since mbe-api#395); the drill-down says "Todas las sucursales"; no Descargas.
7. **qa090agent:** Finanzas › Mis comisiones on the current month; ‹ to August 2026 → their figures only, no agent names, no actions; a label opens their lines; Exportar… works.
8. **Reportes:** the Comisiones group's four entries open their targets.
9. **Explorar:** commission by label → a cell opens its lines.
10. **Descargas CSV, admin:** the Comisiones card downloads August.
11. **Phone and largest text:** repeat 1, 4 and 7 with no sideways scroll.
