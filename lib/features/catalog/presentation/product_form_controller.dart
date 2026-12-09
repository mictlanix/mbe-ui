import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/sat_catalog_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/presentation/products_list_controller.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';

part 'product_form_controller.freezed.dart';
part 'product_form_controller.g.dart';

/// Error codes for [ProductFormState.error]/`fieldErrors`, mapped to
/// localized text in the UI layer (`product_detail_screen.dart`) since this
/// controller has no `BuildContext`/`AppLocalizations` access.
abstract final class ProductFormErrorCode {
  static const codeRequired = 'codeRequired';
  static const codeWhitespace = 'codeWhitespace';
  static const codeTooLong = 'codeTooLong';
  static const nameLength = 'nameLength';
  static const unitRequired = 'unitRequired';
  static const barCodeInvalid = 'barCodeInvalid';
  static const loadFailed = 'loadFailed';
  static const createFailed = 'createFailed';
  static const updateFailed = 'updateFailed';
  static const deleteFailed = 'deleteFailed';
  static const createPermissionDenied = 'createPermissionDenied';
  static const updatePermissionDenied = 'updatePermissionDenied';
  static const deletePermissionDenied = 'deletePermissionDenied';
  static const photoInvalidType = 'photoInvalidType';
  static const photoTooLarge = 'photoTooLarge';
  static const photoUploadFailed = 'photoUploadFailed';
}

/// Matches mbe-api's `image_service._MAX_BYTES` (research.md §2).
const _maxPhotoBytes = 2 * 1024 * 1024;
const _validPhotoExtensions = ['.jpg', '.jpeg', '.png'];

/// Create/edit form state for a single product. Local UI state, not
/// persisted (constitution §II). [productId] is `null` in create mode.
@freezed
abstract class ProductFormState with _$ProductFormState {
  const factory ProductFormState({
    int? productId,
    @Default('') String code,
    @Default('') String name,
    @Default('') String sku,
    String? brand,
    String? model,
    String? barCode,
    String? location,

    /// The product's currently-saved photo URL (FR-001), loaded via
    /// [loadForEdit]. `null` in create mode until a photo is staged
    /// (data-model.md "ProductFormState").
    String? photo,

    /// In-memory bytes of a newly-picked image file, staged but not yet
    /// uploaded (FR-010 — applies only on save). `null` if nothing has been
    /// picked since the form was opened/loaded (data-model.md
    /// "ProductFormState").
    Uint8List? pendingPhotoBytes,

    /// Original filename of [pendingPhotoBytes], used only for the
    /// upload's multipart filename.
    String? pendingPhotoFilename,

    /// `true` if the user chose "remove photo" since the form was
    /// opened/loaded, and no new photo has been picked since. Mutually
    /// exclusive with a non-null [pendingPhotoBytes].
    @Default(false) bool photoMarkedForRemoval,
    @Default('') String unitOfMeasurementCode,
    @Default('') String unitOfMeasurementDisplayText,
    String? satKeyCode,
    String? satKeyDisplayText,
    int? supplierId,
    String? supplierName,
    @Default(<int>[]) List<int> labelIds,
    String? taxRate,
    @Default(Currency.mxn) Currency currency,
    String? comment,
    @Default(false) bool stockable,
    @Default(false) bool perishable,
    @Default(false) bool seriable,
    @Default(false) bool purchasable,
    @Default(false) bool salable,
    @Default(false) bool invoiceable,
    @Default(false) bool loading,
    @Default(false) bool submitting,
    @Default(false) bool saved,

    /// `true` after a successful hard [ProductFormController.delete] call
    /// (FR-016a) — the screen pops back to the list on this, mirroring
    /// [saved].
    @Default(false) bool deleted,
    String? error,

    /// The server-provided detail behind [error] (e.g. mbe-api's `detail`
    /// string on a `404`/`5xx`), shown alongside the localized [error]
    /// message since it can't be localized client-side. `null` for
    /// client-side-only errors (validation, permission checks).
    AppError? errorCause,
    @Default(<String, String>{}) Map<String, String> fieldErrors,
  }) = _ProductFormState;
}

