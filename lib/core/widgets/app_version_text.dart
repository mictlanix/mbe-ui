import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The version of the running app, for support ("Versión 1.0.0 (521933)").
/// Shows nothing in a build that carries no version, such as `flutter run`.
class AppVersionText extends ConsumerWidget {
  const AppVersionText({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appSettingsProvider).appVersion;
    if (version.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Text(
        AppLocalizations.of(context)!.appVersion(version),
        key: const Key('app_version_text'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
