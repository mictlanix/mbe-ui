import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';

/// A voucher's facility name (spec 081 research R3). Resolves the id through
/// the app's cached per-id display-name provider and falls back to `#id` when
/// it can't be read (a missing catalog right, a deleted record or a failed
/// request); `…` while loading. One line, ellipsized, with the full text in a
/// tooltip (constitution §VI).
class VoucherFacilityName extends ConsumerWidget {
  const VoucherFacilityName({super.key, required this.facilityId});

  final int facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref
        .watch(facilityDisplayNameProvider(facilityId))
        .when(
          data: (name) => name ?? '#$facilityId',
          loading: () => '…',
          error: (_, _) => '#$facilityId',
        );
    return Tooltip(
      message: text,
      child: Text(text, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}