/// Manages the create (and, from US3, edit) product form (FR-003..FR-007,
/// FR-009, FR-014, FR-015).
@riverpod
class ProductFormController extends _$ProductFormController {
  @override
  ProductFormState build() => const ProductFormState();

  void codeChanged(String v) => state = state.copyWith(
    code: v,
    error: null,
    errorCause: null,
    fieldErrors: const {},
  );

  void nameChanged(String v) => state = state.copyWith(
    name: v,
    error: null,
    errorCause: null,
    fieldErrors: const {},
  );

  void skuChanged(String v) => state = state.copyWith(sku: v);

  void brandChanged(String v) => state = state.copyWith(brand: v);
  void modelChanged(String v) => state = state.copyWith(model: v);

  void barCodeChanged(String v) => state = state.copyWith(
    barCode: v,
    error: null,
    errorCause: null,
    fieldErrors: const {},
  );

  void locationChanged(String v) => state = state.copyWith(location: v);

  void supplierSelected(SupplierListItem? item) => state = state.copyWith(
    supplierId: item?.supplierId,
    supplierName: item?.name,
  );

  void unitSelected(SatCatalogItem item) => state = state.copyWith(
    unitOfMeasurementCode: item.code,
    unitOfMeasurementDisplayText: item.description != null
        ? '${item.code} — ${item.description}'
        : item.code,
    fieldErrors: Map.of(state.fieldErrors)..remove('unitOfMeasurementCode'),
    error: null,
    errorCause: null,
  );

  void satKeySelected(SatCatalogItem? item) => state = state.copyWith(
    satKeyCode: item?.code,
    satKeyDisplayText: item != null
        ? (item.description != null
              ? '${item.code} — ${item.description}'
              : item.code)
        : null,
  );

  void labelToggled(int labelId) {
    final updated = List<int>.from(state.labelIds);
    if (updated.contains(labelId)) {
      updated.remove(labelId);
    } else {
      updated.add(labelId);
    }
    state = state.copyWith(labelIds: updated);
  }

  void taxRateChanged(String v) => state = state.copyWith(taxRate: v);
  void currencyChanged(Currency v) => state = state.copyWith(currency: v);
  void commentChanged(String v) => state = state.copyWith(comment: v);

  void stockableChanged(bool v) => state = state.copyWith(stockable: v);
  void perishableChanged(bool v) => state = state.copyWith(perishable: v);
  void seriableChanged(bool v) => state = state.copyWith(seriable: v);
  void purchasableChanged(bool v) => state = state.copyWith(purchasable: v);
  void salableChanged(bool v) => state = state.copyWith(salable: v);
  void invoiceableChanged(bool v) => state = state.copyWith(invoiceable: v);

  /// Stages a newly-picked image file for upload on save (FR-003, FR-004,
  /// FR-010). Validates type (JPEG/PNG by extension) and size (≤2 MB,
  /// FR-006, FR-007) client-side before staging; rejects with a field error
  /// and leaves any previously-staged/saved photo untouched on failure.
  /// Clears [ProductFormState.photoMarkedForRemoval] on success — picking a
  /// new photo supersedes a pending removal (data-model.md "State
  /// transitions").
  void photoPicked(Uint8List bytes, String filename) {
    final lower = filename.toLowerCase();
    if (!_validPhotoExtensions.any(lower.endsWith)) {
      state = state.copyWith(
        fieldErrors: {
          ...state.fieldErrors,
          'photo': ProductFormErrorCode.photoInvalidType,
        },
      );
      return;
    }
    if (bytes.length > _maxPhotoBytes) {
      state = state.copyWith(
        fieldErrors: {
          ...state.fieldErrors,
          'photo': ProductFormErrorCode.photoTooLarge,
        },
      );
      return;
    }

    final fieldErrors = {...state.fieldErrors}..remove('photo');
    state = state.copyWith(
      pendingPhotoBytes: bytes,
      pendingPhotoFilename: filename,
      photoMarkedForRemoval: false,
      fieldErrors: fieldErrors,
    );
  }

