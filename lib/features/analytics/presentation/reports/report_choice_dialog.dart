import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// What the user picked in the choice dialog: at least one is set.
typedef ReportChoice = ({int? customerId, int? salespersonId});

/// The choice dialog of "Pedidos de un cliente o vendedor" (spec 086
/// research R9, contracts/ui-contract.md "Choice dialog"): a customer and a
/// salesperson picker, each shown only when [canPickNeed] passes for it.
/// "Ver pedidos" is enabled once one is set. Answers `null` when the user
/// backs out.
Future<ReportChoice?> showReportChoiceDialog(BuildContext context) =>
    showResponsiveDialog<ReportChoice>(
      context,
      builder: (_) => const _ReportChoiceDialog(),
    );

class _ReportChoiceDialog extends ConsumerStatefulWidget {
  const _ReportChoiceDialog();

  @override
  ConsumerState<_ReportChoiceDialog> createState() =>
      _ReportChoiceDialogState();
}

class _ReportChoiceDialogState extends ConsumerState<_ReportChoiceDialog> {
  int? _customerId;
  int? _salespersonId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final access = ref.watch(accessControlProvider);
    final chosen = _customerId != null || _salespersonId != null;

    return ResponsiveDialog(
      key: const Key('reports_choice_dialog'),
      title: l10n.analyticsReportsChoiceTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          if (canPickNeed(access, NeedChoice.customer))
            CatalogEntityPicker<CustomerListItem>(
              key: const Key('reports_choice_customer'),
              label: l10n.analyticsReportsChoiceCustomer,
              displayStringForOption: (c) => c.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(customerRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (c) => setState(() => _customerId = c.customerId),
            ),
          if (canPickNeed(access, NeedChoice.salesperson))
            CatalogEntityPicker<EmployeeListItem>(
              key: const Key('reports_choice_salesperson'),
              label: l10n.analyticsReportsChoiceSalesperson,
              displayStringForOption: (e) => e.fullName,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(employeeRepositoryProvider)
                    .list(
                      search: search.isEmpty ? null : search,
                      salesPerson: true,
                    );
                return result.items;
              },
              onSelected: (e) => setState(() => _salespersonId = e.employeeId),
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        key: const Key('reports_choice_cancel'),
        label: l10n.cancelButton,
        onPressed: () => Navigator.of(context).pop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('reports_choice_confirm'),
        label: l10n.analyticsReportsChoiceConfirm,
        onPressed: chosen
            ? () => Navigator.of(context).pop<ReportChoice>((
                customerId: _customerId,
                salespersonId: _salespersonId,
              ))
            : null,
      ),
    );
  }
}
