import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/design/design_theme_extensions.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/record_form_actions.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/label_multi_picker.dart';
import 'package:mbe_ui/core/widgets/product_photo.dart';
import 'package:mbe_ui/core/widgets/product_photo_preview.dart';
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/sat_catalog_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/label_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/sat_catalog_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/presentation/product_form_controller.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/widgets/form_error_banner.dart';
import 'package:mbe_ui/core/widgets/inline_error_text.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// Create / view / edit screen for a single product (FR-003..FR-009,
/// FR-013, FR-014, FR-015). [productId] is `null` in create mode.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    this.productId,
    this.forceReadOnly = false,
  });

  final int? productId;

  /// Forces read-only rendering regardless of update permission — set when
  /// navigated to via the View row action rather than Edit (FR-006,
  /// research.md §5), read from the `?view=true` query parameter.
  final bool forceReadOnly;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool get _isEdit => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      // Load after the first frame so the provider is already mounted.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(productFormControllerProvider.notifier)
            .loadForEdit(widget.productId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(productFormControllerProvider);
    final controller = ref.read(productFormControllerProvider.notifier);
    final access = ref.watch(accessControlProvider);
    final canCreate = access.can(SystemObject.products, AccessRight.create);
    final canUpdate = access.can(SystemObject.products, AccessRight.update);
    final readOnly = (_isEdit && !canUpdate) || widget.forceReadOnly;
    final l10n = AppLocalizations.of(context)!;
    final allLabels = ref.watch(allLabelsProvider).value ?? <LabelItem>[];
    final satRepo = ref.read(satCatalogRepositoryProvider);
    final supplierRepo = ref.read(supplierRepositoryProvider);

    final title = readOnly
        ? l10n.viewProductTitle
        : (_isEdit ? l10n.editProductTitle : l10n.newProductTitle);

    if (formState.loading) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: '/products'),
          title: Text(title),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // A saved product whose photo upload failed stays open so the error shows
    // and the next save retries the upload.
    // Close once, when the work finishes: a rebuild while closing can't pop
    // the route underneath as well (#350).
    ref.listen(productFormControllerProvider, (previous, next) {
      final closing = (next.saved && next.error == null) || next.deleted;
      final wasClosing =
          previous != null &&
          ((previous.saved && previous.error == null) || previous.deleted);
      if (!closing || wasClosing) return;
      context.pop();
    });

    final fieldsEnabled = !formState.submitting && !readOnly;
    final canSave = !widget.forceReadOnly && (_isEdit ? canUpdate : canCreate);
    final canDelete =
        _isEdit &&
        !readOnly &&
        access.can(SystemObject.products, AccessRight.delete);
    final canEditPhoto = canSave;
    final hasPhoto =
        formState.pendingPhotoBytes != null ||
        (formState.photo != null && !formState.photoMarkedForRemoval);

    final mode = !_isEdit
        ? RecordFormMode.create
        : (readOnly ? RecordFormMode.view : RecordFormMode.edit);

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: '/products'),
        title: Text(title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ResponsiveFormGrid(
          // Two columns is the widest this form uses — the text fields read
          // best paired rather than in three narrow columns (US2, FR-009).
          maxColumns: 2,
          children: [
            if (formState.error != null)
              FormGridChild(
                span: FormGridSpan.full,
                FormErrorBanner(
                  headline: _localizeFormError(l10n, formState.error!),
                  cause: formState.errorCause,
                ),
              ),
            FormGridChild(
              span: FormGridSpan.full,
              _PhotoSection(
                formState: formState,
                controller: controller,
                canEditPhoto: canEditPhoto,
                hasPhoto: hasPhoto,
                photoError: _localizeFieldError(
                  l10n,
                  formState.fieldErrors['photo'],
                ),
                onPick: () => _pickPhoto(controller),
                uploadLabel: l10n.uploadPhotoButton,
                replaceLabel: l10n.replacePhotoButton,
                removeLabel: l10n.removePhotoButton,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('code_field'),
                initialValue: formState.code,
                decoration: InputDecoration(
                  labelText: l10n.codeLabel,
                  errorText: _localizeFieldError(
                    l10n,
                    formState.fieldErrors['code'],
                  ),
                ),
                enabled: fieldsEnabled,
                onChanged: controller.codeChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('name_field'),
                initialValue: formState.name,
                decoration: InputDecoration(
                  labelText: l10n.nameLabel,
                  errorText: _localizeFieldError(
                    l10n,
                    formState.fieldErrors['name'],
                  ),
                ),
                enabled: fieldsEnabled,
                onChanged: controller.nameChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('sku_field'),
                initialValue: formState.sku,
                decoration: InputDecoration(labelText: l10n.skuLabel),
                enabled: fieldsEnabled,
                onChanged: controller.skuChanged,
              ),
            ),
            FormGridChild(
              CatalogEntityPicker<SatCatalogItem>(
                key: const Key('unit_of_measurement_field'),
                label: l10n.unitOfMeasurementLabel,
                displayStringForOption: (item) => item.description != null
                    ? '${item.code} — ${item.description}'
                    : item.code,
                optionsBuilder: (query) async {
                  final result = await satRepo.listUnitsOfMeasurement(
                    search: query.isEmpty ? null : query,
                  );
                  return result.items;
                },
                onSelected: controller.unitSelected,
                initialDisplayText:
                    formState.unitOfMeasurementDisplayText.isNotEmpty
                    ? formState.unitOfMeasurementDisplayText
                    : formState.unitOfMeasurementCode,
                errorText: _localizeFieldError(
                  l10n,
                  formState.fieldErrors['unitOfMeasurementCode'],
                ),
                enabled: fieldsEnabled,
              ),
            ),
            FormGridChild(
              CatalogEntityPicker<SupplierListItem>(
                key: const Key('supplier_field'),
                label: l10n.supplierLabel,
                displayStringForOption: (item) => '${item.code} — ${item.name}',
                optionsBuilder: (query) async {
                  final result = await supplierRepo.list(
                    search: query.isEmpty ? null : query,
                  );
                  return result.items;
                },
                onSelected: controller.supplierSelected,
                initialDisplayText: formState.supplierName ?? '',
                enabled: fieldsEnabled,
              ),
            ),
            if (fieldsEnabled || formState.satKeyCode != null)
              FormGridChild(
                CatalogEntityPicker<SatCatalogItem>(
                  key: const Key('sat_key_field'),
                  label: l10n.satKeyLabel,
                  displayStringForOption: (item) => item.description != null
                      ? '${item.code} — ${item.description}'
                      : item.code,
                  optionsBuilder: (query) async {
                    final result = await satRepo.listProductServices(
                      search: query.isEmpty ? null : query,
                    );
                    return result.items;
                  },
                  onSelected: controller.satKeySelected,
                  initialDisplayText: formState.satKeyDisplayText ?? '',
                  enabled: fieldsEnabled,
                ),
              ),
            FormGridChild(
              TextFormField(
                key: const Key('brand_field'),
                initialValue: formState.brand,
                decoration: InputDecoration(labelText: l10n.brandLabel),
                enabled: fieldsEnabled,
                onChanged: controller.brandChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('model_field'),
                initialValue: formState.model,
                decoration: InputDecoration(labelText: l10n.modelLabel),
                enabled: fieldsEnabled,
                onChanged: controller.modelChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('bar_code_field'),
                initialValue: formState.barCode,
                decoration: InputDecoration(
                  labelText: l10n.barCodeLabel,
                  errorText: _localizeFieldError(
                    l10n,
                    formState.fieldErrors['barCode'],
                  ),
                ),
                enabled: fieldsEnabled,
                onChanged: controller.barCodeChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('location_field'),
                initialValue: formState.location,
                decoration: InputDecoration(labelText: l10n.locationLabel),
                enabled: fieldsEnabled,
                onChanged: controller.locationChanged,
              ),
            ),
            FormGridChild(
              TextFormField(
                key: const Key('tax_rate_field'),
                initialValue: formState.taxRate,
                decoration: InputDecoration(labelText: l10n.taxRateLabel),
                enabled: fieldsEnabled,
                onChanged: controller.taxRateChanged,
              ),
            ),
            // Spec 049 FR-005: a multi-currency control. Hidden, the form still
            // carries the product's own currency (MXN for a new product).
            if (ref.watch(multiCurrencyEnabledProvider))
              FormGridChild(
                DropdownButtonFormField<Currency>(
                  key: const Key('currency_field'),
                  style: Theme.of(context).dropdownValue,
                  initialValue: formState.currency,
                  decoration: InputDecoration(labelText: l10n.currencyLabel),
                  items: [
                    for (final currency in Currency.values)
                      DropdownMenuItem(
                        value: currency,
                        child: Text(_currencyLabel(l10n, currency)),
                      ),
                  ],
                  onChanged: !fieldsEnabled
                      ? null
                      : (currency) {
                          if (currency != null) {
                            controller.currencyChanged(currency);
                          }
                        },
                ),
              ),
            FormGridChild(
              span: FormGridSpan.full,
              TextFormField(
                key: const Key('comment_field'),
                initialValue: formState.comment,
                decoration: InputDecoration(labelText: l10n.commentLabel),
                enabled: fieldsEnabled,
                onChanged: controller.commentChanged,
                maxLines: 3,
              ),
            ),
            const FormGridChild(
              span: FormGridSpan.full,
              Divider(key: Key('attributes_divider_top')),
            ),
            FormGridChild(
              span: FormGridSpan.full,
              _SwitchesLabelsBand(
                switches: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SwitchListTile(
                      key: const Key('stockable_switch'),
                      title: Text(l10n.stockableLabel),
                      value: formState.stockable,
                      onChanged: fieldsEnabled
                          ? controller.stockableChanged
                          : null,
                    ),
                    SwitchListTile(
                      key: const Key('perishable_switch'),
                      title: Text(l10n.perishableLabel),
                      value: formState.perishable,
                      onChanged: fieldsEnabled
                          ? controller.perishableChanged
                          : null,
                    ),
                    SwitchListTile(
                      key: const Key('seriable_switch'),
                      title: Text(l10n.seriableLabel),
                      value: formState.seriable,
                      onChanged: fieldsEnabled
                          ? controller.seriableChanged
                          : null,
                    ),
                    SwitchListTile(
                      key: const Key('purchasable_switch'),
                      title: Text(l10n.purchasableLabel),
                      value: formState.purchasable,
                      onChanged: fieldsEnabled
                          ? controller.purchasableChanged
                          : null,
                    ),
                    SwitchListTile(
                      key: const Key('salable_switch'),
                      title: Text(l10n.salableLabel),
                      value: formState.salable,
                      onChanged: fieldsEnabled
                          ? controller.salableChanged
                          : null,
                    ),
                    SwitchListTile(
                      key: const Key('invoiceable_switch'),
                      title: Text(l10n.invoiceableLabel),
                      value: formState.invoiceable,
                      onChanged: fieldsEnabled
                          ? controller.invoiceableChanged
                          : null,
                    ),
                  ],
                ),
                labels: allLabels.isNotEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.labelsLabel,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          LabelMultiPicker(
                            key: const Key('label_multi_picker'),
                            labels: allLabels,
                            selectedIds: formState.labelIds,
                            onChanged: (newIds) {
                              final current = formState.labelIds;
                              final toggled = newIds.length > current.length
                                  ? newIds.firstWhere(
                                      (id) => !current.contains(id),
                                    )
                                  : current.firstWhere(
                                      (id) => !newIds.contains(id),
                                    );
                              controller.labelToggled(toggled);
                            },
                            enabled: fieldsEnabled,
                          ),
                        ],
                      )
                    : null,
              ),
            ),
            const FormGridChild(
              span: FormGridSpan.full,
              Divider(key: Key('attributes_divider_bottom')),
            ),
            FormGridChild(
              span: FormGridSpan.full,
              RecordFormActions(
                mode: mode,
                saveLabel: l10n.saveButton,
                editLabel: l10n.editRecordTooltip,
                deleteLabel: l10n.deleteProductButton,
                isSubmitting: formState.submitting,
                editKey: const Key('edit_product_button'),
                saveKey: const Key('save_button'),
                deleteKey: const Key('delete_product_button'),
                leading: [
                  // Spec 071 FR-013a: only while read-only (a View, or no
                  // products update), never while editing or creating, and
                  // with WarehouseStockReport (SystemObject 67) read.
                  if (mode == RecordFormMode.view &&
                      widget.productId != null &&
                      access.can(
                        SystemObject.warehouseStockReport,
                        AccessRight.read,
                      ))
                    OutlinedButton.icon(
                      key: const Key('view_stock_button'),
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: Text(l10n.catalogViewStockButton),
                      onPressed: () => context.push(
                        '/inventory/stock/products/${widget.productId}',
                      ),
                    ),
                ],
                onEdit: (canUpdate && widget.productId != null)
                    ? () => context.replace('/products/${widget.productId}')
                    : null,
                onSave: canSave
                    ? (_isEdit || formState.productId != null
                          ? controller.submitUpdate
                          : controller.submitCreate)
                    : null,
                onDelete: canDelete ? controller.delete : null,
                deleteConfirmation: RecordDeleteConfirmation(
                  title: l10n.deleteProductConfirmTitle,
                  message: l10n.deleteProductConfirmMessage(formState.code),
                  confirmLabel: l10n.deleteButton,
                  cancelLabel: l10n.cancelButton,
                  confirmKey: const Key('confirm_delete_product_button'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the native file picker restricted to JPEG/PNG and stages the
  /// result via [ProductFormController.photoPicked] (FR-003, FR-004).
  /// Client-side type/size validation happens in the controller, not here.
  Future<void> _pickPhoto(ProductFormController controller) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = result?.files.singleOrNull;
    final bytes = file?.bytes;
    if (file == null || bytes == null) return;
    controller.photoPicked(bytes, file.name);
  }
}

/// Lays the boolean attribute [switches] and the (optional) [labels] section
/// into a two-column band on non-compact viewports — switches on the left,
/// labels on the right — reclaiming the horizontal space each switch row
/// otherwise wastes (FR-013). On compact widths they stack vertically, and
/// when there are no labels the switches occupy the full width.
class _SwitchesLabelsBand extends StatelessWidget {
  const _SwitchesLabelsBand({required this.switches, this.labels});

  final Widget switches;
  final Widget? labels;

  @override
  Widget build(BuildContext context) {
    if (labels == null) return switches;

    if (LayoutBreakpoints.isCompact(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [switches, labels!],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 32,
      children: [
        Expanded(child: switches),
        Expanded(child: labels!),
      ],
    );
  }
}

/// The product photo thumbnail plus its edit affordances (upload / replace /
/// remove) and any photo field error. Rendered as a full-width row in the
/// responsive form grid (FR-012).
class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.formState,
    required this.controller,
    required this.canEditPhoto,
    required this.hasPhoto,
    required this.photoError,
    required this.onPick,
    required this.uploadLabel,
    required this.replaceLabel,
    required this.removeLabel,
  });

  final ProductFormState formState;
  final ProductFormController controller;
  final bool canEditPhoto;
  final bool hasPhoto;
  final String? photoError;
  final VoidCallback onPick;
  final String uploadLabel;
  final String replaceLabel;
  final String removeLabel;

  Widget _thumbnail(BuildContext context) {
    if (formState.pendingPhotoBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.memory(
          formState.pendingPhotoBytes!,
          width: 168,
          height: 168,
          fit: BoxFit.contain,
        ),
      );
    }
    final photo = formState.photoMarkedForRemoval ? null : formState.photo;
    return ProductPhoto(
      photoUrl: photo,
      size: 168,
      onTap: photo == null
          ? null
          : () => showProductPhotoPreview(
              context,
              photoUrl: photo,
              title: formState.name,
            ),
    );
  }

  /// The upload / replace+remove controls, or `null` for read-only users.
  /// [horizontal] left-aligns them (beside the thumbnail); otherwise they
  /// center (stacked below the thumbnail on compact).
  Widget? _actions({required bool horizontal}) {
    if (!canEditPhoto) return null;
    final children = hasPhoto
        ? [
            TextButton.icon(
              key: const Key('replace_photo_button'),
              onPressed: formState.submitting ? null : onPick,
              icon: const Icon(Icons.upload),
              label: Text(replaceLabel),
            ),
            TextButton.icon(
              key: const Key('remove_photo_button'),
              onPressed: formState.submitting
                  ? null
                  : controller.photoRemoveRequested,
              icon: const Icon(Icons.delete_outline),
              label: Text(removeLabel),
            ),
          ]
        : [
            TextButton.icon(
              key: const Key('upload_photo_button'),
              onPressed: formState.submitting ? null : onPick,
              icon: const Icon(Icons.upload),
              label: Text(uploadLabel),
            ),
          ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    // On compact widths, stack the actions below the thumbnail to avoid a
    // horizontal overflow; otherwise place them beside it, reclaiming the row
    // (FR-012, spec.md Edge Cases).
    final compact = LayoutBreakpoints.isCompact(context);
    final actions = _actions(horizontal: !compact);
    final thumbnail = Padding(
      padding: EdgeInsets.all(Theme.of(context).spacing.xs),
      child: _thumbnail(context),
    );

    final Widget media;
    if (actions == null) {
      media = thumbnail;
    } else if (compact) {
      media = Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [thumbnail, actions],
      );
    } else {
      media = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 16,
        children: [thumbnail, actions],
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        // Uniform 4px gap, only ever between `media` and the error text
        // below it — `spacing` supplies no gap when `photoError` is null and
        // the collection-if evaluates away (spec 028 US2).
        spacing: 4,
        children: [
          media,
          if (photoError case final error?) InlineErrorText(error),
        ],
      ),
    );
  }
}