  /// Marks the current photo for removal on save (FR-005). No-ops when
  /// there is no current photo and nothing staged (spec.md Edge Cases).
  /// Clears any staged [ProductFormState.pendingPhotoBytes] — removal and a
  /// new pick are mutually exclusive.
  void photoRemoveRequested() {
    if (state.photo == null && state.pendingPhotoBytes == null) return;
    state = state.copyWith(
      photoMarkedForRemoval: true,
      pendingPhotoBytes: null,
      pendingPhotoFilename: null,
    );
  }

  /// Loads an existing product into the form for viewing/editing (FR-008,
  /// FR-009). Whether the form renders read-only (FR-013) is derived
  /// reactively in the screen from `accessControlProvider`, not snapshotted
  /// here — `ref.read` at this one-shot async call site could race with
  /// `authProvider`'s own async session restore.
  Future<void> loadForEdit(int productId) async {
    state = state.copyWith(loading: true, error: null, errorCause: null);
    try {
      final product = await ref
          .read(productRepositoryProvider)
          .get(productId: productId);
      state = ProductFormState(
        productId: product.productId,
        code: product.code,
        name: product.name,
        sku: product.sku ?? '',
        brand: product.brand,
        model: product.model,
        barCode: product.barCode,
        location: product.location,
        photo: product.photo,
        unitOfMeasurementCode: product.unitOfMeasurementCode,
        unitOfMeasurementDisplayText:
            '${product.unitOfMeasurementCode} — ${product.unitOfMeasurementName}',
        satKeyCode: product.satKeyCode,
        satKeyDisplayText: product.satKeyCode != null
            ? '${product.satKeyCode}'
                  '${product.satKeyDescription != null ? ' — ${product.satKeyDescription}' : ''}'
            : null,
        supplierId: product.supplierId,
        supplierName: product.supplierName,
        labelIds: product.labels.map((l) => l.labelId).toList(),
        taxRate: product.taxRate,
        comment: product.comment,
        stockable: product.stockable,
        perishable: product.perishable,
        seriable: product.seriable,
        purchasable: product.purchasable,
        salable: product.salable,
        invoiceable: product.invoiceable,
        currency: Currency.fromValue(product.currency) ?? Currency.mxn,
      );
    } on AppError catch (e) {
      state = state.copyWith(
        loading: false,
        error: ProductFormErrorCode.loadFailed,
        errorCause: e,
      );
    }
  }

  /// Client-side validation mirroring contracts/mbe-api-products.md
  /// (FR-005, FR-006, FR-007) so the form fails fast before a round-trip.
  Map<String, String> _validate() {
    final errors = <String, String>{};

    final code = state.code;
    if (code.isEmpty) {
      errors['code'] = ProductFormErrorCode.codeRequired;
    } else if (code.contains(RegExp(r'\s'))) {
      errors['code'] = ProductFormErrorCode.codeWhitespace;
    } else if (code.length > 25) {
      errors['code'] = ProductFormErrorCode.codeTooLong;
    }

    if (state.name.length < 4 || state.name.length > 250) {
      errors['name'] = ProductFormErrorCode.nameLength;
    }

    if (state.unitOfMeasurementCode.trim().isEmpty) {
      errors['unitOfMeasurementCode'] = ProductFormErrorCode.unitRequired;
    }

    final barCode = state.barCode;
    if (barCode != null &&
        barCode.isNotEmpty &&
        !RegExp(r'^\d{13}$').hasMatch(barCode)) {
      errors['barCode'] = ProductFormErrorCode.barCodeInvalid;
    }

    return errors;
  }

