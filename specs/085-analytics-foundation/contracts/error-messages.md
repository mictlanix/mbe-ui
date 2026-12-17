# Contract: Error codes and screen strings (085)

## Server codes

Codes these screens can receive, with their row in `specs/058-localized-api-errors/contracts/code-scope.tsv`:

| Code | Status | Params | tsv today | Change | es message |
|---|---|---|---|---|---|
| `analytics.period_invalid` | 422 | start, end, max_days | OUT | → IN | El periodo no es válido: la fecha final debe ser posterior a la inicial y abarcar a lo más {max_days} días. |
| `analytics.before_history` | 422 | history, requested, earliest | absent | add, IN | No hay historial de {history ∈ inventario, cuentas por cobrar} antes del {earliest}. |
| `analytics.pdf_too_large` | 422 | rows, max_rows | OUT | → IN | Un PDF admite hasta {max_rows} renglones y este listado tiene {rows}. Exporta a Excel o CSV. |
| `analytics.export_not_ready` | 409 | status | OUT | → IN | El archivo aún no está listo. |
| `analytics.export_expired` | 410 | expiry_time | OUT | → IN | El archivo expiró el {expiry_time}. Exporta de nuevo. |
| `analytics.export_source_invalid` | 422 | — | OUT | → IN | No se pudo preparar la exportación. |

- **Wording**: the English twins follow the same wording.
- **Params**: they are read with `problem.stringParam` and formatted with `formattersProvider` (`date`, `dateTime`, `count`), as 058 requires. A code with a missing param gives no message, so the generic text shows, as `catalog_coverage_test` checks.
- **Unreachable from 085**: `analytics.period_not_month_end`, `sort_invalid`, `too_many_dimensions`, `dimension_not_applicable`, `view_invalid`, `recipient_ineligible`, `stock_options_invalid` and `attachment_too_large` stay OUT until Explorar or the views spec.
- **Already IN, reused**: `auth.forbidden` (a family or bulk export without its privilege, using the existing text), `facility.other_facility` (handled by retrying without the facility, per research R6) and `resource.not_found` (`analytics_export` gets a resource label: "exportación" / "export").
- **Test**: `catalog_coverage_test.dart`'s count of IN rows goes from 242 to 248, and `problemFixtures` gains the six codes with params.

## New screen strings (`es` / `en`)

