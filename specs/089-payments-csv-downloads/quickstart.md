# Quickstart: Payments analytics and CSV downloads (spec 089)

## Accounts

- **admin** (`MBE_POS_*` in `.env`): every right.
- **qa089payments**: CustomerPayments read only → Pagos without the summary.
- **qa089downloads**: 113 + 8 + 33 → Descargas with only the Pagos card.

Seed the two QA accounts with a scratch `seed()` call (research R12) after a DB reset.

## Step 0: the server's figures

For March 2025, branch 51 (research R1): payments by method CASH 305 / 1,969,580.62, EFT 99 / 3,394,472.85, CREDIT_CARD 10, GIVING 12, DEBIT_CARD 6. November 2026, every branch: 13 payments, 13.00 collected, 96.00 refunds paid out; the list shows 17.

## Automated

```sh
flutter analyze
flutter test test/unit test/widget test/contract test/helpers
flutter test test/golden/payments_downloads_golden_test.dart
# live, on its own:
flutter test test/integration/payments_downloads_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
# macOS device:
caffeinate -dims flutter test integration_test/payments_downloads_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

Expected: the live test checks the summary's totals equal the `collected`/`payments` query and that each method's drill-down `sums.amount` equals its figure; that a CSV export is ready with a row count equal to the detail's `total`.

## Manual walkthrough (desktop, web, phone)

1. **Pagos, admin:** choose 2025-03-01–2025-03-31 in the facility scope → the KPI row and the method group match Step 0; tap EFT → the drill-down totals 3,394,472.85.
2. **No period:** clear the dates → "Elige un periodo para ver el resumen"; no Exportar….
3. **Verificación:** set Verificado → the caption says "No aplica: Verificación"; Exportar… disappears.
4. **All branches (admin):** switch the scope → Resumen por Sucursal is offered; choose it → one tile per branch.
5. **qa089payments:** Pagos shows no summary and no Exportar….
6. **Exportar…:** CSV of March 2025 → the file's rows equal the list's count.
7. **Descargas CSV, admin:** Análisis › Descargas CSV; November 2026 → each card downloads at once; a long range (2025) of Ventas → Preparando, then Listo with Descargar.
8. **qa089downloads:** only the Pagos card.
9. **Reportes:** the Pagos recibidos and Descargas groups open their targets.
10. **Explorar:** Cobrado by forma de pago → a cell opens the payments drill-down.
11. **Phone and largest text:** repeat 1, 4 and 7 with no sideways scroll.
