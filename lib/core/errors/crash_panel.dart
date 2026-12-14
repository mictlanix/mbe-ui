import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/navigation/browser_history.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Replaces Flutter's red (debug) or blank grey (release) error widget with
/// [CrashPanel], and logs uncaught errors instead of dropping them (#428).
///
/// This makes a crash recoverable. It does not make a corrupted navigator
/// safe to keep using; the cure for a given crash is still not creating the
/// bad state (#426).
void installCrashHandlers() {
  ErrorWidget.builder = (details) => CrashPanel(details: details);
  FlutterError.onError = (details) =>
      FlutterError.dumpErrorToConsole(details, forceReport: true);
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };
}

/// What a widget that failed to build shows in its place: says something went
/// wrong and offers a way out. **Go to home** replaces the page stack, which
/// usually drops a corrupted one; **Reload** (web only) always recovers. Debug
/// builds also show the error text.
///
/// It renders wherever the failing widget was, so it copes with a missing
/// `Localizations`, `Directionality`, `Material` or router above it, and
/// shrinks to an icon in a slot too small for the panel.
class CrashPanel extends StatelessWidget {
  const CrashPanel({super.key, required this.details});

  final FlutterErrorDetails details;

  static const _minPanelWidth = 280.0;
  static const _minPanelHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(const Locale('es'));
    final theme = Theme.of(context);
    final router = GoRouter.maybeOf(context);

    Widget panel = LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _minPanelWidth ||
            constraints.maxHeight < _minPanelHeight) {
          return Center(
            key: const Key('crash_panel_compact'),
            child: Tooltip(
              message: l10n.crashPanelTitle,
              child: Icon(Icons.error_outline, color: theme.colorScheme.error),
            ),
          );
        }
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: theme.colorScheme.error,
                  ),
                  Text(
                    l10n.crashPanelTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.crashPanelMessage,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (kIsWeb)
                        OutlinedButton(
                          key: const Key('crash_panel_reload'),
                          onPressed: platformReload,
                          child: Text(l10n.crashPanelReload),
                        ),
                      if (router != null)
                        FilledButton(
                          key: const Key('crash_panel_home'),
                          onPressed: () => router.go('/'),
                          child: Text(l10n.crashPanelGoHome),
                        ),
                    ],
                  ),
                  if (kDebugMode)
                    SelectableText(
                      details.exceptionAsString(),
                      key: const Key('crash_panel_debug_text'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    panel = Material(
      key: const Key('crash_panel'),
      color: theme.colorScheme.surface,
      child: panel,
    );
    if (Directionality.maybeOf(context) == null) {
      panel = Directionality(textDirection: TextDirection.ltr, child: panel);
    }
    return panel;
  }
}
