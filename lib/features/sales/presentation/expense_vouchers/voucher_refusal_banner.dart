import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/form_error_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The refusal a voucher dialog keeps on screen (spec 081 FR-016): a
/// [FormErrorBanner] whose text is built from the error's code at display
/// time (§III), so it follows a language change. The voucher dialogs have no
/// headline of their own: the localized reason is the whole message, falling
/// back to the generic connection text when the error carries none.
class VoucherRefusalBanner extends ConsumerWidget {
  const VoucherRefusalBanner({super.key, required this.error});

  final AppError error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    return FormErrorBanner(
      headline: error.userMessage(l10n, fmt) ?? l10n.errorNetworkGeneric,
    );
  }
}
