import 'package:flutter/material.dart';

import 'package:mbe_ui/l10n/app_localizations.dart';

/// Exportar…, the same on every screen (mbe-ui#591): an outlined button with
/// its label, or an outlined icon with a tooltip when [compact]. Each screen
/// decides when it has no room for the label. A null [onPressed] disables it.
class ExportButton extends StatelessWidget {
  const ExportButton({
    super.key,
    this.buttonKey,
    required this.compact,
    required this.onPressed,
  });

  /// The key of the button itself, whichever form it takes.
  final Key? buttonKey;
  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.analyticsExploreExport;
    const icon = Icon(Icons.download_outlined);
    return compact
        ? IconButton.outlined(
            key: buttonKey,
            icon: icon,
            tooltip: label,
            onPressed: onPressed,
          )
        : OutlinedButton.icon(
            key: buttonKey,
            icon: icon,
            label: Text(label),
            onPressed: onPressed,
          );
  }
}
