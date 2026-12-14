import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A voucher's facility name (spec 081 research R3). Resolves the id through
/// the app's cached per-id display-name provider and falls back to the kind and number when
/// it can't be read (a missing catalog right, a deleted record or a failed
/// request); `…` while loading. One line, ellipsized, with the full text in a
/// tooltip (constitution §VI).
class VoucherFacilityName extends ConsumerWidget {
  const VoucherFacilityName({super.key, required this.facilityId, this.name});

  final int facilityId;

  /// The server's joined name, shown before any lookup.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final String text =
        name ??
        ref
            .watch(facilityDisplayNameProvider(facilityId))
            .when(
              data: (resolved) =>
                  resolved ?? entityRef(l10n, EntityKind.facility, facilityId),
              loading: () => '…',
              error: (_, _) => entityRef(l10n, EntityKind.facility, facilityId),
            );
    return Tooltip(
      message: text,
      child: Text(text, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}
