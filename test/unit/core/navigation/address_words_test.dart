import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

/// The app's own words in an address are lowercase ASCII joined by hyphens
/// (constitution, Technology Stack; #526). A test can't tell the language:
/// that they are English is for the reviewer.
void main() {
  final word = RegExp(r'^[a-z][a-z0-9]*(-[a-z0-9]+)*$');

  test('enum values', () {
    final values = <String?>[
      for (final v in PeriodPreset.values) v.urlValue,
      for (final v in ExploreView.values) v.urlValue,
      for (final v in NeedChoice.values) v.urlValue,
      for (final v in PurchasesGroupBy.values) v.wire,
      for (final v in SavedViewsOwner.values) v.wire,
      for (final v in CommissionGroupBy.values) v.wire,
      for (final v in StockView.values) v.url,
      for (final v in SummaryBy.values) v.wire,
    ].nonNulls;
    expect(values.where((v) => !word.hasMatch(v)), isEmpty);
  });

  test('query keys and paths written in the code', () {
    final key = RegExp(
      r"(?:\b(?:with)?[fF]acet(?:Values)?\(\s*|queryParameters\[)'([^'$]+)'",
    );
    final path = RegExp(r"(?:Path = |\bpath: )\s*'(/[^'?]+)'");
    final bad = <String>[];
    var found = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.startsWith('lib/generated/')) continue;
      final source = file.readAsStringSync();
      for (final m in key.allMatches(source)) {
        found++;
        // `ListQuery` keeps these for itself and never reads them as facets.
        final isFacet = m[0]!.toLowerCase().contains('facet');
        final reserved =
            isFacet && const {'search', 'page', 'view'}.contains(m[1]);
        if (reserved || !word.hasMatch(m[1]!)) bad.add('${file.path}: ${m[1]}');
      }
      for (final m in path.allMatches(source)) {
        for (final part in m[1]!.split('/')) {
          if (part.isEmpty || part.contains(':') || part.contains(r'$')) {
            continue;
          }
          found++;
          if (!word.hasMatch(part)) bad.add('${file.path}: ${m[1]}');
        }
      }
    }
    expect(found, greaterThan(200), reason: 'the scan is not vacuous');
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}
