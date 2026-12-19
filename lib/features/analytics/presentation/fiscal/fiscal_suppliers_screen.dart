import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Fiscal y proveedores (spec 091): Facturación and Compras por proveedor,
/// each present only with its family's rights. The sections arrive in the
/// stories' tasks; for now the page is its title.
class FiscalSuppliersScreen extends ConsumerWidget {
  const FiscalSuppliersScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      key: const Key('fiscal_scroll'),
      child: Text(l10n.fiscalSuppliersTitle),
    );
  }
}
