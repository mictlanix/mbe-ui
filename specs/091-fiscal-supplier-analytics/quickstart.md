# Quickstart: Fiscal y proveedores

**Contracts**: [contracts/ui-contract.md](contracts/ui-contract.md) | **Research**: [research.md](research.md)

## Accounts (test.api)

| Account | Rights | Use |
|---|---|---|
| admin (`MBE_POS_*`) | everything | every story |
| `qa091fiscal` (`MBE_QA091FISCAL_*`) | 48 only, facility 51 | Facturación only, branch caption, no drill-downs |
| `qa091purch` (`MBE_QA091PURCH_*`) | 75 only, facility 51, no cost | Compras only, no Diferencia, no drill-downs |
| `qanoaccess` | none | no Análisis entry, no Reportes group |

## The server's figures to compare (2026-11, admin, R1)

- **KPI row:** Facturado $469.03, Facturas 17, IVA $74.97, sin facturar $172.43, cobertura 48.98 %, retraso 1.0 días.
- **Factura:** 17 stamped, 19 cancelled, 10 pending; Total $469.03.
- **Compras by supplier:** one supplier, DEACERO, with $1,050.60, 10 orders, ordered 24.938 and received 3.

## Automated runs

```bash
flutter test test/unit/features/analytics test/widget/features/analytics
flutter test test/golden/fiscal_suppliers_golden_test.dart
# live, on its own:
flutter test test/integration/fiscal_suppliers_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
# device, on its own, with caffeinate -dims:
flutter test integration_test/fiscal_suppliers_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

**What the live test checks:**
- every KPI equals the raw query;
- each type-table count equals its drill-down total;
- Ventas sin facturar's drill-down sums to it;
- a supplier row's purchases equal its drill-down sum;
- the 48-only and 75-only refusals (R1).

## Manual walkthrough

1. **Admin:** open Análisis › Fiscal y proveedores.
   - It opens on last month, Facturación above Compras.
   - The figures match the list above.
2. **Drill-downs:**
   - tap Factura › Cancelados: 19 documents totalling $524.21;
   - go back and tap Ventas sin facturar: 5 lines totalling $172.43.
3. **Issuer:** choose DRA2110148A1. The three sales-side figures leave the row, and the issuer caption shows.
4. **Compras by product:** P. venta prom. and Diferencia appear. A product's Compras opens its lines with the previous price and the change.
5. **Compras by month, filtered by a product:** each month's average purchase price. Abrir en Explorar keeps the product.
6. **Exportar…:** with both sections, pick Facturación. The job appears in Descargas CSV.
7. **Descargas CSV:** the Facturas card exports the range.
8. **Reportes › Fiscal y proveedores:** each of the six entries opens its target. Productos por proveedor asks for a supplier, then opens Products filtered by it.
9. **`qa091fiscal`:**
   - only Facturación shows, with "Solo tu sucursal";
   - no figure is tappable (no 23 or 7);
   - no Facturas card (no 113).
10. **`qa091purch`:** only Compras shows, with no Diferencia and no taps (no 20).
11. **Phone width (390) and the largest text:** every step above works in one vertical scroll; the tables scroll inside themselves; nothing is cut.