String _currencyLabel(AppLocalizations l10n, Currency currency) =>
    switch (currency) {
      Currency.mxn => l10n.currencyMxnLabel,
      Currency.usd => l10n.currencyUsdLabel,
      Currency.eur => l10n.currencyEurLabel,
    };

/// Localizes a [ProductFormErrorCode] for [ProductFormState.error].
/// Falls back to the raw value for codes this UI doesn't recognize (e.g.
/// a server-provided message that isn't one of our codes).
String _localizeFormError(AppLocalizations l10n, String code) {
  switch (code) {
    case ProductFormErrorCode.loadFailed:
      return l10n.productLoadFailedError;
    case ProductFormErrorCode.createFailed:
      return l10n.productCreateFailedError;
    case ProductFormErrorCode.updateFailed:
      return l10n.productUpdateFailedError;
    case ProductFormErrorCode.deleteFailed:
      return l10n.productDeleteFailedError;
    case ProductFormErrorCode.createPermissionDenied:
      return l10n.productCreatePermissionDeniedError;
    case ProductFormErrorCode.updatePermissionDenied:
      return l10n.productUpdatePermissionDeniedError;
    case ProductFormErrorCode.deletePermissionDenied:
      return l10n.productDeletePermissionDeniedError;
    case ProductFormErrorCode.photoUploadFailed:
      return l10n.productPhotoUploadFailedError;
    default:
      return code;
  }
}

/// Localizes a [ProductFormState.fieldErrors] entry. Server-provided
/// messages (e.g. a duplicate-code rejection) aren't one of
/// [ProductFormErrorCode]'s values, so they pass through unchanged.
String? _localizeFieldError(AppLocalizations l10n, String? code) {
  if (code == null) return null;
  switch (code) {
    case ProductFormErrorCode.codeRequired:
      return l10n.productCodeRequiredError;
    case ProductFormErrorCode.codeWhitespace:
      return l10n.productCodeWhitespaceError;
    case ProductFormErrorCode.codeTooLong:
      return l10n.productCodeTooLongError;
    case ProductFormErrorCode.nameLength:
      return l10n.productNameLengthError;
    case ProductFormErrorCode.unitRequired:
      return l10n.productUnitRequiredError;
    case ProductFormErrorCode.barCodeInvalid:
      return l10n.productBarCodeInvalidError;
    case ProductFormErrorCode.photoInvalidType:
      return l10n.productPhotoInvalidTypeError;
    case ProductFormErrorCode.photoTooLarge:
      return l10n.productPhotoTooLargeError;
    default:
      return localizeValidationType(code, l10n) ?? code;
  }
}
