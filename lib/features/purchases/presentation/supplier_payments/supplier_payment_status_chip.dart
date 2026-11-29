import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A payment status's localized name (spec 082 research R4).
String supplierPaymentStatusLabel(
  AppLocalizations l10n,
  SupplierPaymentStatus status,
) => switch (status) {
  SupplierPaymentStatus.active => l10n.supplierPaymentStatusActive,
  SupplierPaymentStatus.cancelled => l10n.supplierPaymentStatusCancelled,
};

/// Active is success, cancelled is error, as customer payments are.
StatusLook supplierPaymentStatusLook(SupplierPaymentStatus status) =>
    switch (status) {
      SupplierPaymentStatus.active => (StatusTone.success, null),
      SupplierPaymentStatus.cancelled => (StatusTone.error, null),
    };

/// The payment's status chip, shared by the list and the detail screen.
class SupplierPaymentStatusChip extends StatelessWidget {
  const SupplierPaymentStatusChip({super.key, required this.status});

  final SupplierPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (tone, icon) = supplierPaymentStatusLook(status);
    return StatusChip<SupplierPaymentStatus>(
      key: const Key('supplier_payment_status_chip'),
      value: status,
      label: supplierPaymentStatusLabel(l10n, status),
      tone: tone,
      icon: icon,
    );
  }
}
