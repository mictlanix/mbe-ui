import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Says which receivable month-ends were never recorded (#556), so an empty
/// figure or list doesn't read as "nobody owes anything".
class HistoryMissingNote extends ConsumerWidget {
  const HistoryMissingNote({super.key, required this.monthEnds});

  final List<DateTime> monthEnds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(formattersProvider).display;
    return InfoBanner(
      message: AppLocalizations.of(
        context,
      )!.analyticsHistoryMissing(monthEnds.map(d.date).join(', ')),
    );
  }
}