  /// Creates the product (FR-003, FR-015). No-ops with a field-level error
  /// summary if client-side validation fails; re-checks the caller's
  /// `products` create privilege immediately before submitting, since it
  /// may have been revoked since the form was opened (spec.md Edge Cases).
  Future<void> submitCreate() async {
    final fieldErrors = _validate();
    if (fieldErrors.isNotEmpty) {
      state = state.copyWith(
        fieldErrors: fieldErrors,
        error: null,
        errorCause: null,
        saved: false,
      );
      return;
    }

    if (!ref
        .read(accessControlProvider)
        .can(SystemObject.products, AccessRight.create)) {
      state = state.copyWith(
        error: ProductFormErrorCode.createPermissionDenied,
        errorCause: null,
      );
      return;
    }

    state = state.copyWith(
      submitting: true,
      saved: false,
      error: null,
      errorCause: null,
      fieldErrors: const {},
    );
    try {
      final product = await ref
          .read(productRepositoryProvider)
          .create(
            code: state.code,
            name: state.name,
            unitOfMeasurement: state.unitOfMeasurementCode,
            sku: _orNull(state.sku),
            brand: _orNull(state.brand),
            model: _orNull(state.model),
            barCode: _orNull(state.barCode),
            location: _orNull(state.location),
            taxRate: _orNull(state.taxRate),
            comment: _orNull(state.comment),
            stockable: state.stockable,
            perishable: state.perishable,
            seriable: state.seriable,
            purchasable: state.purchasable,
            salable: state.salable,
            invoiceable: state.invoiceable,
            supplier: state.supplierId,
            key: state.satKeyCode,
            currency: state.currency.value,
            labels: state.labelIds,
          );
      ref.invalidate(productsListControllerProvider);
      // Kept so that, if the photo upload fails, the retry updates this
      // product instead of creating a duplicate.
      state = state.copyWith(productId: product.productId);

      final pendingBytes = state.pendingPhotoBytes;
      if (pendingBytes != null) {
        try {
          final withPhoto = await ref
              .read(productRepositoryProvider)
              .uploadPhoto(
                productId: product.productId,
                bytes: pendingBytes,
                filename: state.pendingPhotoFilename!,
              );
          ref.invalidate(productsListControllerProvider);
          state = state.copyWith(
            submitting: false,
            saved: true,
            photo: withPhoto.photo,
            pendingPhotoBytes: null,
            pendingPhotoFilename: null,
          );
        } on AppError catch (e) {
          state = state.copyWith(
            submitting: false,
            saved: true,
            error: ProductFormErrorCode.photoUploadFailed,
            errorCause: e,
          );
        }
      } else {
        state = state.copyWith(submitting: false, saved: true);
      }
    } on AppError catch (e) {
      if (e is ValidationError) {
        state = state.copyWith(
          submitting: false,
          fieldErrors: _fieldErrorsFromServer(e),
        );
      } else {
        state = state.copyWith(
          submitting: false,
          error: ProductFormErrorCode.createFailed,
          errorCause: e,
        );
      }
    }
  }

