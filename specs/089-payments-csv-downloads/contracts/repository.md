# Contract: repositories and providers (spec 089)

## Payments summary

```dart
abstract interface class PaymentsSummaryRepository {
  Future<PaymentsSummary> summary(PaymentsSummaryKey key);
}
```

`POST /analytics/query`:
- `measures`: `payments`, `collected`, `refunds_paid_out`;
- `dimensions`: `[payment_method]` or `[facility]`;
- `start`, `end`; no `comparison` (the server refuses `none`);
- `facility` when the key has one;
- `filters`: `customer`, `payment_method`, `cash_session` from the key.

Maps `totals`, `rows`, `others`, and `branchOnly` from `definition`. Errors go through the shared `ApiError` mapping.

Provider: `paymentsSummaryProvider(PaymentsSummaryKey)` (autoDispose). `canSeePaymentsSummary(access)`: any payments-family object at read.

## Drill-down

`paymentsDetailLocation(...)` builds `analyticsDetailPath` with the `DetailQuery`; the existing analytics repository's `detail()` serves it.

## Export

Unchanged 085 calls: `AnalyticsRepository.createExport(source, format)`, `exportStatus(id)`, `exportFile(id)`. Descargas CSV uses them directly (format CSV) and registers each job with `ExportTracker.start(job, source: source)`. `ExportTracker.sourceOf(id)` serves Repetir.

## Errors to localize

All existing (058): `analytics.period_invalid`, `facility.other_facility`, `auth.forbidden` (with `required` 113 for a bulk export), `resource.not_found` (an expired export). No new routes, so `code-scope.tsv` is unchanged.

## Fakes and fixtures

- `FakePaymentsSummaryRepository` returning a fixed summary (four methods, one zero row, `others` null) or an error.
- 085's fake analytics repository gains a canned `payments` detail page.
- A fake tracker state with one job of each display status for the recent-exports widget and golden tests.
