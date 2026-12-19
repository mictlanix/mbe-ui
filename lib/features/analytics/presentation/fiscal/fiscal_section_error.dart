import 'package:flutter/material.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A section's own failure: the server's localized message and Reintentar,
/// so the other section keeps showing (spec 091 FR-017).
class FiscalSectionError extends StatelessWidget {
  const FiscalSectionError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErrorBanner(
          error: error is AppError
              ? error as AppError
              : const AppError.server(),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(onPressed: onRetry, child: Text(l10n.retryButton)),
        ),
      ],
    );
  }
}
