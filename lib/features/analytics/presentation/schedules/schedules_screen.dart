import 'package:flutter/material.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Envíos programados (spec 092). A placeholder until T025 builds the list.
class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text(AppLocalizations.of(context)!.schedulesTitle)),
  );
}
