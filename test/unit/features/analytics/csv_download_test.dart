import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/csv_download.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

import '../accounts/accounts_test_access.dart';

/// The request's filters as `dimension: values`.
Map<String, List<String>> _filters(DetailQuery q) => {
  for (final f in q.toRequest().filters ?? const <api.AnalyticsFilter>[])
    wireOf(f.dimension): f.values.toList(),
};

final _admin = accessFor({}, administrator: true);

/// What the scoped test account `qa089downloads` holds: 113, 8 and 33.
final _downloads = accessFor({
  SystemObject.downloadCSVFiles: read,
  SystemObject.customerPayments: read,
  SystemObject.receivedPayments: read,
});

void main() {
  final range = DownloadsRange(
    start: DateTime(2026, 11, 1),
    end: DateTime(2026, 11, 30),
    facilityId: 51,
  );

  group('CsvFile.source (research R7)', () {
    test('each file is the server detail of its kind, with only the range '
        'and the branch', () {
      for (final (file, kind) in [
        (CsvFile.ventas, api.DetailKind.lines),
        (CsvFile.pagos, api.DetailKind.payments),
        (CsvFile.compras, api.DetailKind.purchases),
        (CsvFile.comisiones, api.DetailKind.commissionLines),
        (CsvFile.facturas, api.DetailKind.invoices),
      ]) {
        final source = file.source(range);
        final r = source.query.toRequest();
        expect(r.kind, kind, reason: '$file');
        expect(r.flag, isNull, reason: '$file');
        expect(r.facility, 51, reason: '$file');
        expect(r.start.toDateTime(), DateTime(2026, 11, 1), reason: '$file');
        expect(r.end.toDateTime(), DateTime(2026, 11, 30), reason: '$file');
        // The documents name every status: the detail defaults to stamped.
        expect(
          _filters(source.query),
          file == CsvFile.facturas
              ? {
                  'document_status': ['stamped', 'cancelled', 'pending'],
                }
              : isEmpty,
          reason: '$file',
        );
      }
    });

    test('every branch: no facility', () {
      final source = CsvFile.pagos.source(range.withFacility(null));
      expect(source.query.toRequest().facility, isNull);
    });

    test('is a CSV export named <file>_<desde>_<hasta>.csv', () {
      for (final file in CsvFile.values) {
        final source = file.source(range);
        expect(source.toRequest(ExportFormat.csv).format, api.ExportFormat.csv);
        expect(
          source.fileName(
            title: file.name,
            format: ExportFormat.csv,
            today: DateTime(2026, 12, 18),
          ),
          '${file.name}_2026-11-01_2026-11-30.csv',
        );
      }
    });
  });

  group('availableCsvFiles (FR-008)', () {
    test('an administrator gets the five, in order', () {
      expect(availableCsvFiles(_admin), CsvFile.values);
      expect(CsvFile.values, [
        CsvFile.ventas,
        CsvFile.pagos,
        CsvFile.compras,
        CsvFile.comisiones,
        CsvFile.facturas,
      ]);
    });

    test('qa089downloads (113, 8, 33): only pagos', () {
      expect(availableCsvFiles(_downloads), [CsvFile.pagos]);
    });

    test('113 without any file right: none, yet the page opens', () {
      final access = accessFor({SystemObject.downloadCSVFiles: read});
      expect(availableCsvFiles(access), isEmpty);
      expect(canOpenDownloads(access), isTrue);
    });

    test('ventas needs SalesOrders (7) and a sales-family object', () {
      expect(
        CsvFile.ventas.canDownload(accessFor({SystemObject.salesOrders: read})),
        isFalse,
        reason: '7 without the family',
      );
      expect(
        CsvFile.ventas.canDownload(
          accessFor({
            SystemObject.salesOrders: read,
            SystemObject.salesByCustomer: read,
          }),
        ),
        isTrue,
      );
    });

    test('pagos needs CustomerPayments (8) and the payments family', () {
      expect(
        CsvFile.pagos.canDownload(
          accessFor({SystemObject.customerPayments: read}),
        ),
        isFalse,
        reason: '8 without the family',
      );
      expect(
        CsvFile.pagos.canDownload(
          accessFor({SystemObject.receivedPayments: read}),
        ),
        isFalse,
        reason: '33 without 8',
      );
    });

    test('compras needs PurchasesOrders (20) and a purchases object', () {
      expect(
        CsvFile.compras.canDownload(
          accessFor({SystemObject.purchasesOrders: read}),
        ),
        isTrue,
        reason: '20 is itself a purchases-family object',
      );
      expect(CsvFile.compras.canDownload(accessFor({})), isFalse);
    });

    test('comisiones needs Commissions (112) read alone (spec 090 R9)', () {
      expect(
        CsvFile.comisiones.canDownload(
          accessFor({SystemObject.commissionsBySalesPerson: read}),
        ),
        isTrue,
      );
      expect(
        CsvFile.comisiones.canDownload(
          accessFor({SystemObject.downloadCSVFiles: read}),
        ),
        isFalse,
        reason: '113 alone',
      );
      expect(
        CsvFile.comisiones.canDownload(
          accessFor({}, readsOwnCommissionsOnly: true),
        ),
        isFalse,
        reason: 'an agent without 112 has no 113',
      );
    });

    test('facturas needs FiscalDocuments (23) read and the fiscal family '
        '(spec 091 R9)', () {
      expect(
        CsvFile.facturas.canDownload(
          accessFor({SystemObject.fiscalDocuments: read}),
        ),
        isTrue,
        reason: '23 opens the family',
      );
      expect(
        CsvFile.facturas.canDownload(
          accessFor({SystemObject.fiscalDocumentsReport: read}),
        ),
        isFalse,
        reason: '48 without 23',
      );
      expect(
        CsvFile.facturas.canDownload(
          accessFor({SystemObject.downloadCSVFiles: read}),
        ),
        isFalse,
      );
    });

    test('113 and 112 give the Comisiones file and nothing else', () {
      final access = accessFor({
        SystemObject.downloadCSVFiles: read,
        SystemObject.commissionsBySalesPerson: read,
      });
      expect(availableCsvFiles(access), [CsvFile.comisiones]);
    });
  });

  test('canOpenDownloads is CSV downloads (113) read', () {
    expect(canOpenDownloads(_admin), isTrue);
    expect(canOpenDownloads(_downloads), isTrue);
    expect(
      canOpenDownloads(accessFor({SystemObject.customerPayments: read})),
      isFalse,
    );
  });

  test('canPickDownloadsFacility: an administrator or 101', () {
    expect(canPickDownloadsFacility(_admin), isTrue);
    expect(
      canPickDownloadsFacility(
        accessFor({SystemObject.searchCreditsFromAllStores: read}),
      ),
      isTrue,
    );
    expect(canPickDownloadsFacility(_downloads), isFalse);
  });

  group('DownloadsRange', () {
    DownloadsRange from(
      ListQuery query, {
      DateTime? today,
      bool canPick = true,
      int? userFacilityId = 51,
    }) => DownloadsRange.fromQuery(
      query,
      today: today ?? DateTime(2026, 12, 18),
      canPickFacility: canPick,
      userFacilityId: userFacilityId,
    );

    test('defaults to the last complete month, every branch', () {
      final r = from(const ListQuery());
      expect(r.start, DateTime(2026, 11, 1));
      expect(r.end, DateTime(2026, 11, 30));
      expect(r.facilityId, isNull);
    });

    test('in January the default is the previous December', () {
      final r = from(const ListQuery(), today: DateTime(2027, 1, 5));
      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2026, 12, 31));
    });

    test('round-trips through its query keys', () {
      final q = range.toQuery(canPickFacility: true);
      expect(q.facet('desde'), '2026-11-01');
      expect(q.facet('hasta'), '2026-11-30');
      expect(q.facet('sucursal'), '51');
      expect(from(q), range);
    });

    test('a range of its own is read as given', () {
      final r = from(
        const ListQuery(
          facets: {
            'desde': ['2026-01-10'],
            'hasta': ['2026-02-20'],
          },
        ),
      );
      expect(r.start, DateTime(2026, 1, 10));
      expect(r.end, DateTime(2026, 2, 20));
    });

    test('an end before the start, or a half range, falls back to the '
        'default', () {
      for (final facets in [
        {
          'desde': ['2026-11-20'],
          'hasta': ['2026-11-10'],
        },
        {
          'desde': ['2026-11-20'],
        },
        {
          'hasta': ['2026-11-20'],
        },
        {
          'desde': ['nope'],
          'hasta': ['2026-11-20'],
        },
      ]) {
        final r = from(ListQuery(facets: facets));
        expect(r.start, DateTime(2026, 11, 1), reason: '$facets');
        expect(r.end, DateTime(2026, 11, 30), reason: '$facets');
      }
    });

    test('a user who cannot pick has their own branch, whatever the '
        'address says', () {
      final r = from(
        const ListQuery(
          facets: {
            'sucursal': ['99'],
          },
        ),
        canPick: false,
      );
      expect(r.facilityId, 51);
      expect(r.toQuery(canPickFacility: false).facet('sucursal'), isNull);
    });

    test('a user who cannot pick and has no branch downloads every branch '
        '(none fixed)', () {
      expect(
        from(
          const ListQuery(),
          canPick: false,
          userFacilityId: null,
        ).facilityId,
        isNull,
      );
    });

    test('a user who can pick reads sucursal; an unparseable one is every '
        'branch', () {
      expect(
        from(
          const ListQuery(
            facets: {
              'sucursal': ['7'],
            },
          ),
        ).facilityId,
        7,
      );
      expect(
        from(
          const ListQuery(
            facets: {
              'sucursal': ['x'],
            },
          ),
        ).facilityId,
        isNull,
      );
    });

    test('withFacility changes only the branch; equality is by value', () {
      final other = range.withFacility(null);
      expect(other.start, range.start);
      expect(other.end, range.end);
      expect(other.facilityId, isNull);
      expect(other, isNot(range));
      expect(range.withFacility(51), range);
      expect(range.withFacility(51).hashCode, range.hashCode);
    });
  });
}
