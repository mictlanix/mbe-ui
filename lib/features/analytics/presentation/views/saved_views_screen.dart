import 'package:flutter/material.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Vistas guardadas (spec 092). A placeholder until T020 builds the list.
class SavedViewsScreen extends StatelessWidget {
  const SavedViewsScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text(AppLocalizations.of(context)!.savedViewsTitle)),
  );
}
