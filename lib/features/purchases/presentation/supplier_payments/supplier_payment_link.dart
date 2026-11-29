import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart';

/// A supplier payment's number where another screen mentions it (spec 082
/// research R3): a compact link that opens the payment for a user with
/// SupplierPayment (SystemObject 21) read, plain text for anyone else. Same
/// shape as `PurchaseOrderLink`.
class SupplierPaymentLink extends ConsumerWidget {
  const SupplierPaymentLink({super.key, required this.paymentId});

  final int paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canOpen = ref
        .watch(accessControlProvider)
        .can(SystemObject.supplierPayment, AccessRight.read);
    if (!canOpen) return RecordIdText('$paymentId');
    return TextButton(
      key: Key('sp_link_$paymentId'),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: AlignmentDirectional.centerStart,
      ),
      onPressed: () => context.push(supplierPaymentPath(paymentId)),
      // Inherits the button's link color; only the font becomes mono.
      child: RecordIdText.inherit('$paymentId'),
    );
  }
}