  /// Saves edits to the loaded product (FR-009), subject to the same
  /// validation as [submitCreate] (FR-009). Re-checks the caller's
  /// `products` update privilege immediately before submitting (spec.md
  /// Edge Cases). No-ops if no product has been loaded.
  Future<void> submitUpdate() async {
    final productId = state.productId;
    if (productId == null) return;

    final fieldErrors = _validate();
    if (fieldErrors.isNotEmpty) {
      state = state.copyWith(
        fieldErrors: fieldErrors,
        error: null,
        errorCause: null,
        saved: false,
      );
      return;
    }

    if (!ref
        .read(accessControlProvider)
        .can(SystemObject.products, AccessRight.update)) {
      state = state.copyWith(
        error: ProductFormErrorCode.updatePermissionDenied,
        errorCause: null,
      );
      return;
    }

    state = state.copyWith(
      submitting: true,
      saved: false,
      error: null,
      errorCause: null,
      fieldErrors: const {},
    );
    try {
      await ref
          .read(productRepositoryProvider)
          .update(
            productId: productId,
            code: state.code,
            name: state.name,
            unitOfMeasurement: state.unitOfMeasurementCode,
            sku: _orNull(state.sku),
            brand: _orNull(state.brand),
            model: _orNull(state.model),
            barCode: _orNull(state.barCode),
            location: _orNull(state.location),
            taxRate: _orNull(state.taxRate),
            comment: _orNull(state.comment),
            stockable: state.stockable,
            perishable: state.perishable,
            seriable: state.seriable,
            purchasable: state.purchasable,
            salable: state.salable,
            invoiceable: state.invoiceable,
            supplier: state.supplierId,
            key: state.satKeyCode,
            currency: state.currency.value,
            labels: state.labelIds,
          );
      ref.invalidate(productsListControllerProvider);
      ref.invalidate(productByIdProvider(productId));

      final pendingBytes = state.pendingPhotoBytes;
      if (pendingBytes != null) {
        try {
          final withPhoto = await ref
              .read(productRepositoryProvider)
              .uploadPhoto(
                productId: productId,
                bytes: pendingBytes,
                filename: state.pendingPhotoFilename!,
              );
          ref.invalidate(productsListControllerProvider);
          state = state.copyWith(
            submitting: false,
            saved: true,
            photo: withPhoto.photo,
            pendingPhotoBytes: null,
            pendingPhotoFilename: null,
          );
        } on AppError catch (e) {
          state = state.copyWith(
            submitting: false,
            saved: true,
            error: ProductFormErrorCode.photoUploadFailed,
            errorCause: e,
          );
        }
      } else if (state.photoMarkedForRemoval) {
        final withoutPhoto = await ref
            .read(productRepositoryProvider)
            .removePhoto(productId: productId);
        ref.invalidate(productsListControllerProvider);
        state = state.copyWith(
          submitting: false,
          saved: true,
          photo: withoutPhoto.photo,
          photoMarkedForRemoval: false,
        );
      } else {
        state = state.copyWith(submitting: false, saved: true);
      }
    } on AppError catch (e) {
      if (e is ValidationError) {
        state = state.copyWith(
          submitting: false,
          fieldErrors: _fieldErrorsFromServer(e),
        );
      } else {
        state = state.copyWith(
          submitting: false,
          error: ProductFormErrorCode.updateFailed,
          errorCause: e,
        );
      }
    }
  }

  /// Permanently deletes the loaded product (FR-016a) via
  /// `ProductRepository.delete` — a genuine hard delete, not the prior
  /// soft-deactivate. No-ops if no product has been loaded; unlike the
  /// former `deactivate()`, this is NOT gated by the product's status
  /// (FR-015 — an inactive product can still be deleted). Re-checks
  /// the caller's `products` delete privilege immediately before submitting
  /// (spec.md Edge Cases). A server rejection (e.g. referential integrity)
  /// is surfaced via `error`/`errorCause`, leaving the product in place
  /// (FR-016b).
  Future<void> delete() async {
    final productId = state.productId;
    if (productId == null) return;

    if (!ref
        .read(accessControlProvider)
        .can(SystemObject.products, AccessRight.delete)) {
      state = state.copyWith(
        error: ProductFormErrorCode.deletePermissionDenied,
        errorCause: null,
      );
      return;
    }

    state = state.copyWith(submitting: true, error: null, errorCause: null);
    try {
      await ref.read(productRepositoryProvider).delete(productId: productId);
      ref.invalidate(productsListControllerProvider);
      ref.invalidate(productByIdProvider(productId));
      state = state.copyWith(submitting: false, deleted: true);
    } on AppError catch (e) {
      state = state.copyWith(
        errorCause: e,
        submitting: false,
        error: ProductFormErrorCode.deleteFailed,
      );
    }
  }
}

String? _orNull(String? value) =>
    (value == null || value.isEmpty) ? null : value;

/// Maps mbe-api's `loc`-based field errors onto this form's field keys
/// (camelCase, matching the client-side validation in [_validate]) so
/// server-only rejections (e.g. a concurrent duplicate-code race) render
/// through the same field-error UI as client-side ones (FR-014).
Map<String, String> _fieldErrorsFromServer(ValidationError error) {
  const keyMap = {
    'bar_code': 'barCode',
    'unit_of_measurement': 'unitOfMeasurementCode',
  };
  final result = <String, String>{};
  for (final fieldError in error.errors) {
    final locKey = fieldError.loc.isNotEmpty ? fieldError.loc.last : 'error';
    result[keyMap[locKey] ?? locKey] = serverFieldValue(fieldError);
  }
  return result;
}
