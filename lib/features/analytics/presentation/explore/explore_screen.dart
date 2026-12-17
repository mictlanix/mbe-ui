import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Explorar (spec 086 US1, contracts/ui-contract.md "ExploreScreen"). Gated at the route by any measure family's read right.
///
/// A stub until the screen is built: it shows only its title.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(Theme.of(context).spacing.md),
      child: Text(
        l10n.analyticsExploreTitle,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}
