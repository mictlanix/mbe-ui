import 'package:flutter/material.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A schedule's send history (spec 092). A placeholder until T028.
class ScheduleHistoryScreen extends StatelessWidget {
  const ScheduleHistoryScreen({
    super.key,
    required this.scheduleId,
    required this.query,
  });

  final int scheduleId;
  final ListQuery query;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text(AppLocalizations.of(context)!.schedulesTitle)),
  );
}