| Key | es | en |
|---|---|---|
| `navAnalyticsGroup` | Análisis | Analytics |
| `analyticsDashboardTitle` | Tablero | Dashboard |
| `analyticsPeriodToday` / `ThisWeek` / `ThisMonth` / `LastMonth` / `ThisYear` / `Custom` | Hoy / Esta semana / Este mes / Mes pasado / Este año / Personalizado | Today / This week / This month / Last month / This year / Custom |
| `analyticsCompareWith` | Comparar con | Compare with |
| `analyticsComparePrevious` / `CompareLastYear` | Periodo anterior / Mismo periodo del año pasado | Previous period / Same period last year |
| `analyticsBranch` / `analyticsAllBranches` | Sucursal / Todas las sucursales | Branch / All branches |
| `analyticsScopeLine(period, comparison, branch, asOf)` | {period} vs {comparison} · {branch} · Al {asOf} | {period} vs {comparison} · {branch} · As of {asOf} |
| `analyticsPeriodEndBeforeStart` | La fecha final es anterior a la inicial. | The end date is before the start date. |
| `analyticsPeriodTooLong` | El periodo no puede pasar de cinco años. | The period can't be longer than five years. |
| `analyticsAlertsTitle` / `analyticsNoAlerts` | Alertas / Sin alertas para este periodo. | Alerts / No alerts for this period. |
| `analyticsNoData` / `analyticsNoDataStockHistory(date)` | No hay datos de análisis para este periodo. / El historial de inventario empieza el {date}. | No analytics data for this period. / Stock history starts on {date}. |
| `analyticsSectionFailed(section)` | No se pudo cargar {section}. | Couldn't load {section}. |
| `analyticsFamilySales` … `analyticsFamilyFiscal` | Ventas / Cobranza / Inventario / Cuentas por cobrar / Cuentas por pagar / Fiscal | Sales / Collections / Inventory / Receivables / Payables / Fiscal |
| `analyticsKpi*` (one per known KPI key) | Venta neta, Margen, Cobertura de costo, Pedidos, Ticket promedio, Devoluciones, Cobrado, Cobrado hoy, Valor del inventario, Vencido por cobrar, Días de cobro (DSO), Ventas sin facturar | Net sales, Margin, Cost coverage, Orders, Average ticket, Refunds, Collected, Collected today, Stock value, Overdue receivables, Days sales outstanding, Uninvoiced sales |
| `analyticsSeries*` (one per known series key) | Ventas en el tiempo, Ventas por sucursal, por etiqueta, por marca, Top productos, Top clientes, Mezcla de pago, Pedidos por día y hora, Valor por sucursal, Tendencia del vencido, Top deudores, Cobrado vs. vencido, Cobertura de facturación | (English twins) |
| `analyticsAlert*` (one per known alert key) | Pedidos a crédito vencidos, Partidas bajo costo, Partidas sin costo, Devoluciones en {branch}, Sin existencia, Bajo punto de reorden, Inventario sin movimiento, Inventario sin costo, Por pagar vencido | (English twins) |
| `analyticsChangePoints(value)` (`value` from `fmt.display.percentPoints`) | {value} pts | {value} pts |
| `analyticsDays(value)` | {value} días | {value} days |
| `analyticsOthers` | Otros | Others |
| `analyticsDetailDocuments` / `Amount` / `Balance` / `Quantity` / `Discount` / `Cost` / `Margin` | Documentos / Importe / Saldo / Cantidad / Descuento / Costo / Margen | Documents / Amount / Balance / Quantity / Discount / Cost / Margin |
| `analyticsDetailScope(period, branch, vat)` / `analyticsDetailAsOf(date, branch, vat)` | {period} · {branch} · {vat} / Al {date} · {branch} · {vat} | … |
| `analyticsVatExcluded` / `Included` | Sin IVA / Con IVA | Excl. VAT / Incl. VAT |
| `analyticsDetailEmpty` | No hay documentos para esta alerta. | No documents for this alert. |
| `analyticsSortBy` + 6 options | Ordenar por: Fecha (reciente / antigua), Importe (mayor / menor), Documento (desc. / asc.) | Sort by … |
| `analyticsColStockOnHand` / `ReorderPoint` / `Suggested` / `LastMovement` / `Value` | Existencia / Punto de reorden / Sugerido / Último movimiento / Valor | On hand / Reorder point / Suggested / Last movement / Value |
| `analyticsExport` / `analyticsExportTitle(title)` / `analyticsExportFormat` | Exportar / Exportar «{title}» / Formato | Export / Export “{title}” / Format |
| `analyticsExportPdfLimit(rows, max)` | Un PDF admite hasta {max} renglones; este listado tiene {rows}. Usa Excel o CSV. | … |
| `analyticsExportPreparing(format)` / `analyticsExportPreparingHint` | Preparando archivo {format}… / Puedes cerrar esta ventana; te avisaremos cuando esté listo. | … |
| `analyticsExportReady(rows)` / `analyticsExportAvailableUntil(date)` | Archivo listo · {rows} renglones / Disponible hasta el {date} | … |
| `analyticsExportFailed` / `analyticsExportAgain` | No se pudo generar el archivo. / Exportar de nuevo | … |
| `analyticsExportNoticeReady(title)` / `analyticsExportNoticeFailed(title)` / `analyticsExportDownload` | Archivo listo: «{title}» / No se pudo generar «{title}» / Descargar | … |

An unknown KPI, series or alert key shows the key itself (research R10). `l10n_parity_test` keeps es/en in step.
