import 'package:flutter/material.dart';

import 'package:mbe_ui/l10n/app_localizations.dart';

/// `/analytics/views/:viewId` (spec 092). A placeholder until T021.
class ViewOpenerScreen extends StatelessWidget {
  const ViewOpenerScreen({super.key, required this.viewId});

  final int viewId;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text(AppLocalizations.of(context)!.savedViewOpeningGeneric),
    ),
  );
}
