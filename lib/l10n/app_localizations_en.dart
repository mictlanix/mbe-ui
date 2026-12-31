// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get fieldRequired => 'Required';

  @override
  String get errorValidationGeneric => 'Please correct the highlighted fields.';

  @override
  String get errorAuthGeneric => 'Invalid username or password.';

  @override
  String get errorNotFoundGeneric => 'The requested item was not found.';

  @override
  String get errorServerGeneric =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get errorNetworkGeneric =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get errorUnreadableResponse =>
      'The app could not read the server\'s answer. You may need to update the app.';

  @override
  String get errorCreditHoldGeneric =>
      'This customer cannot be placed on credit right now.';

  @override
  String get viewActionTooltip => 'View';

  @override
  String get editActionTooltip => 'Edit';

  @override
  String get deleteActionTooltip => 'Delete';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get searchButtonTooltip => 'Search';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get forgotPasswordLink => 'Forgot your password?';

  @override
  String get loginTagline => 'All your operations, in one place.';

  @override
  String get loginSubhead =>
      'Catalogs, price lists, and sales for all your facilities, synced in real time.';

  @override
  String get changePasswordMenuTitle => 'Change password';

  @override
  String get appTitle => 'Mictlanix Business Essentials';

  @override
  String get homeMenuTitle => 'Home';

  @override
  String get homeWelcomeMessage => 'Welcome';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get usersMenuTitle => 'Users';

  @override
  String get userMenuLogout => 'Logout';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String userMenuFacilityFallback(int id) {
    return 'Facility $id';
  }

  @override
  String userMenuPosFallback(int id) {
    return 'POS $id';
  }

  @override
  String userMenuDrawerFallback(int id) {
    return 'Drawer $id';
  }

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get changePasswordButton => 'Change password';

  @override
  String get passwordChangedSuccess => 'Password changed successfully.';

  @override
  String get backButton => 'Back';

  @override
  String get recoverPasswordTitle => 'Recover Password';

  @override
  String get recoveryHelpText =>
      'Ask your administrator to generate a recovery token for your account, then enter it below along with your new password.';

  @override
  String get recoveryTokenLabel => 'Recovery token';

  @override
  String get setNewPasswordButton => 'Set new password';

  @override
  String get passwordResetSuccess =>
      'Password reset successfully. You can now sign in.';

  @override
  String get settingsMenuTitle => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceLabel => 'Appearance';

  @override
  String get settingsAppearanceLight => 'Light';

  @override
  String get settingsAppearanceDark => 'Dark';

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String get settingsTextSizeLabel => 'Text size';

  @override
  String get settingsTextSizeSmall => 'Small';

  @override
  String get settingsTextSizeNormal => 'Normal';

  @override
  String get settingsTextSizeLarge => 'Large';

  @override
  String get settingsTextSizeExtraLarge => 'Extra large';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageSpanish => 'Spanish';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSystem => 'Follow system';

  @override
  String get usersTitle => 'Users';

  @override
  String get newUserTooltip => 'New user';

  @override
  String get usersSearchLabel => 'Search by username or email';

  @override
  String get noUsersFound => 'No users found.';

  @override
  String get columnUsername => 'Username';

  @override
  String get columnEmail => 'Email';

  @override
  String get columnAdmin => 'Admin';

  @override
  String get columnStatus => 'Status';

  @override
  String get statusActive => 'Active';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get statusArchived => 'Archived';

  @override
  String get statusFilterLabel => 'Status';

  @override
  String get statusFilterAll => 'All';

  @override
  String get productsTitle => 'Products';

  @override
  String get newProductTooltip => 'New product';

  @override
  String get uploadPhotoButton => 'Upload photo';

  @override
  String get replacePhotoButton => 'Replace photo';

  @override
  String get removePhotoButton => 'Remove photo';

  @override
  String get productsSearchLabel => 'Search by code, name, brand, or model';

  @override
  String get productsStockableFilter => 'Stockable';

  @override
  String get productsSalableFilter => 'Salable';

  @override
  String get productsPurchasableFilter => 'Purchasable';

  @override
  String get productsPerishableFilter => 'Perishable';

  @override
  String get productsSeriableFilter => 'Seriable';

  @override
  String get productsInvoiceableFilter => 'Invoiceable';

  @override
  String get productsAttributesFilterLabel => 'Product attributes';

  @override
  String get productsSupplierFilter => 'Supplier';

  @override
  String get productsSupplierSearchHint => 'Search suppliers…';

  @override
  String get productsLabelFilter => 'Labels';

  @override
  String get advancedSearchButton => 'Advanced search';

  @override
  String get advancedSearchTitle => 'Advanced search';

  @override
  String advancedSearchAddButton(int count) {
    return 'Add ($count)';
  }

  @override
  String advancedSearchSelectionCount(int count) {
    return '$count selected';
  }

  @override
  String get advancedSearchClearSelection => 'Clear selection';

  @override
  String get advancedSearchNoSaleHint =>
      'Open this from a sale to add products';

  @override
  String get advancedSearchSkipped => 'These products could not be added:';

  @override
  String advancedSearchAdding(int done, int total) {
    return 'Adding $done of $total…';
  }

  @override
  String get labelUnavailableTooltip => 'No matching products';

  @override
  String labelWithCount(String name, int count) {
    return '$name ($count)';
  }

  @override
  String get filtersButton => 'Filters';

  @override
  String get filtersTooltip => 'Filters';

  @override
  String get clearAllFilters => 'Clear all';

  @override
  String get applyFilters => 'Apply';

  @override
  String get retryButton => 'Retry';

  @override
  String get clearFiltersButton => 'Clear filters';

  @override
  String get filteredEmptyTitle => 'No matches found';

  @override
  String get filteredEmptyMessage => 'Try adjusting or clearing your filters.';

  @override
  String get loadErrorTitle => 'Couldn\'t load this list';

  @override
  String get noProductsFound => 'No products found.';

  @override
  String get columnPhoto => 'Photo';

  @override
  String get columnCode => 'Code';

  @override
  String get copyCodeTooltip => 'Copy code';

  @override
  String get codeCopiedMessage => 'Code copied to clipboard';

  @override
  String get columnName => 'Name';

  @override
  String get columnBrand => 'Brand';

  @override
  String get columnUnit => 'Unit';

  @override
  String get newProductTitle => 'New Product';

  @override
  String get editProductTitle => 'Edit Product';

  @override
  String get viewProductTitle => 'View Product';

  @override
  String get codeLabel => 'Code';

  @override
  String get nameLabel => 'Name';

  @override
  String get skuLabel => 'SKU';

  @override
  String get unitOfMeasurementLabel => 'Unit of Measurement';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get satKeyLabel => 'SAT Product/Service Key';

  @override
  String get brandLabel => 'Brand';

  @override
  String get modelLabel => 'Model';

  @override
  String get barCodeLabel => 'Barcode';

  @override
  String get locationLabel => 'Bin Location';

  @override
  String get taxRateLabel => 'Tax Rate';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get commentLabel => 'Notes';

  @override
  String get stockableLabel => 'Stockable';

  @override
  String get perishableLabel => 'Perishable';

  @override
  String get seriableLabel => 'Seriable';

  @override
  String get purchasableLabel => 'Purchasable';

  @override
  String get salableLabel => 'Salable';

  @override
  String get invoiceableLabel => 'Invoiceable';

  @override
  String get labelsLabel => 'Labels';

  @override
  String get deleteProductButton => 'Delete product';

  @override
  String get deleteProductConfirmTitle => 'Delete product permanently?';

  @override
  String deleteProductConfirmMessage(String code) {
    return 'Are you sure you want to permanently delete \"$code\"? This cannot be undone — the product and its history will be removed entirely, not just hidden.';
  }

  @override
  String get mergeProductsTitle => 'Merge Products';

  @override
  String get mergeProductsTooltip => 'Merge products';

  @override
  String get mergeProductLabel => 'Product';

  @override
  String get duplicatedLabel => 'Duplicate';

  @override
  String get mergeButton => 'Merge';

  @override
  String get mergeBackTooltip => 'Back';

  @override
  String get mergeBothRequiredMessage =>
      'Select a product and a duplicate to continue.';

  @override
  String get mergeSameProductMessage =>
      'You can\'t merge a product with itself.';

  @override
  String get mergeConfirmTitle => 'Merge products permanently?';

  @override
  String mergeConfirmMessage(
    String canonicalName,
    String canonicalCode,
    String duplicateName,
    String duplicateCode,
  ) {
    return '\"$canonicalName\" ($canonicalCode) is kept.\n\"$duplicateName\" ($duplicateCode) is deleted and its history moves to the kept product. This cannot be undone.';
  }

  @override
  String mergeConfirmTotalLine(int total) {
    return 'Records that will move: $total.';
  }

  @override
  String get mergeSuccess => 'Products merged successfully.';

  @override
  String get mergeKeptLabel => 'Kept';

  @override
  String get mergeDeletedLabel => 'Deleted';

  @override
  String get mergeSwapTooltip =>
      'Swap which product is kept and which is deleted';

  @override
  String get mergeComparisonTitle => 'Data comparison';

  @override
  String get mergeComparisonFieldHeader => 'Field';

  @override
  String get mergeDiffBadge => 'Differs';

  @override
  String mergeAcknowledgeLabel(String duplicateName) {
    return 'I understand \"$duplicateName\" will be permanently deleted.';
  }

  @override
  String get mergeFieldId => 'Internal ID';

  @override
  String get mergeFieldCode => 'Code';

  @override
  String get mergeFieldSku => 'SKU';

  @override
  String get mergeFieldModel => 'Model';

  @override
  String get mergeFieldBrand => 'Brand';

  @override
  String get mergeFieldUom => 'Unit of measurement';

  @override
  String get mergeFieldTaxRate => 'Tax rate';

  @override
  String get mergeFieldStatus => 'Status';

  @override
  String get mergeRelatedRecordsTitle =>
      'Records attached to the product being deleted';

  @override
  String get mergeRelatedDestroyedNote => 'deleted, not moved';

  @override
  String get mergeRelatedTotalLabel => 'Total';

  @override
  String get mergeCategorySalesOrderDetail => 'Sales order lines';

  @override
  String get mergeCategoryPurchaseOrderDetail => 'Purchase order lines';

  @override
  String get mergeCategoryInventoryReceiptDetail => 'Inventory receipt lines';

  @override
  String get mergeCategoryInventoryIssueDetail => 'Inventory issue lines';

  @override
  String get mergeCategoryInventoryTransferDetail => 'Inventory transfer lines';

  @override
  String get mergeCategoryLotSerialTracking => 'Lot and serial tracking';

  @override
  String get mergeCategoryProductPrice => 'Price lists';

  @override
  String get mergeCategoryProductLabel => 'Labels';

  @override
  String get mergeCategoryFiscalDocumentDetail => 'Fiscal document lines';

  @override
  String get mergeCategoryCommissionProduct => 'Commissions';

  @override
  String get mergeCategoryCustomerDiscount => 'Customer discounts';

  @override
  String get editUserTitle => 'Edit User';

  @override
  String get viewUserTitle => 'View User';

  @override
  String get newUserTitle => 'New User';

  @override
  String get recoverPasswordTooltip => 'Recover password';

  @override
  String get deleteUserTooltip => 'Delete user';

  @override
  String get deleteUserConfirmTitle => 'Delete user?';

  @override
  String deleteUserConfirmMessage(String userId) {
    return 'Are you sure you want to delete \"$userId\"? This action cannot be undone.';
  }

  @override
  String get deleteButton => 'Delete';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get editButton => 'Edit';

  @override
  String get editRecordTooltip => 'Switch to the editable form';

  @override
  String get viewPricingButton => 'View pricing';

  @override
  String get emailLabel => 'Email';

  @override
  String get employeeIdLabel => 'Employee';

  @override
  String get administratorLabel => 'Administrator';

  @override
  String get permissionsLabel => 'Permissions';

  @override
  String get saveButton => 'Save';

  @override
  String get recoveryTokenTitle => 'Recovery Token';

  @override
  String recoveryExpiresAt(String expiresAt) {
    return 'Expires: $expiresAt';
  }

  @override
  String get userIdLengthError => '4–20 characters';

  @override
  String get privilegesModuleColumn => 'Module';

  @override
  String get privilegesCreateColumn => 'C';

  @override
  String get privilegesReadColumn => 'R';

  @override
  String get privilegesUpdateColumn => 'U';

  @override
  String get privilegesDeleteColumn => 'D';

  @override
  String get privilegesCreateTooltip => 'Create';

  @override
  String get privilegesReadTooltip => 'Read';

  @override
  String get privilegesUpdateTooltip => 'Update';

  @override
  String get privilegesDeleteTooltip => 'Delete';

  @override
  String get productCodeRequiredError => 'Code is required.';

  @override
  String get productCodeWhitespaceError => 'Code must not contain whitespace.';

  @override
  String get productCodeTooLongError => 'Code must be at most 25 characters.';

  @override
  String get productNameLengthError =>
      'Name must be between 4 and 250 characters.';

  @override
  String get productUnitRequiredError => 'Unit of measurement is required.';

  @override
  String get productBarCodeInvalidError =>
      'Barcode must be empty or exactly 13 digits.';

  @override
  String get productPhotoInvalidTypeError =>
      'Photo must be a JPEG or PNG file.';

  @override
  String get productPhotoTooLargeError => 'Photo must be 2 MB or smaller.';

  @override
  String get productPhotoUploadFailedError =>
      'The product was saved, but the photo failed to upload. Try again.';

  @override
  String get productLoadFailedError => 'Failed to load product.';

  @override
  String get productCreateFailedError => 'Failed to create product.';

  @override
  String get productUpdateFailedError => 'Failed to update product.';

  @override
  String get productDeleteFailedError => 'Failed to delete product.';

  @override
  String get productCreatePermissionDeniedError =>
      'You no longer have permission to create products.';

  @override
  String get productUpdatePermissionDeniedError =>
      'You no longer have permission to edit products.';

  @override
  String get productDeletePermissionDeniedError =>
      'You no longer have permission to delete products.';

  @override
  String get userEmailRequiredError => 'Email is required.';

  @override
  String get userUsernameRequiredError => 'Username is required.';

  @override
  String get userEmployeeRequiredError => 'Employee is required.';

  @override
  String get userLoadFailedError => 'Failed to load user.';

  @override
  String get userSaveFailedError => 'Failed to save user.';

  @override
  String get userDeleteFailedError => 'Failed to delete user.';

  @override
  String get userRecoveryFailedError => 'Failed to generate recovery token.';

  @override
  String get priceListsMenuTitle => 'Price Lists';

  @override
  String get pricingMenuTitle => 'Pricing';

  @override
  String get pricingGridHint =>
      'Click any price to edit · Enter saves and drops down · Tab moves right · Escape cancels';

  @override
  String get pricingGridReadOnlyHint =>
      'Read-only — your profile has no update right on Pricing.';

  @override
  String get pricingGridColumnsFilterLabel => 'Price lists shown';

  @override
  String get pricingGridWorklistAll => 'All products';

  @override
  String pricingGridWorklistMissing(String priceListName, int count) {
    return 'Missing $priceListName ($count)';
  }

  @override
  String get pricingGridColumnActionsTooltip => 'Column actions';

  @override
  String get pricingGridFillDown => 'Fill down from first row';

  @override
  String pricingGridCopyFromCost(String costListName) {
    return 'Copy from $costListName';
  }

  @override
  String get pricingGridAdjustLabel => 'Adjust every shown row by';

  @override
  String get pricingGridAdjustApply => 'Apply';

  @override
  String pricingGridRowsChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices changed',
      one: '1 price changed',
      zero: 'No prices changed',
    );
    return '$_temp0';
  }

  @override
  String get pricingGridColumnActionFailed =>
      'Could not apply the action. No prices changed.';

  @override
  String get pricingGridCellSaving => 'Saving…';

  @override
  String pricingGridCellSaved(String previous) {
    return 'Saved · was $previous';
  }

  @override
  String get pricingGridCellSavedNew => 'Saved · newly priced';

  @override
  String pricingGridSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices changed',
      one: '1 price changed',
    );
    return '$_temp0';
  }

  @override
  String pricingGridSummaryRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rejected',
      one: '1 rejected',
    );
    return '$_temp0';
  }

  @override
  String get pricingGridUndoLast => 'Undo last';

  @override
  String get pricingGridRevertAll => 'Revert all';

  @override
  String get pricingGridDismissRejected => 'Dismiss rejected';

  @override
  String get pricingGridDiscardTitle => 'Discard outstanding changes?';

  @override
  String get pricingGridDiscardBody =>
      'The undo history and any rejected text will be lost. Prices already saved are unaffected.';

  @override
  String get pricingGridDiscardConfirm => 'Leave anyway';

  @override
  String get pricingGridDiscardCancel => 'Stay';

  @override
  String get exchangeRatesMenuTitle => 'Exchange Rates';

  @override
  String get priceListsSearchLabel => 'Search by name';

  @override
  String get newPriceListTooltip => 'New price list';

  @override
  String get noPriceListsFound => 'No price lists found.';

  @override
  String get priceListNameLabel => 'Name';

  @override
  String get newPriceListTitle => 'New price list';

  @override
  String get editPriceListTitle => 'Edit price list';

  @override
  String get viewPriceListTitle => 'View price list';

  @override
  String get deletePriceListButton => 'Delete';

  @override
  String get deletePriceListConfirmTitle => 'Delete price list?';

  @override
  String priceListDeleteLead(String name, int id) {
    return '$name #$id will be permanently deleted. This cannot be undone.';
  }

  @override
  String get priceListDeleteRelatedTitle =>
      'Records attached to this price list';

  @override
  String get priceListDeleteTotalLabel => 'Total';

  @override
  String get priceListDeleteTotalCaption =>
      'Records this deletion touches — not all of them are deleted.';

  @override
  String get priceListDeleteFateDestroyed => 'deleted permanently';

  @override
  String get priceListDeleteFateMoved => 'moved to the replacement';

  @override
  String get priceListDeleteFateBlocking =>
      'blocks deletion — clear these first';

  @override
  String get priceListDeleteCategoryProductPrice => 'Product prices';

  @override
  String get priceListDeleteCategoryCustomer => 'Customers';

  @override
  String get priceListDeleteViewCustomers => 'View customers';

  @override
  String get priceListDeleteCleanNote =>
      'No prices and no customers depend on this list.';

  @override
  String get priceListDeleteConfirm => 'Delete list';

  @override
  String priceListDeleteConfirmPrices(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete list and $formatted prices',
      one: 'Delete list and 1 price',
    );
    return '$_temp0';
  }

  @override
  String get priceListDeletedMessage => 'Price list deleted.';

  @override
  String get priceListDeleteReplacementLabel => 'Replacement price list';

  @override
  String get priceListDeleteReplacementLabelOptional =>
      'Replacement price list (optional)';

  @override
  String get priceListDeleteReplacementRequiredHelper =>
      'Required — every customer on this list moves here.';

  @override
  String get priceListDeleteReplacementOptionalHelper =>
      'Optional — used only if customers turn out to be assigned.';

  @override
  String priceListDeleteReplacementChosenHelper(
    int count,
    String formatted,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $formatted customers move to $name.',
      one: 'All 1 customer moves to $name.',
    );
    return '$_temp0';
  }

  @override
  String priceListDeleteConfirmCustomers(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete list and move $formatted customers',
      one: 'Delete list and move 1 customer',
    );
    return '$_temp0';
  }

  @override
  String priceListDeletedWithMoveMessage(
    int count,
    String formatted,
    String name,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Price list deleted. $formatted customers moved to $name.',
      one: 'Price list deleted. 1 customer moved to $name.',
    );
    return '$_temp0';
  }

  @override
  String get priceListDeleteAcknowledge =>
      'I understand this cannot be undone and that this list\'s prices are deleted with it.';

  @override
  String get priceListDeleteBlockedBanner =>
      'This list is still in use by records the deletion cannot touch. Clear them first, then delete the list.';

  @override
  String get priceListDeletePreviewFailedNote =>
      'Could not load what depends on this list. You can still delete it — if customers are assigned, the deletion will be refused.';

  @override
  String get priceListDeleteClose => 'Close';

  @override
  String get priceListNameRequiredError => 'Name is required.';

  @override
  String get priceListLoadFailedError => 'Failed to load price list.';

  @override
  String get priceListCreateFailedError => 'Failed to create price list.';

  @override
  String get priceListUpdateFailedError => 'Failed to update price list.';

  @override
  String get priceListDeleteFailedError => 'Failed to delete price list.';

  @override
  String get priceListCreatePermissionDeniedError =>
      'You no longer have permission to create price lists.';

  @override
  String get priceListUpdatePermissionDeniedError =>
      'You no longer have permission to edit price lists.';

  @override
  String get priceListDeletePermissionDeniedError =>
      'You no longer have permission to delete price lists.';

  @override
  String get pricingProductPickerLabel => 'Product';

  @override
  String get pricingSelectProductPrompt =>
      'Select a product to see and edit its prices.';

  @override
  String get pricingNoPriceListsEmptyState =>
      'No price lists exist yet. Create one first.';

  @override
  String get pricingPriceNotSet => 'Not set';

  @override
  String get pricingSaveFailedError => 'Failed to save price.';

  @override
  String get pricingUpdatePermissionDeniedError =>
      'You no longer have permission to edit prices.';

  @override
  String get pricingInvalidAmountError => 'Enter a valid non-negative amount.';

  @override
  String get columnPriceList => 'Price list';

  @override
  String get columnPrice => 'Price';

  @override
  String get editPriceTooltip => 'Edit price';

  @override
  String get savePriceTooltip => 'Save';

  @override
  String get cancelPriceEditTooltip => 'Cancel';

  @override
  String get newExchangeRateTooltip => 'New exchange rate';

  @override
  String get noExchangeRatesFound => 'No exchange rates found.';

  @override
  String get columnDate => 'Date';

  @override
  String get columnBaseCurrency => 'Base';

  @override
  String get columnTargetCurrency => 'Target';

  @override
  String get columnRate => 'Rate';

  @override
  String get exchangeRateDateLabel => 'Date';

  @override
  String get exchangeRateBaseCurrencyLabel => 'Base currency';

  @override
  String get exchangeRateTargetCurrencyLabel => 'Target currency';

  @override
  String get exchangeRateRateLabel => 'Rate';

  @override
  String get newExchangeRateTitle => 'New exchange rate';

  @override
  String get editExchangeRateTitle => 'Edit exchange rate';

  @override
  String get viewExchangeRateTitle => 'View exchange rate';

  @override
  String get deleteExchangeRateButton => 'Delete';

  @override
  String get deleteExchangeRateConfirmTitle => 'Delete exchange rate?';

  @override
  String get deleteExchangeRateConfirmMessage =>
      'This will permanently delete this exchange rate. This cannot be undone.';

  @override
  String get exchangeRateDateRequiredError => 'Date is required.';

  @override
  String get exchangeRateRateInvalidError => 'Enter a valid positive rate.';

  @override
  String get exchangeRateCurrencyRequiredError => 'Select a currency.';

  @override
  String get exchangeRateLoadFailedError => 'Failed to load exchange rate.';

  @override
  String get exchangeRateCreateFailedError => 'Failed to create exchange rate.';

  @override
  String get exchangeRateUpdateFailedError => 'Failed to update exchange rate.';

  @override
  String get exchangeRateDeleteFailedError => 'Failed to delete exchange rate.';

  @override
  String get exchangeRateCreatePermissionDeniedError =>
      'You no longer have permission to create exchange rates.';

  @override
  String get exchangeRateUpdatePermissionDeniedError =>
      'You no longer have permission to edit exchange rates.';

  @override
  String get exchangeRateDeletePermissionDeniedError =>
      'You no longer have permission to delete exchange rates.';

  @override
  String get dateRangeFilterLabel => 'Date range';

  @override
  String get currencyFilterLabel => 'Currency pair';

  @override
  String get removeFilterTooltip => 'Remove this filter';

  @override
  String get clearDateRangeTooltip => 'Clear date range';

  @override
  String get currencyMxnLabel => 'MXN — Mexican Peso';

  @override
  String get currencyUsdLabel => 'USD — US Dollar';

  @override
  String get currencyEurLabel => 'EUR — Euro';

  @override
  String get suppliersMenuTitle => 'Suppliers';

  @override
  String get labelsMenuTitle => 'Labels';

  @override
  String get employeesMenuTitle => 'Employees';

  @override
  String get customersMenuTitle => 'Customers';

  @override
  String get taxpayerRecipientsMenuTitle => 'Taxpayer Recipients';

  @override
  String get expensesMenuTitle => 'Expenses';

  @override
  String get vehiclesMenuTitle => 'Vehicles';

  @override
  String get vehicleOperatorsMenuTitle => 'Vehicle Operators';

  @override
  String get zoneLabel => 'Zone';

  @override
  String get creditLimitLabel => 'Credit limit';

  @override
  String get creditDaysLabel => 'Credit days';

  @override
  String get creditLimitInvalidError => 'Enter a valid non-negative amount.';

  @override
  String get creditDaysInvalidError =>
      'Enter a valid non-negative whole number.';

  @override
  String get suppliersSearchLabel => 'Search by code or name';

  @override
  String get newSupplierTooltip => 'New supplier';

  @override
  String get noSuppliersFound => 'No suppliers found.';

  @override
  String get newSupplierTitle => 'New supplier';

  @override
  String get editSupplierTitle => 'Edit supplier';

  @override
  String get viewSupplierTitle => 'View supplier';

  @override
  String get deleteSupplierButton => 'Delete supplier';

  @override
  String get deleteSupplierConfirmTitle => 'Delete supplier?';

  @override
  String deleteSupplierConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get supplierLoadFailedError => 'Failed to load supplier.';

  @override
  String get supplierCreateFailedError => 'Failed to create supplier.';

  @override
  String get supplierUpdateFailedError => 'Failed to update supplier.';

  @override
  String get supplierDeleteFailedError => 'Failed to delete supplier.';

  @override
  String get supplierSaveConflictError =>
      'Another supplier already uses that code, or one of the linked records no longer exists. Check the code and the links, then save again.';

  @override
  String get supplierDeleteConflictError =>
      'This supplier can\'t be deleted while it has addresses, contacts, bank accounts or agreements. Unlink them and remove the agreements first.';

  @override
  String get supplierCreatePermissionDeniedError =>
      'You no longer have permission to create suppliers.';

  @override
  String get supplierUpdatePermissionDeniedError =>
      'You no longer have permission to edit suppliers.';

  @override
  String get supplierDeletePermissionDeniedError =>
      'You no longer have permission to delete suppliers.';

  @override
  String get supplierCodeRequiredError => 'Code is required.';

  @override
  String get supplierNameRequiredError => 'Name is required.';

  @override
  String get labelsSearchLabel => 'Search by name';

  @override
  String get newLabelTooltip => 'New label';

  @override
  String get noLabelsFound => 'No labels found.';

  @override
  String get newLabelTitle => 'New label';

  @override
  String get editLabelTitle => 'Edit label';

  @override
  String get viewLabelTitle => 'View label';

  @override
  String get deleteLabelButton => 'Delete label';

  @override
  String get deleteLabelConfirmTitle => 'Delete label?';

  @override
  String deleteLabelConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get labelLoadFailedError => 'Failed to load label.';

  @override
  String get labelCreateFailedError => 'Failed to create label.';

  @override
  String get labelUpdateFailedError => 'Failed to update label.';

  @override
  String get labelDeleteFailedError => 'Failed to delete label.';

  @override
  String get labelCreatePermissionDeniedError =>
      'You no longer have permission to create labels.';

  @override
  String get labelUpdatePermissionDeniedError =>
      'You no longer have permission to edit labels.';

  @override
  String get labelDeletePermissionDeniedError =>
      'You no longer have permission to delete labels.';

  @override
  String get labelNameRequiredError => 'Name is required.';

  @override
  String get expensesSearchLabel => 'Search by name';

  @override
  String get newExpenseTooltip => 'New expense';

  @override
  String get noExpensesFound => 'No expenses found.';

  @override
  String get newExpenseTitle => 'New expense';

  @override
  String get editExpenseTitle => 'Edit expense';

  @override
  String get viewExpenseTitle => 'View expense';

  @override
  String get deleteExpenseButton => 'Delete expense';

  @override
  String get deleteExpenseConfirmTitle => 'Delete expense?';

  @override
  String deleteExpenseConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get expenseLoadFailedError => 'Failed to load expense.';

  @override
  String get expenseCreateFailedError => 'Failed to create expense.';

  @override
  String get expenseUpdateFailedError => 'Failed to update expense.';

  @override
  String get expenseDeleteFailedError => 'Failed to delete expense.';

  @override
  String get expenseCreatePermissionDeniedError =>
      'You no longer have permission to create expenses.';

  @override
  String get expenseUpdatePermissionDeniedError =>
      'You no longer have permission to edit expenses.';

  @override
  String get expenseDeletePermissionDeniedError =>
      'You no longer have permission to delete expenses.';

  @override
  String get expenseNameRequiredError => 'Name is required.';

  @override
  String get licensePlateLabel => 'License plate';

  @override
  String get tonsCapacityLabel => 'Tons capacity';

  @override
  String get vehiclesSearchLabel => 'Search by plate, name, or nickname';

  @override
  String get newVehicleTooltip => 'New vehicle';

  @override
  String get noVehiclesFound => 'No vehicles found.';

  @override
  String get newVehicleTitle => 'New vehicle';

  @override
  String get editVehicleTitle => 'Edit vehicle';

  @override
  String get viewVehicleTitle => 'View vehicle';

  @override
  String get deleteVehicleButton => 'Delete vehicle';

  @override
  String get deleteVehicleConfirmTitle => 'Delete vehicle?';

  @override
  String deleteVehicleConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get vehicleLoadFailedError => 'Failed to load vehicle.';

  @override
  String get vehicleCreateFailedError => 'Failed to create vehicle.';

  @override
  String get vehicleUpdateFailedError => 'Failed to update vehicle.';

  @override
  String get vehicleDeleteFailedError => 'Failed to delete vehicle.';

  @override
  String get vehicleCreatePermissionDeniedError =>
      'You no longer have permission to create vehicles.';

  @override
  String get vehicleUpdatePermissionDeniedError =>
      'You no longer have permission to edit vehicles.';

  @override
  String get vehicleDeletePermissionDeniedError =>
      'You no longer have permission to delete vehicles.';

  @override
  String get vehicleLicensePlateRequiredError => 'License plate is required.';

  @override
  String get vehicleNameRequiredError => 'Name is required.';

  @override
  String get vehicleNicknameRequiredError => 'Nickname is required.';

  @override
  String get vehicleTonsCapacityInvalidError =>
      'Enter a valid non-negative whole number.';

  @override
  String get driverLabel => 'Driver';

  @override
  String get licensePhotoLabel => 'License photo';

  @override
  String get licensePhotoUnavailable => 'Photo unavailable';

  @override
  String get licensePhotoInvalidTypeError =>
      'Photo must be a JPEG or PNG file.';

  @override
  String get licensePhotoTooLargeError => 'Photo must be 2 MB or smaller.';

  @override
  String get licensePhotoSaveFailedError =>
      'The operator was saved, but the license photo could not be saved. Press Save to try again.';

  @override
  String get licenseTypeLabel => 'License type';

  @override
  String get driverLicenseNumberLabel => 'License number';

  @override
  String get issueDateLabel => 'Issue date';

  @override
  String get expirationDateLabel => 'Expiration date';

  @override
  String get issuingLocationLabel => 'Issuing location';

  @override
  String get daysUntilExpiryColumn => 'Expiry';

  @override
  String expiresInDays(int days) {
    return 'Expires in $days days';
  }

  @override
  String get expiresToday => 'Expires today';

  @override
  String expiredDaysAgo(int days) {
    return 'Expired $days days ago';
  }

  @override
  String get vehicleOperatorsDriverFilter => 'Driver';

  @override
  String get vehicleOperatorsSearchLabel =>
      'Search by driver or license number';

  @override
  String get newVehicleOperatorTooltip => 'New vehicle operator';

  @override
  String get noVehicleOperatorsFound => 'No vehicle operators found.';

  @override
  String get newVehicleOperatorTitle => 'New vehicle operator';

  @override
  String get editVehicleOperatorTitle => 'Edit vehicle operator';

  @override
  String get viewVehicleOperatorTitle => 'View vehicle operator';

  @override
  String get deleteVehicleOperatorButton => 'Delete vehicle operator';

  @override
  String get deleteVehicleOperatorConfirmTitle => 'Delete vehicle operator?';

  @override
  String deleteVehicleOperatorConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get vehicleOperatorLoadFailedError =>
      'Failed to load vehicle operator.';

  @override
  String get vehicleOperatorCreateFailedError =>
      'Failed to create vehicle operator.';

  @override
  String get vehicleOperatorUpdateFailedError =>
      'Failed to update vehicle operator.';

  @override
  String get vehicleOperatorDeleteFailedError =>
      'Failed to delete vehicle operator.';

  @override
  String get vehicleOperatorCreatePermissionDeniedError =>
      'You no longer have permission to create vehicle operators.';

  @override
  String get vehicleOperatorUpdatePermissionDeniedError =>
      'You no longer have permission to edit vehicle operators.';

  @override
  String get vehicleOperatorDeletePermissionDeniedError =>
      'You no longer have permission to delete vehicle operators.';

  @override
  String get vehicleOperatorDriverRequiredError => 'Driver is required.';

  @override
  String get vehicleOperatorLicenseTypeRequiredError =>
      'License type is required.';

  @override
  String get vehicleOperatorDriverLicenseNumberRequiredError =>
      'License number is required.';

  @override
  String get vehicleOperatorIssueDateRequiredError => 'Issue date is required.';

  @override
  String get vehicleOperatorExpirationDateRequiredError =>
      'Expiration date is required.';

  @override
  String get vehicleOperatorExpirationBeforeIssueError =>
      'Expiration date must not be before the issue date.';

  @override
  String get vehicleOperatorIssuingLocationRequiredError =>
      'Issuing location is required.';

  @override
  String get genderFemaleLabel => 'Female';

  @override
  String get genderMaleLabel => 'Male';

  @override
  String get genderLabel => 'Gender';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get birthdayLabel => 'Birthday';

  @override
  String get taxpayerIdLabel => 'Taxpayer ID (RFC)';

  @override
  String get salesPersonLabel => 'Sales person';

  @override
  String get personalIdLabel => 'Personal ID';

  @override
  String get startJobDateLabel => 'Start date';

  @override
  String get enrollNumberLabel => 'Enrollment number';

  @override
  String get columnFullName => 'Name';

  @override
  String get employeesSearchLabel => 'Search by name or nickname';

  @override
  String get newEmployeeTooltip => 'New employee';

  @override
  String get noEmployeesFound => 'No employees found.';

  @override
  String get employeesSalesPersonFilter => 'Sales person';

  @override
  String get newEmployeeTitle => 'New employee';

  @override
  String get editEmployeeTitle => 'Edit employee';

  @override
  String get viewEmployeeTitle => 'View employee';

  @override
  String get deleteEmployeeButton => 'Delete employee';

  @override
  String get deleteEmployeeConfirmTitle => 'Delete employee?';

  @override
  String deleteEmployeeConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get employeeLoadFailedError => 'Failed to load employee.';

  @override
  String get employeeCreateFailedError => 'Failed to create employee.';

  @override
  String get employeeUpdateFailedError => 'Failed to update employee.';

  @override
  String get employeeDeleteFailedError => 'Failed to delete employee.';

  @override
  String get employeeCreatePermissionDeniedError =>
      'You no longer have permission to create employees.';

  @override
  String get employeeUpdatePermissionDeniedError =>
      'You no longer have permission to edit employees.';

  @override
  String get employeeDeletePermissionDeniedError =>
      'You no longer have permission to delete employees.';

  @override
  String get employeeFirstNameRequiredError => 'First name is required.';

  @override
  String get employeeLastNameRequiredError => 'Last name is required.';

  @override
  String get employeeNicknameRequiredError => 'Nickname is required.';

  @override
  String get employeeGenderRequiredError => 'Gender is required.';

  @override
  String get employeeBirthdayRequiredError => 'Birthday is required.';

  @override
  String get employeeStartJobDateRequiredError => 'Start date is required.';

  @override
  String get employeeEnrollNumberInvalidError =>
      'Enter a valid non-negative whole number.';

  @override
  String get priceListFieldLabel => 'Price list';

  @override
  String get noneAssignedLabel => 'None assigned';

  @override
  String get columnSalesperson => 'Salesperson';

  @override
  String get customersSearchLabel => 'Search by code or name';

  @override
  String get newCustomerTooltip => 'New customer';

  @override
  String get noCustomersFound => 'No customers found.';

  @override
  String get customersPriceListFilterLabel => 'Price list';

  @override
  String get customersSalespersonFilterLabel => 'Salesperson';

  @override
  String get newCustomerTitle => 'New customer';

  @override
  String get editCustomerTitle => 'Edit customer';

  @override
  String get viewCustomerTitle => 'View customer';

  @override
  String get deleteCustomerButton => 'Delete customer';

  @override
  String get deleteCustomerConfirmTitle => 'Delete customer?';

  @override
  String deleteCustomerConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get customerLoadFailedError => 'Failed to load customer.';

  @override
  String get customerCreateFailedError => 'Failed to create customer.';

  @override
  String get customerUpdateFailedError => 'Failed to update customer.';

  @override
  String get customerDeleteFailedError => 'Failed to delete customer.';

  @override
  String get customerCreatePermissionDeniedError =>
      'You no longer have permission to create customers.';

  @override
  String get customerUpdatePermissionDeniedError =>
      'You no longer have permission to edit customers.';

  @override
  String get customerDeletePermissionDeniedError =>
      'You no longer have permission to delete customers.';

  @override
  String get customerNameRequiredError => 'Name is required.';

  @override
  String get customerPriceListRequiredError => 'Price list is required.';

  @override
  String get taxpayerRecipientIdLabel => 'Tax ID (RFC)';

  @override
  String get postalCodeFieldLabel => 'Postal code';

  @override
  String get regimeFieldLabel => 'Tax regime';

  @override
  String get unresolvedFallbackLabel => 'Unknown';

  @override
  String get taxpayerRecipientsSearchLabel => 'Search by name or email';

  @override
  String get newTaxpayerRecipientTooltip => 'New taxpayer recipient';

  @override
  String get noTaxpayerRecipientsFound => 'No taxpayer recipients found.';

  @override
  String get newTaxpayerRecipientTitle => 'New taxpayer recipient';

  @override
  String get editTaxpayerRecipientTitle => 'Edit taxpayer recipient';

  @override
  String get viewTaxpayerRecipientTitle => 'View taxpayer recipient';

  @override
  String get deleteTaxpayerRecipientButton => 'Delete taxpayer recipient';

  @override
  String get deleteTaxpayerRecipientConfirmTitle =>
      'Delete taxpayer recipient?';

  @override
  String deleteTaxpayerRecipientConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get taxpayerRecipientLoadFailedError =>
      'Failed to load taxpayer recipient.';

  @override
  String get taxpayerRecipientCreateFailedError =>
      'Failed to create taxpayer recipient.';

  @override
  String get taxpayerRecipientUpdateFailedError =>
      'Failed to update taxpayer recipient.';

  @override
  String get taxpayerRecipientDeleteFailedError =>
      'Failed to delete taxpayer recipient.';

  @override
  String get taxpayerRecipientCreatePermissionDeniedError =>
      'You no longer have permission to create taxpayer recipients.';

  @override
  String get taxpayerRecipientUpdatePermissionDeniedError =>
      'You no longer have permission to edit taxpayer recipients.';

  @override
  String get taxpayerRecipientDeletePermissionDeniedError =>
      'You no longer have permission to delete taxpayer recipients.';

  @override
  String get taxpayerRecipientIdRequiredError => 'Tax ID is required.';

  @override
  String get taxpayerRecipientNameRequiredError => 'Name is required.';

  @override
  String get taxpayerRecipientEmailRequiredError => 'Email is required.';

  @override
  String get facilityTypeStore => 'Store';

  @override
  String get facilityTypeProductionSite => 'Production Site';

  @override
  String entityRefLabel(String kind, String id) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'warehouse': 'Warehouse',
      'facility': 'Facility',
      'supplier': 'Supplier',
      'customer': 'Customer',
      'employee': 'Employee',
      'product': 'Product',
      'label': 'Label',
      'expense': 'Expense',
      'paymentMethod': 'Payment method',
      'vehicle': 'Vehicle',
      'vehicleOperator': 'Operator',
      'contact': 'Contact',
      'address': 'Address',
      'other': 'Record',
    });
    return '$_temp0 #$id';
  }

  @override
  String get columnFacility => 'Facility';

  @override
  String get columnWarehouse => 'Warehouse';

  @override
  String get columnComment => 'Comment';

  @override
  String get columnType => 'Type';

  @override
  String get columnTaxpayer => 'Taxpayer';

  @override
  String get columnAddress => 'Address';

  @override
  String get columnLocation => 'Postal Code';

  @override
  String get facilityFieldLabel => 'Facility';

  @override
  String get warehouseFieldLabel => 'Warehouse';

  @override
  String get unknownFacilityLabel => 'Unknown facility';

  @override
  String get unknownWarehouseLabel => 'Unknown warehouse';

  @override
  String get warehousesMenuTitle => 'Warehouses';

  @override
  String get warehousesSearchLabel => 'Search by code or name';

  @override
  String get newWarehouseTooltip => 'New warehouse';

  @override
  String get noWarehousesFound => 'No warehouses found.';

  @override
  String get viewWarehouseTitle => 'View Warehouse';

  @override
  String get editWarehouseTitle => 'Edit Warehouse';

  @override
  String get newWarehouseTitle => 'New Warehouse';

  @override
  String get deleteWarehouseButton => 'Delete warehouse';

  @override
  String get deleteWarehouseConfirmTitle => 'Delete warehouse?';

  @override
  String deleteWarehouseConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get warehouseLoadFailedError => 'Failed to load warehouse.';

  @override
  String get warehouseCreateFailedError => 'Failed to create warehouse.';

  @override
  String get warehouseUpdateFailedError => 'Failed to update warehouse.';

  @override
  String get warehouseDeleteFailedError => 'Failed to delete warehouse.';

  @override
  String get warehouseCreatePermissionDeniedError =>
      'You no longer have permission to create warehouses.';

  @override
  String get warehouseUpdatePermissionDeniedError =>
      'You no longer have permission to edit warehouses.';

  @override
  String get warehouseDeletePermissionDeniedError =>
      'You no longer have permission to delete warehouses.';

  @override
  String get warehouseFacilityRequiredError => 'Facility is required.';

  @override
  String get warehouseCodeRequiredError => 'Code is required.';

  @override
  String get warehouseNameRequiredError => 'Name is required.';

  @override
  String get cashDrawersMenuTitle => 'Cash Drawers';

  @override
  String get cashDrawersSearchLabel => 'Search by code or name';

  @override
  String get newCashDrawerTooltip => 'New cash drawer';

  @override
  String get noCashDrawersFound => 'No cash drawers found.';

  @override
  String get viewCashDrawerTitle => 'View Cash Drawer';

  @override
  String get editCashDrawerTitle => 'Edit Cash Drawer';

  @override
  String get newCashDrawerTitle => 'New Cash Drawer';

  @override
  String get deleteCashDrawerButton => 'Delete cash drawer';

  @override
  String get deleteCashDrawerConfirmTitle => 'Delete cash drawer?';

  @override
  String deleteCashDrawerConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get cashDrawerLoadFailedError => 'Failed to load cash drawer.';

  @override
  String get cashDrawerCreateFailedError => 'Failed to create cash drawer.';

  @override
  String get cashDrawerUpdateFailedError => 'Failed to update cash drawer.';

  @override
  String get cashDrawerDeleteFailedError => 'Failed to delete cash drawer.';

  @override
  String get cashDrawerCreatePermissionDeniedError =>
      'You no longer have permission to create cash drawers.';

  @override
  String get cashDrawerUpdatePermissionDeniedError =>
      'You no longer have permission to edit cash drawers.';

  @override
  String get cashDrawerDeletePermissionDeniedError =>
      'You no longer have permission to delete cash drawers.';

  @override
  String get cashDrawerFacilityRequiredError => 'Facility is required.';

  @override
  String get cashDrawerCodeRequiredError => 'Code is required.';

  @override
  String get cashDrawerNameRequiredError => 'Name is required.';

  @override
  String get pointsOfSaleMenuTitle => 'Points of Sale';

  @override
  String get pointsOfSaleSearchLabel => 'Search by code or name';

  @override
  String get newPointSaleTooltip => 'New point of sale';

  @override
  String get noPointsOfSaleFound => 'No points of sale found.';

  @override
  String get viewPointSaleTitle => 'View Point of Sale';

  @override
  String get editPointSaleTitle => 'Edit Point of Sale';

  @override
  String get newPointSaleTitle => 'New Point of Sale';

  @override
  String get deletePointSaleButton => 'Delete point of sale';

  @override
  String get deletePointSaleConfirmTitle => 'Delete point of sale?';

  @override
  String deletePointSaleConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get pointSaleLoadFailedError => 'Failed to load point of sale.';

  @override
  String get pointSaleCreateFailedError => 'Failed to create point of sale.';

  @override
  String get pointSaleUpdateFailedError => 'Failed to update point of sale.';

  @override
  String get pointSaleDeleteFailedError => 'Failed to delete point of sale.';

  @override
  String get pointSaleCreatePermissionDeniedError =>
      'You no longer have permission to create points of sale.';

  @override
  String get pointSaleUpdatePermissionDeniedError =>
      'You no longer have permission to edit points of sale.';

  @override
  String get pointSaleDeletePermissionDeniedError =>
      'You no longer have permission to delete points of sale.';

  @override
  String get pointSaleFacilityRequiredError => 'Facility is required.';

  @override
  String get pointSaleCodeRequiredError => 'Code is required.';

  @override
  String get pointSaleNameRequiredError => 'Name is required.';

  @override
  String get pointSaleWarehouseRequiredError => 'Warehouse is required.';

  @override
  String get facilitiesMenuTitle => 'Facilities';

  @override
  String get facilitiesSearchLabel => 'Search by code or name';

  @override
  String get newFacilityTooltip => 'New facility';

  @override
  String get noFacilitiesFound => 'No facilities found.';

  @override
  String get viewFacilityTitle => 'View Facility';

  @override
  String get editFacilityTitle => 'Edit Facility';

  @override
  String get newFacilityTitle => 'New Facility';

  @override
  String get facilityReceiptMessageLabel => 'Receipt message';

  @override
  String get facilityDefaultBatchLabel => 'Default batch';

  @override
  String get facilityLogoLabel => 'Logo';

  @override
  String get facilityLogoUploadButton => 'Upload logo';

  @override
  String get facilityLogoReplaceButton => 'Replace logo';

  @override
  String get facilityLogoRemoveButton => 'Remove logo';

  @override
  String get facilityLogoInvalidTypeError =>
      'The logo must be a JPEG or PNG file.';

  @override
  String get facilityLogoTooLargeError => 'The logo must be 2 MB or smaller.';

  @override
  String get facilityLogoUploadFailedError =>
      'The facility was saved, but the logo could not be uploaded. Try again.';

  @override
  String get facilityLogoRemoveFailedError =>
      'The facility was saved, but the logo could not be removed. Try again.';

  @override
  String get deleteFacilityButton => 'Delete facility';

  @override
  String get deleteFacilityConfirmTitle => 'Delete facility?';

  @override
  String deleteFacilityConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get facilityLoadFailedError => 'Failed to load facility.';

  @override
  String get facilityCreateFailedError => 'Failed to create facility.';

  @override
  String get facilityUpdateFailedError => 'Failed to update facility.';

  @override
  String get facilityDeleteFailedError => 'Failed to delete facility.';

  @override
  String get facilityCreatePermissionDeniedError =>
      'You no longer have permission to create facilities.';

  @override
  String get facilityUpdatePermissionDeniedError =>
      'You no longer have permission to edit facilities.';

  @override
  String get facilityDeletePermissionDeniedError =>
      'You no longer have permission to delete facilities.';

  @override
  String get facilityCodeRequiredError => 'Code is required.';

  @override
  String get facilityNameRequiredError => 'Name is required.';

  @override
  String get facilityLocationRequiredError => 'Postal code is required.';

  @override
  String get facilityAddressRequiredError => 'Address is required.';

  @override
  String get facilityTaxpayerRequiredError => 'Taxpayer is required.';

  @override
  String get facilityTaxpayerInvalidError =>
      'Enter a valid RFC (up to 13 characters).';

  @override
  String get facilitiesExpandAll => 'Expand all';

  @override
  String get facilitiesCollapseAll => 'Collapse all';

  @override
  String get noWarehousesInFacility => 'No warehouses registered.';

  @override
  String get noPointsOfSaleInFacility => 'No points of sale.';

  @override
  String get noCashDrawersInFacility => 'No cash drawers registered.';

  @override
  String get pointSaleForeignFacilityBadge => 'Other facility';

  @override
  String get newWarehouseInFacility => 'Warehouse';

  @override
  String get newPointSaleInFacility => 'Point of sale';

  @override
  String get newCashDrawerInFacility => 'Cash drawer';

  @override
  String get facilityChildrenLoadFailed =>
      'Could not load this facility\'s items.';

  @override
  String facilitiesPaginationSummary(int start, int end, int total) {
    return '$start–$end of $total facilities';
  }

  @override
  String get previousPageTooltip => 'Previous page';

  @override
  String get nextPageTooltip => 'Next page';

  @override
  String get newAddressTooltip => 'New address';

  @override
  String get newAddressDialogTitle => 'New Address';

  @override
  String get createAddressButton => 'Create address';

  @override
  String get addressStreetLabel => 'Street';

  @override
  String get addressExteriorNumberLabel => 'Exterior number';

  @override
  String get addressInteriorNumberLabel => 'Interior number';

  @override
  String get addressPostalCodeLabel => 'Postal code';

  @override
  String get addressNeighborhoodLabel => 'Neighborhood';

  @override
  String get addressLocalityLabel => 'Locality';

  @override
  String get addressBoroughLabel => 'Borough';

  @override
  String get addressStateLabel => 'State';

  @override
  String get addressCityLabel => 'City';

  @override
  String get addressCountryLabel => 'Country';

  @override
  String get addressNicknameLabel => 'Nickname';

  @override
  String get addressCreateFailedError => 'Failed to create address.';

  @override
  String get addressStreetRequiredError => 'Street is required.';

  @override
  String get addressExteriorNumberRequiredError =>
      'Exterior number is required.';

  @override
  String get addressPostalCodeRequiredError => 'Postal code is required.';

  @override
  String get addressNeighborhoodRequiredError => 'Neighborhood is required.';

  @override
  String get addressBoroughRequiredError => 'Borough is required.';

  @override
  String get addressStateRequiredError => 'State is required.';

  @override
  String get addressCountryRequiredError => 'Country is required.';

  @override
  String get paymentMethodOptionsMenuTitle => 'Payment Method Options';

  @override
  String get columnPaymentMethod => 'Payment Method';

  @override
  String get columnNumberOfPayments => 'Payments';

  @override
  String get paymentMethodFieldLabel => 'Payment method';

  @override
  String get numberOfPaymentsFieldLabel => 'Number of payments';

  @override
  String get displayOnTicketFieldLabel => 'Show on ticket';

  @override
  String get commissionFieldLabel => 'Commission';

  @override
  String get newPaymentMethodOptionTooltip => 'New payment method option';

  @override
  String get paymentMethodOptionsSearchLabel => 'Search by name';

  @override
  String get noPaymentMethodOptionsFound => 'No payment method options found.';

  @override
  String get viewPaymentMethodOptionTitle => 'View Payment Method Option';

  @override
  String get editPaymentMethodOptionTitle => 'Edit Payment Method Option';

  @override
  String get newPaymentMethodOptionTitle => 'New Payment Method Option';

  @override
  String get deletePaymentMethodOptionButton => 'Delete payment method option';

  @override
  String get deletePaymentMethodOptionConfirmTitle =>
      'Delete payment method option?';

  @override
  String deletePaymentMethodOptionConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get paymentMethodOptionLoadFailedError =>
      'Failed to load payment method option.';

  @override
  String get paymentMethodOptionCreateFailedError =>
      'Failed to create payment method option.';

  @override
  String get paymentMethodOptionUpdateFailedError =>
      'Failed to update payment method option.';

  @override
  String get paymentMethodOptionDeleteFailedError =>
      'Failed to delete payment method option.';

  @override
  String get paymentMethodOptionCreatePermissionDeniedError =>
      'You no longer have permission to create payment method options.';

  @override
  String get paymentMethodOptionUpdatePermissionDeniedError =>
      'You no longer have permission to update payment method options.';

  @override
  String get paymentMethodOptionDeletePermissionDeniedError =>
      'You no longer have permission to delete payment method options.';

  @override
  String get paymentMethodOptionFacilityRequiredError =>
      'Facility is required.';

  @override
  String get paymentMethodOptionNameRequiredError => 'Name is required.';

  @override
  String get paymentMethodOptionPaymentMethodRequiredError =>
      'Payment method is required.';

  @override
  String get paymentMethodOptionNumberOfPaymentsInvalidError =>
      'Number of payments must be at least 1.';

  @override
  String get paymentMethodOptionCommissionInvalidError =>
      'Commission must be a non-negative number.';

  @override
  String get paymentMethodNa => 'N/A';

  @override
  String get paymentMethodCash => 'Cash';

  @override
  String get paymentMethodCheck => 'Check';

  @override
  String get paymentMethodEft => 'Electronic funds transfer';

  @override
  String get paymentMethodCreditCard => 'Credit card';

  @override
  String get paymentMethodElectronicPurse => 'Electronic purse';

  @override
  String get paymentMethodElectronicMoney => 'Electronic money';

  @override
  String get paymentMethodFoodVouchers => 'Food vouchers';

  @override
  String get paymentMethodGiving => 'Payment in kind';

  @override
  String get paymentMethodCreditorSatisfaction =>
      'To the satisfaction of the creditor';

  @override
  String get paymentMethodDebitCard => 'Debit card';

  @override
  String get paymentMethodServiceCard => 'Service card';

  @override
  String get paymentMethodAdvancePayments => 'Advance payments';

  @override
  String get paymentMethodToBeDefined => 'To be defined';

  @override
  String get paymentMethodGovernmentFunding => 'Government funding';

  @override
  String get taxpayerIssuersMenuTitle => 'Taxpayer Issuers';

  @override
  String get columnRfc => 'RFC';

  @override
  String get columnPostalCodeShort => 'C.P.';

  @override
  String get columnRegime => 'Fiscal Regime';

  @override
  String get rfcFieldLabel => 'RFC';

  @override
  String get providerFieldLabel => 'Certification provider';

  @override
  String get newTaxpayerIssuerTooltip => 'New taxpayer issuer';

  @override
  String get taxpayerIssuersSearchLabel => 'Search by RFC or name';

  @override
  String get noTaxpayerIssuersFound => 'No taxpayer issuers found.';

  @override
  String get viewTaxpayerIssuerTitle => 'View Taxpayer Issuer';

  @override
  String get editTaxpayerIssuerTitle => 'Edit Taxpayer Issuer';

  @override
  String get newTaxpayerIssuerTitle => 'New Taxpayer Issuer';

  @override
  String get deleteTaxpayerIssuerButton => 'Delete taxpayer issuer';

  @override
  String get deleteTaxpayerIssuerConfirmTitle => 'Delete taxpayer issuer?';

  @override
  String deleteTaxpayerIssuerConfirmMessage(String name) {
    return 'This will permanently delete \"$name\". This cannot be undone.';
  }

  @override
  String get taxpayerIssuerLoadFailedError => 'Failed to load taxpayer issuer.';

  @override
  String get taxpayerIssuerCreateFailedError =>
      'Failed to create taxpayer issuer.';

  @override
  String get taxpayerIssuerUpdateFailedError =>
      'Failed to update taxpayer issuer.';

  @override
  String get taxpayerIssuerDeleteFailedError =>
      'Failed to delete taxpayer issuer.';

  @override
  String get taxpayerIssuerCreatePermissionDeniedError =>
      'You no longer have permission to create taxpayer issuers.';

  @override
  String get taxpayerIssuerUpdatePermissionDeniedError =>
      'You no longer have permission to update taxpayer issuers.';

  @override
  String get taxpayerIssuerDeletePermissionDeniedError =>
      'You no longer have permission to delete taxpayer issuers.';

  @override
  String get taxpayerIssuerRfcRequiredError => 'RFC is required.';

  @override
  String get taxpayerIssuerNameRequiredError => 'Name is required.';

  @override
  String get taxpayerIssuerRegimeRequiredError => 'Fiscal regime is required.';

  @override
  String get fiscalCertificationProviderNone => 'None';

  @override
  String get fiscalCertificationProviderDiverza => 'Diverza';

  @override
  String get fiscalCertificationProviderFiscoClic => 'FiscoClic';

  @override
  String get fiscalCertificationProviderServisim => 'Servisim';

  @override
  String get fiscalCertificationProviderProFact => 'ProFact';

  @override
  String get certificatesSectionTitle => 'Certificates';

  @override
  String get columnCertificateNumber => 'Certificate Number';

  @override
  String get columnValidFrom => 'Valid From';

  @override
  String get columnValidTo => 'Valid To';

  @override
  String get addCertificateButton => 'Add';

  @override
  String get noCertificatesFound => 'No certificates registered.';

  @override
  String get newCertificateDialogTitle => 'Register Certificate';

  @override
  String get certificateFileLabel => 'Certificate file (.cer)';

  @override
  String get keyFileLabel => 'Key file (.key)';

  @override
  String get keyPasswordLabel => 'Key password';

  @override
  String get chooseFileButton => 'Choose file';

  @override
  String get uploadCertificateButton => 'Register';

  @override
  String get certificateFileRequiredError =>
      'Select a certificate (.cer) file.';

  @override
  String get keyFileRequiredError => 'Select a key (.key) file.';

  @override
  String get keyPasswordRequiredError => 'Key password is required.';

  @override
  String get certificateUploadFailedError => 'Failed to register certificate.';

  @override
  String get cashSessionsMenuTitle => 'Cash Sessions';

  @override
  String get posMenuTitle => 'Point of Sale';

  @override
  String get salesOrdersMenuTitle => 'Sales Orders';

  @override
  String get salesQuotesMenuTitle => 'Sales Quotes';

  @override
  String get salesOrdersScreenTitle => 'Sales Orders';

  @override
  String get salesOrderNewAction => 'New order';

  @override
  String get salesOrdersColumnReference => 'Reference';

  @override
  String get salesOrdersColumnDate => 'Date';

  @override
  String get salesOrdersColumnCustomer => 'Customer';

  @override
  String get salesOrdersColumnStatus => 'Status';

  @override
  String get salesOrdersColumnTotal => 'Total';

  @override
  String get salesOrdersColumnBalance => 'Balance';

  @override
  String get salesOrdersSearchLabel => 'Search orders';

  @override
  String get salesOrderReferenceLabel => 'Reference';

  @override
  String get salesOrderStatusLabel => 'Status';

  @override
  String get salesOrderDateLabel => 'Date';

  @override
  String get salesOrderDueDateLabel => 'Due date';

  @override
  String get salesOrderExchangeRateLabel => 'Exchange rate';

  @override
  String get salesOrderPaymentTermsLabel => 'Payment terms';

  @override
  String get salesOrderPromiseDateLabel => 'Promise date';

  @override
  String get salesOrderCurrencyLabel => 'Currency';

  @override
  String get salesOrderPriorityLabel => 'Priority';

  @override
  String get salesOrderSalespersonLabel => 'Salesperson';

  @override
  String get salesOrderRecipientLabel => 'Tax ID';

  @override
  String get salesOrderCommentLabel => 'Comment';

  @override
  String get salesOrderMoreDetails => 'More details';

  @override
  String get salesOrderFewerDetails => 'Fewer details';

  @override
  String get salesQuoteConfirmAction => 'Confirm quote';

  @override
  String get salesQuoteStatusDraft => 'Draft';

  @override
  String get salesQuoteStatusCompleted => 'Confirmed';

  @override
  String get salesQuoteStatusCancelled => 'Cancelled';

  @override
  String get salesQuoteReferenceLabel => 'Reference';

  @override
  String get salesQuoteStatusLabel => 'Status';

  @override
  String get salesQuoteDateLabel => 'Date';

  @override
  String get salesQuoteMoreDetails => 'More details';

  @override
  String get salesQuoteFewerDetails => 'Fewer details';

  @override
  String get salesQuoteExpiryLabel => 'Expiry date';

  @override
  String get salesQuoteCurrencyLabel => 'Currency';

  @override
  String get salesQuoteCommentLabel => 'Comment';

  @override
  String get salesQuoteConvertAction => 'Convert to order';

  @override
  String get salesQuoteDuplicateAction => 'Duplicate';

  @override
  String get salesQuoteNewAction => 'New quote';

  @override
  String get salesQuotesColumnReference => 'Reference';

  @override
  String get salesQuotesColumnCustomer => 'Customer';

  @override
  String get salesQuotesColumnDate => 'Date';

  @override
  String get salesQuotesColumnExpiry => 'Expiry';

  @override
  String get salesQuotesColumnStatus => 'Status';

  @override
  String get salesQuotesColumnTotal => 'Total';

  @override
  String get salesQuotesSearchLabel => 'Search quotes';

  @override
  String get salesQuotesStatusFilterLabel => 'Status';

  @override
  String get salesQuotesCustomerFilterLabel => 'Customer';

  @override
  String get salesQuoteExpiredBadge => 'Expired';

  @override
  String get salesQuoteCancelAction => 'Cancel quote';

  @override
  String get salesQuoteCancelDialogTitle => 'Cancel this quote?';

  @override
  String get salesQuoteCancelDialogMessage =>
      'This cannot be undone. The quote will be marked cancelled.';

  @override
  String get salesQuoteCancelDialogKeepEditing => 'Keep editing';

  @override
  String get salesQuoteCancelDialogConfirm => 'Cancel quote';

  @override
  String get salesOrderPriorityLow => 'Low';

  @override
  String get salesOrderPriorityNormal => 'Normal';

  @override
  String get salesOrderPriorityHigh => 'High';

  @override
  String get salesOrderPriorityCritical => 'Critical';

  @override
  String get salesOrderNoRegisterTitle => 'No point of sale configured';

  @override
  String get salesOrderNoRegisterMessage =>
      'Your account has no point of sale assigned, so you cannot create new orders. Ask your administrator to configure one on your user.';

  @override
  String get salesOrderNoFacilityTitle => 'No facility configured';

  @override
  String get salesOrderNoFacilityMessage =>
      'Your account has no facility assigned, so orders cannot be listed. Ask your administrator to configure one on your user.';

  @override
  String get salesOrderConfirmAction => 'Confirm order';

  @override
  String get salesOrderNoLinesYet =>
      'Add at least one product before confirming the order.';

  @override
  String get salesOrderChooseCustomerFirst =>
      'Choose a customer to start the order.';

  @override
  String get salesOrderStepVenta => 'Sale';

  @override
  String get salesOrderStepEntrega => 'Delivery';

  @override
  String salesOrderStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get salesOrderContinueToDeliveryAction => 'Continue to delivery';

  @override
  String get salesOrderCompleteDeliveryAction => 'Complete order';

  @override
  String get salesOrderForeignOrderTitle => 'This order cannot be edited here';

  @override
  String get salesOrderForeignOrderMessage =>
      'It was raised at the point of sale. Open it from Ventas instead.';

  @override
  String get salesOrdersEmptyMessage => 'No orders yet in this period.';

  @override
  String get salesOrderCancelAction => 'Cancel order';

  @override
  String get salesOrderCancelDialogTitle => 'Cancel this order?';

  @override
  String get salesOrderCancelDialogMessage =>
      'This cannot be undone. The order will be marked cancelled.';

  @override
  String get salesOrderCancelDialogKeepEditing => 'Keep editing';

  @override
  String get salesOrderCancelDialogConfirm => 'Cancel order';

  @override
  String get salesOrderSalespersonEveryone => 'Everyone';

  @override
  String get salesOrderCrossFacilityNotice =>
      'The order will be created in your own facility, regardless of the facility you are viewing.';

  @override
  String get cashSessionStatusOpen => 'Open';

  @override
  String get cashSessionStatusStale => 'Stale';

  @override
  String get cashSessionStatusClosed => 'Closed';

  @override
  String get cashSessionDrawerFieldLabel => 'Cash drawer';

  @override
  String get cashSessionCashierFieldLabel => 'Cashier';

  @override
  String get cashSessionStartFieldLabel => 'Start';

  @override
  String get cashSessionEndFieldLabel => 'End';

  @override
  String get cashSessionOpenButtonLabel => 'Open session';

  @override
  String get cashSessionOpeningAmountFieldLabel => 'Opening amount';

  @override
  String get cashSessionNoOpenSessionMessage =>
      'You have no open cash session.';

  @override
  String get cashSessionDrawerBlockedMessage =>
      'A cash drawer must be assigned to your user before you can open a session. Contact your administrator.';

  @override
  String get cashSessionDrawerBusyError =>
      'That cash drawer already has an open session. Choose a different drawer.';

  @override
  String get cashSessionCashierBusyError =>
      'You already have an open session. Close it before opening another.';

  @override
  String get cashSessionCloseButtonLabel => 'Close drawer';

  @override
  String get cashSessionShiftSheetTitle => 'Shift';

  @override
  String get cashSessionShiftButtonTooltip => 'Shift';

  @override
  String get cashSessionPaymentsByMethodLabel => 'Payments taken this shift';

  @override
  String get cashSessionNoPaymentsMessage => 'No payments this shift.';

  @override
  String get cashSessionSummaryTitle => 'Summary';

  @override
  String get cashSessionCountTitle => 'Cash count';

  @override
  String get cashSessionCountHint =>
      'Enter how many pieces of each denomination there are.';

  @override
  String get cashSessionBillsHeader => 'Bills';

  @override
  String get cashSessionCoinsHeader => 'Coins';

  @override
  String get cashSessionDenominationHeader => 'Denomination';

  @override
  String get cashSessionQuantityHeader => 'Quantity';

  @override
  String get cashSessionSubtotalHeader => 'Subtotal';

  @override
  String cashSessionQuantityFieldLabel(String denomination) {
    return 'Quantity of $denomination';
  }

  @override
  String get cashSessionStaleWarningMessage =>
      'This session was opened on an earlier day and must be closed before you can continue selling.';

  @override
  String get cashSessionOpenFailedError => 'Failed to open the cash session.';

  @override
  String get cashSessionOpenPermissionDeniedError =>
      'You no longer have permission to open a cash session.';

  @override
  String get cashSessionCountedTotalLabel => 'Counted total';

  @override
  String get cashSessionExpectedCashLabel => 'Expected cash';

  @override
  String get cashSessionDifferenceLabel => 'Difference';

  @override
  String get cashSessionDifferenceOver => 'Over';

  @override
  String get cashSessionDifferenceShort => 'Short';

  @override
  String get cashSessionDifferenceZero => 'Exact';

  @override
  String get cashSessionAdvisoryNote =>
      'Advisory only: the opening amount plus this shift\'s cash sales net of change given, minus expenses and cash refunds.';

  @override
  String get cashSessionEmptyCountConfirmTitle => 'Confirm empty drawer';

  @override
  String get cashSessionEmptyCountConfirmMessage =>
      'Every denomination is at zero. Confirm the drawer was counted and found empty before closing.';

  @override
  String get cashSessionConfirmEmptyCountButton => 'Confirm empty';

  @override
  String get cashSessionAlreadyClosedError => 'This session is already closed.';

  @override
  String get cashSessionSupervisorRequiredMessage =>
      'A user with closing rights must close this session.';

  @override
  String get cashSessionClosedByFieldLabel => 'Closed by';

  @override
  String get cashSessionQuantityInvalidError =>
      'Enter a valid, non-negative whole number for each denomination.';

  @override
  String get cashSessionSessionNotFoundError =>
      'This session no longer exists.';

  @override
  String get cashSessionCloseFailedError => 'Failed to close the cash session.';

  @override
  String get cashSessionClosePermissionDeniedError =>
      'You no longer have permission to close a cash session.';

  @override
  String get cashSessionCloseSuccessTitle => 'Drawer closed';

  @override
  String cashSessionCloseSuccessMessage(
    String counted,
    String expected,
    String difference,
  ) {
    return 'Counted $counted, expected $expected, difference $difference.';
  }

  @override
  String get cashSessionViewTitle => 'Cash session';

  @override
  String get cashSessionLoadFailedError => 'Failed to load the cash session.';

  @override
  String get okButton => 'OK';

  @override
  String get cashSessionsListEmptyMessage => 'No cash sessions found.';

  @override
  String get cashSessionsFilterDrawerLabel => 'Cash drawer';

  @override
  String get cashSessionsFilterCashierLabel => 'Cashier';

  @override
  String get cashSessionsFilterStatusLabel => 'Status';

  @override
  String get cashSessionColumnDrawer => 'Drawer';

  @override
  String get cashSessionColumnCashier => 'Cashier';

  @override
  String get cashSessionColumnStart => 'Start';

  @override
  String get cashSessionColumnEnd => 'End';

  @override
  String get cashSessionColumnStatus => 'Status';

  @override
  String get cashSessionOtherSessionsWarningMessage =>
      'You may have other open sessions that need attention. Check the history below.';

  @override
  String get posGateNoSessionTitle => 'No cash session is open';

  @override
  String get posGateNoSessionBody =>
      'You must open a cash session before starting a sale.';

  @override
  String get posGateOpenSessionAction => 'Go to cash sessions';

  @override
  String get posStaleSessionBanner => 'The cash session is stale.';

  @override
  String get posStepVenta => 'Sale';

  @override
  String get posStepCobro => 'Payment';

  @override
  String get posStepEntrega => 'Delivery';

  @override
  String get posSaleCompletedTitle => 'Sale completed';

  @override
  String posSaleReference(String reference) {
    return 'Reference #$reference';
  }

  @override
  String get posNewSaleAction => 'New sale';

  @override
  String get posCustomerLabel => 'Customer';

  @override
  String get posPaymentTermsImmediate => 'Cash';

  @override
  String get posPaymentTermsCredit => 'Credit';

  @override
  String get posFulfillmentCounter => 'In store';

  @override
  String get posFulfillmentDelivery => 'Delivery';

  @override
  String get posFulfillmentMixed => 'Mixed';

  @override
  String get posProductSearchLabel => 'Search or scan a product';

  @override
  String get posProductSearchNoResults => 'No results';

  @override
  String get posRemoveLineTooltip => 'Remove line';

  @override
  String get posLineQuantityLabel => 'Qty.';

  @override
  String posLineQuantityWithUnitLabel(String unit) {
    return 'Qty. ($unit)';
  }

  @override
  String get posLinePriceLabel => 'Price';

  @override
  String get posLineDiscountLabel => 'Disc. %';

  @override
  String get posLineTaxLabel => 'Tax %';

  @override
  String get posLineWarehouseLabel => 'Warehouse';

  @override
  String get posLineNoStock => 'No stock in this warehouse';

  @override
  String posLineShortfall(String available) {
    return 'Only $available available';
  }

  @override
  String get posLineAdjustToAvailable => 'Adjust to available';

  @override
  String get posLineWarehouseStockUnknown => 'Stock not checked';

  @override
  String posLineWarehouseStockShort(String available) {
    return 'Only $available left';
  }

  @override
  String get posLineWarehouseStockNone => 'No stock';

  @override
  String posTotalsCounts(int lines, String units, num unitsValue) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lines',
      one: '$lines line',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unitsValue,
      locale: localeName,
      other: 'units',
      one: 'unit',
    );
    return '$_temp0 · $units $_temp1';
  }

  @override
  String get posTotalsArticlesLabel => 'Items';

  @override
  String get posTotalsSubtotalLabel => 'Subtotal';

  @override
  String get posTotalsDiscountLabel => 'Discounts';

  @override
  String get posTotalsTaxLabel => 'Tax';

  @override
  String get posTotalsTotalLabel => 'Total';

  @override
  String get posSaleReadOnlyBanner =>
      'The sale is already confirmed; its details are read-only.';

  @override
  String get posSalesSearchLabel => 'Search sales';

  @override
  String get posSalesStatusFilterLabel => 'Status';

  @override
  String get posSalesStatusFilterAll => 'All statuses';

  @override
  String get posSalesNewSaleAction => 'New sale';

  @override
  String get posSalesColumnReference => 'Reference';

  @override
  String get posSalesColumnDate => 'Date';

  @override
  String get posSalesColumnCustomer => 'Customer';

  @override
  String get posSalesColumnStatus => 'Status';

  @override
  String get posSalesColumnTotal => 'Total';

  @override
  String get posSalesColumnBalance => 'Balance';

  @override
  String get posSalesEmptyToday => 'No sales on this register today';

  @override
  String get posSalesNoRegister => 'This account has no register assigned.';

  @override
  String get posSalesNewSaleBlockedNoSession =>
      'You must open a cash session before starting a sale.';

  @override
  String get dateRangeFilterToday => 'Today';

  @override
  String dateRangeFilterRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get dateRangeFilterClear => 'Back to today';

  @override
  String get posSaleStatusDraft => 'Capturing';

  @override
  String get posSaleStatusCompleted => 'Payment due';

  @override
  String get posSaleStatusPaid => 'Paid';

  @override
  String get posSaleStatusCancelled => 'Cancelled';

  @override
  String get posSaleUnreachableTitle => 'This sale can\'t be opened';

  @override
  String get posSaleUnreachableUnknown => 'This sale could not be found.';

  @override
  String get posSaleUnreachableCancelled =>
      'This sale was cancelled and can no longer be opened.';

  @override
  String get posSaleUnreachableOtherRegister =>
      'This sale belongs to a different register.';

  @override
  String get posSaleBackToListAction => 'Back to sales';

  @override
  String get posNoLinesHint => 'No lines — search or scan a product';

  @override
  String get posAmountLabel => 'Amount';

  @override
  String get posQuickAmountRemaining => 'Remaining';

  @override
  String get posQuickAmountHalf => 'Half';

  @override
  String get posPaymentTotal => 'Total';

  @override
  String get posPaymentPaid => 'Paid';

  @override
  String get posPaymentBalance => 'Remaining';

  @override
  String get posPaymentReferenceLabel => 'Reference';

  @override
  String get posPaymentChangeLabel => 'Change';

  @override
  String get posPaymentGateHint => 'Opens once the balance is settled';

  @override
  String get posPaymentMethodRequiresReference => 'Requires a reference';

  @override
  String get posPaymentMethodNoReference => 'No reference needed';

  @override
  String get posPaymentMethodSectionLabel => 'Payment method';

  @override
  String get posApplyPayment => 'Apply payment';

  @override
  String get posContinue => 'Continue';

  @override
  String get posAppliedPaymentsTitle => 'Applied payments';

  @override
  String get posNoAppliedPayments => 'No payments applied';

  @override
  String get posAppliedPaymentsLoadError =>
      'Applied payments could not be loaded';

  @override
  String posPaymentReferenceValue(String reference) {
    return 'Ref. $reference';
  }

  @override
  String get posPaymentPendingValidation => 'Pending validation';

  @override
  String get posPaymentCancelled => 'Cancelled';

  @override
  String get posReverseAction => 'Reverse';

  @override
  String get posReversePaymentTitle => 'Reverse payment';

  @override
  String get posReversalReasonLabel => 'Reason';

  @override
  String get posCustomerNameLabel => 'Customer';

  @override
  String get posCustomerPriceListLabel => 'Price list';

  @override
  String get posCustomerSearchAction => 'Search';

  @override
  String get posCustomerCreateAction => 'New';

  @override
  String get posCustomerSearchCancelAction => 'Cancel search';

  @override
  String get posCustomerNoCreditHint => 'No credit line';

  @override
  String get newContactDialogTitle => 'New contact';

  @override
  String get contactNameLabel => 'Name';

  @override
  String get contactMobileLabel => 'Mobile';

  @override
  String get contactPhoneLabel => 'Phone';

  @override
  String get contactJobTitleLabel => 'Job title';

  @override
  String get contactEmailLabel => 'Email';

  @override
  String get contactMethodRequired => 'Enter a mobile or a phone number.';

  @override
  String get posDeliveryAddressTitle => 'Delivery address';

  @override
  String get posDeliveryContactTitle => 'Contact';

  @override
  String get posNoAddressesOnFile => 'This customer has no addresses on file.';

  @override
  String get posNoContactsOnFile => 'This customer has no contacts on file.';

  @override
  String get posNewAddressAction => 'New address';

  @override
  String get posNewContactAction => 'New contact';

  @override
  String get posDeliveryNotPermitted =>
      'This customer is not set up to receive deliveries.';

  @override
  String get posGenericCustomerResetToPickup =>
      'This customer cannot receive deliveries — the sale was switched to counter pickup.';

  @override
  String get posCounterPickupRemainder => 'Collected at the counter';

  @override
  String get posDeliveryAddressPending => 'Address pending';

  @override
  String posDestinationCounts(int lines, String units) {
    return '$lines lines · $units units';
  }

  @override
  String get posRemoveDestination => 'Remove destination';

  @override
  String get posRemoveDestinationReason =>
      'Removed by the cashier during capture';

  @override
  String get posDistributionTitle => 'Distribution';

  @override
  String posDistributionOrdered(String quantity) {
    return 'Ordered: $quantity';
  }

  @override
  String posDistributionAssigned(String quantity) {
    return 'Assigned: $quantity';
  }

  @override
  String posDistributionAtCounter(String quantity) {
    return 'At counter: $quantity';
  }

  @override
  String posDistributionClaimable(String quantity) {
    return 'Available: $quantity';
  }

  @override
  String get posDistributionOverClaimed => 'More than is left';

  @override
  String get posDistributionOutstanding => 'Not assigned yet';

  @override
  String get posDistributionClaimAll => 'Take everything left';

  @override
  String posDestinationBadge(int ordinal) {
    return 'D$ordinal';
  }

  @override
  String get posDeliveryDestinationsTitle => 'Delivery destinations';

  @override
  String posDistributionRailSubtitle(int lines, int destinations) {
    return '$lines lines · $destinations destinations';
  }

  @override
  String posDeliveryAssignedUnits(String assigned, String total) {
    return '$assigned / $total units assigned';
  }

  @override
  String get posDestinationLinesTitle =>
      'Quantity to deliver from this destination';

  @override
  String get posAddDestinationSheetTitle => 'Delivery details';

  @override
  String get posEditDestinationSheetTitle => 'Edit destination';

  @override
  String get posUnconfirmedChangesTitle => 'Unconfirmed changes';

  @override
  String get posUnconfirmedChangesBody =>
      'There are typed values that were never confirmed. What would you like to do?';

  @override
  String get posUnconfirmedChangesKeep => 'Keep';

  @override
  String get posUnconfirmedChangesDiscard => 'Discard';

  @override
  String get posUnconfirmedChangesKeepEditing => 'Keep editing';

  @override
  String get posCounterPickupLinesTitle => 'Quantity staying at the store';

  @override
  String posDestinationCounterChip(String units) {
    return 'Counter $units';
  }

  @override
  String posDeliveryAssignmentRefused(String reason) {
    return 'Couldn\'t assign: $reason';
  }

  @override
  String get posAddDestinationNothingLeft => 'Nothing left to assign';

  @override
  String get posDeliverRestAtCounter => 'Leave the rest at the counter';

  @override
  String get posDeliveryDateLabel => 'Delivery date';

  @override
  String get posDeliveryInstructions => 'Delivery instructions';

  @override
  String get posAddDestination => 'Add destination';

  @override
  String get posNoDestinationsYet => 'No destinations yet — add the first one.';

  @override
  String posDeliveryOutstanding(String lines) {
    return 'Still unassigned: $lines';
  }

  @override
  String get posFinishSale => 'Finish sale';

  @override
  String get posCustomerBalanceLabel => 'Balance';

  @override
  String get posNoOpenSales => 'No other open sales';

  @override
  String posOpenSalesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
    );
    return '$_temp0';
  }

  @override
  String get posOpenSaleDraft => 'In progress';

  @override
  String get posOpenSaleUndelivered => 'Awaiting delivery';

  @override
  String get posCreateCustomerAction => 'Create customer';

  @override
  String posStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get posLineDecreaseQuantity => 'Decrease quantity';

  @override
  String get posLineIncreaseQuantity => 'Increase quantity';

  @override
  String get numberPadBackspace => 'Backspace';

  @override
  String get dismissErrorTooltip => 'Dismiss';

  @override
  String posOpenSaleId(int id) {
    return 'Id $id';
  }

  @override
  String posOpenSaleSerial(int serial) {
    return 'Serial $serial';
  }

  @override
  String get taxpayerRecipientFieldLabel => 'Tax recipient (RFC)';

  @override
  String get userProfilesMenuTitle => 'User Profiles';

  @override
  String get newUserProfileTooltip => 'New profile';

  @override
  String get userProfilesSearchLabel => 'Search by name';

  @override
  String get noUserProfilesYetMessage =>
      'No user profiles yet — create the first one.';

  @override
  String get columnProfileName => 'Name';

  @override
  String get columnProfile => 'Profile';

  @override
  String get columnProfileDescription => 'Description';

  @override
  String get newUserProfileTitle => 'New Profile';

  @override
  String get editUserProfileTitle => 'Edit Profile';

  @override
  String get viewUserProfileTitle => 'View Profile';

  @override
  String get userProfileNameFieldLabel => 'Name';

  @override
  String get userProfileDescriptionFieldLabel => 'Description';

  @override
  String get userProfileNameRequiredError => 'Name is required.';

  @override
  String get userProfileLoadFailedError => 'Could not load the profile.';

  @override
  String get userProfileSaveFailedError => 'Could not save the profile.';

  @override
  String get userProfileDeleteFailedError => 'Could not delete the profile.';

  @override
  String get deleteUserProfileTooltip => 'Delete profile';

  @override
  String get deleteUserProfileConfirmTitle => 'Delete profile?';

  @override
  String deleteUserProfileConfirmMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get userProfilePickerLabel => 'Profile';

  @override
  String get applyProfileButtonLabel => 'Apply profile';

  @override
  String get applyProfileDialogTitle => 'Apply Profile';

  @override
  String get applyProfileReplaceWarning =>
      'This replaces every permission this account currently holds.';

  @override
  String get applyProfileSessionWarning =>
      'The account\'s active sessions will end and it must sign in again.';

  @override
  String get applyProfileSelfWarning =>
      'This is your own account — your own session will end too.';

  @override
  String get applyProfileConfirmLabel => 'Apply';

  @override
  String get applyProfileSuccessMessage => 'Profile applied.';

  @override
  String get userFormApplyFailedError => 'Could not apply the profile.';

  @override
  String userProvisionedFromLabel(String profileName) {
    return 'Provisioned from $profileName';
  }

  @override
  String get recordSheetDiscardTitle => 'Discard unsaved changes?';

  @override
  String get recordSheetDiscardBody =>
      'Your changes to this record have not been saved.';

  @override
  String get recordSheetDiscardConfirm => 'Discard';

  @override
  String get recordSheetDiscardCancel => 'Keep editing';

  @override
  String get documentPrintAction => 'Print';

  @override
  String get documentDownloadAction => 'Download';

  @override
  String get documentLoadingMessage => 'Loading document…';

  @override
  String get documentLoadFailedError => 'The document could not be loaded.';

  @override
  String get documentCloseTooltip => 'Close';

  @override
  String get documentZoomOutTooltip => 'Zoom out';

  @override
  String get documentZoomInTooltip => 'Zoom in';

  @override
  String get documentZoomFitTooltip => 'Fit to width';

  @override
  String documentPageIndicator(String current, String total) {
    return 'Page $current / $total';
  }

  @override
  String documentTicketTitle(String reference) {
    return 'Ticket · Reference #$reference';
  }

  @override
  String documentSalesOrderTitle(String reference) {
    return 'Sales order · $reference';
  }

  @override
  String documentCashCutTitle(String reference) {
    return 'Cash cut · $reference';
  }

  @override
  String documentSalesQuoteTitle(String reference) {
    return 'Quote · $reference';
  }

  @override
  String get posSalePrintTicketAction => 'Print ticket';

  @override
  String get posSalePrintTicketError => 'The ticket could not be printed.';

  @override
  String get cashSessionViewCutAction => 'View cut';

  @override
  String get posSaleViewTicketTooltip => 'View ticket';

  @override
  String get salesOrderViewDocumentAction => 'View sales order';

  @override
  String get salesQuoteViewDocumentAction => 'View quote';

  @override
  String get salesQuoteEmailAction => 'Send by email';

  @override
  String get salesQuoteMoreActionsTooltip => 'More actions';

  @override
  String salesQuoteEmailDialogTitle(String reference) {
    return 'Send quote $reference';
  }

  @override
  String get salesQuoteEmailRecipientsLabel => 'Recipients';

  @override
  String get salesQuoteEmailOtherAddressLabel => 'Another email address';

  @override
  String get salesQuoteEmailAddAction => 'Add';

  @override
  String get salesQuoteEmailSendAction => 'Send';

  @override
  String get salesQuoteEmailSendingLabel => 'Sending…';

  @override
  String get salesQuoteEmailLimitHint => 'Up to 10 recipients.';

  @override
  String salesQuoteEmailCounter(int count) {
    return '$count of 10 recipients.';
  }

  @override
  String get salesQuoteEmailLimitReached =>
      '10 of 10 recipients. No more can be added.';

  @override
  String get salesQuoteEmailInvalidAddress =>
      'That is not a valid email address.';

  @override
  String get salesQuoteEmailNoKnownAddresses =>
      'This customer has no email addresses on file.';

  @override
  String get salesQuoteEmailSuggestionsLoading =>
      'Loading the customer\'s email addresses…';

  @override
  String get salesQuoteEmailSuggestionsFailed =>
      'The customer\'s email addresses could not be loaded.';

  @override
  String get salesQuoteEmailNotSendable => 'This quote can no longer be sent.';

  @override
  String get salesQuoteEmailMailRefused =>
      'The mail server rejected the message. Try again, or download the quote instead.';

  @override
  String get salesQuoteEmailMailUnavailable =>
      'Sending email is not available. Download the quote to send it yourself.';

  @override
  String salesQuoteEmailSentMessage(String recipients) {
    return 'Quote sent to $recipients';
  }

  @override
  String get customerAddressesSection => 'Addresses';

  @override
  String get customerContactsSection => 'Contacts';

  @override
  String get customerTaxpayersSection => 'Tax recipients';

  @override
  String get customerAddressesEmpty => 'No addresses linked.';

  @override
  String get customerContactsEmpty => 'No contacts linked.';

  @override
  String get customerTaxpayersEmpty => 'No tax recipients linked.';

  @override
  String get customerAddressLinkLabel => 'Link an existing address';

  @override
  String get customerContactLinkLabel => 'Link an existing contact';

  @override
  String get customerTaxpayerLinkLabel => 'Link an existing tax recipient';

  @override
  String get linkedRecordUnlinkTooltip => 'Unlink';

  @override
  String get linkedRecordNewAction => 'New';

  @override
  String customerGenericTaxpayerNote(String rfc) {
    return 'This is the walk-in customer: its only tax recipient is $rfc (general public), and nothing else can be linked to it.';
  }

  @override
  String get posSessionExpiredRedirect =>
      'Your cash session has expired. Close it to keep selling.';

  @override
  String get posSessionExpiredPaymentsBlocked =>
      'The cash session has expired. Close it to take payments.';

  @override
  String get posSessionCloseAction => 'Close drawer';

  @override
  String posCaptureShortLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines without enough stock',
      one: '1 line without enough stock',
    );
    return '$_temp0';
  }

  @override
  String get posWarehousePickerTitle => 'Warehouse';

  @override
  String get posWarehousePickerNotTracked =>
      'This product is not stock-tracked, so any warehouse is valid.';

  @override
  String get posPaymentAmountRequired => 'Enter an amount greater than zero.';

  @override
  String get posPaymentOverpayNonCash => 'Only cash can exceed the balance.';

  @override
  String get posPaymentSessionInvalid =>
      'The cash session is no longer valid. Close it and open a new one to take payments.';

  @override
  String get posPaymentChangeDue => 'Change to hand back';

  @override
  String get posPaymentDismissChange => 'Dismiss';

  @override
  String get posPaymentReferenceTitle => 'Payment reference';

  @override
  String get posPaymentReferenceConfirm => 'Apply payment';

  @override
  String posCaptureUnknownStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines with unverified stock',
      one: '1 line with unverified stock',
    );
    return '$_temp0';
  }

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmNewPasswordLabel => 'Confirm new password';

  @override
  String get passwordMismatchError => 'Passwords don\'t match';

  @override
  String get posSaleDetailTitle => 'View sale';

  @override
  String get posSaleDetailDateLabel => 'Date';

  @override
  String get posSaleDetailRegisterLabel => 'Register';

  @override
  String get posSaleDetailPaymentsForbidden =>
      'You don\'t have permission to see this sale\'s payments.';

  @override
  String get posPaymentDateLabel => 'Payment date';

  @override
  String get posWarehousePickerOtherFacilities => 'Other facilities';

  @override
  String get posWarehousePickerOtherNone =>
      'Not available in other facilities.';

  @override
  String passwordRuleMinLength(int count) {
    return 'At least $count characters';
  }

  @override
  String get passwordRuleUpper => 'An uppercase letter';

  @override
  String get passwordRuleLower => 'A lowercase letter';

  @override
  String get passwordRuleDigit => 'A number';

  @override
  String get passwordRuleSymbol => 'A symbol';

  @override
  String get passwordRulesUnavailable =>
      'The password rules couldn\'t be loaded. The server will check your password.';

  @override
  String get passwordRequiredTitle => 'Change your password';

  @override
  String get passwordRequiredExplanation =>
      'An administrator set your password. Choose a new one to continue.';

  @override
  String get supplierAddressesSection => 'Addresses';

  @override
  String get supplierAddressesEmpty => 'This supplier has no addresses.';

  @override
  String get supplierContactsSection => 'Contacts';

  @override
  String get supplierContactsEmpty => 'This supplier has no contacts.';

  @override
  String get supplierBankAccountsSection => 'Bank accounts';

  @override
  String get supplierBankAccountsEmpty => 'This supplier has no bank accounts.';

  @override
  String get supplierAgreementsSection => 'Agreements';

  @override
  String get supplierAgreementsEmpty => 'This supplier has no agreements.';

  @override
  String get supplierAgreementsAfterSaveNote =>
      'You can add agreements after saving the supplier.';

  @override
  String get supplierAgreementColumnStart => 'Start';

  @override
  String get supplierAgreementColumnEnd => 'End';

  @override
  String get supplierAgreementColumnNotes => 'Notes';

  @override
  String get supplierAddressLinkLabel => 'Link an existing address';

  @override
  String get supplierContactLinkLabel => 'Link an existing contact';

  @override
  String get supplierBankAccountLinkLabel => 'Link an existing bank account';

  @override
  String get newBankAccountDialogTitle => 'New bank account';

  @override
  String get bankAccountBankNameLabel => 'Bank';

  @override
  String get bankAccountNumberLabel => 'Account number';

  @override
  String get bankAccountReferenceLabel => 'Reference';

  @override
  String get bankAccountRoutingLabel => 'CLABE / routing';

  @override
  String bankAccountFieldTooLongError(int max) {
    return 'Must be at most $max characters.';
  }

  @override
  String get bankAccountCreateFailedError =>
      'Could not create the bank account.';

  @override
  String get addAgreementButton => 'Add agreement';

  @override
  String get newAgreementDialogTitle => 'New agreement';

  @override
  String get editAgreementDialogTitle => 'Edit agreement';

  @override
  String get supplierAgreementEndBeforeStartError =>
      'The end date cannot be before the start date.';

  @override
  String agreementCommentTooLongError(int max) {
    return 'Notes must be at most $max characters.';
  }

  @override
  String get deleteAgreementButton => 'Delete';

  @override
  String get deleteAgreementConfirmTitle => 'Delete agreement?';

  @override
  String deleteAgreementConfirmMessage(String start, String end) {
    return 'This will delete the agreement from $start to $end. This cannot be undone.';
  }

  @override
  String get agreementSaveFailedError => 'Could not save the agreement.';

  @override
  String get agreementDeleteFailedError => 'Could not delete the agreement.';

  @override
  String get customerDiscountsSection => 'Discounts';

  @override
  String get customerDiscountsEmpty => 'No product discounts.';

  @override
  String get customerDiscountsAfterSaveNote =>
      'Discounts can be added once the customer is saved.';

  @override
  String get customerDiscountColumnCode => 'Code';

  @override
  String get customerDiscountColumnProduct => 'Product';

  @override
  String get customerDiscountColumnDiscount => 'Discount';

  @override
  String get newCustomerDiscountDialogTitle => 'New discount';

  @override
  String get customerDiscountProductLabel => 'Product';

  @override
  String get customerDiscountPercentLabel => 'Discount (%)';

  @override
  String get customerDiscountPercentRequiredError => 'Enter a percentage.';

  @override
  String get customerDiscountPercentInvalidError =>
      'Enter a number, e.g. 12.5.';

  @override
  String get customerDiscountPercentOutOfRangeError =>
      'Must be between 0 and 100.';

  @override
  String get customerDiscountPercentTooPreciseError =>
      'At most 6 decimal places.';

  @override
  String get customerDiscountDuplicateError =>
      'This customer already has a discount on that product.';

  @override
  String get customerDiscountProductMissingError =>
      'The product no longer exists.';

  @override
  String get customerDiscountSaveFailedError =>
      'The discount could not be saved.';

  @override
  String get editCustomerDiscountDialogTitle => 'Edit discount';

  @override
  String get customerDiscountMissingError => 'This discount no longer exists.';

  @override
  String get customerDiscountDeleteFailedError =>
      'The discount could not be removed.';

  @override
  String get deleteCustomerDiscountButton => 'Remove';

  @override
  String get deleteCustomerDiscountConfirmTitle => 'Remove discount';

  @override
  String deleteCustomerDiscountConfirmMessage(String code, String name) {
    return 'Remove the discount on $code — $name? Lines already entered keep their discount.';
  }

  @override
  String get customerDiscountChangeProductTooltip => 'Change product';

  @override
  String get paymentsMenuTitle => 'Payments';

  @override
  String get paymentTypeNa => 'N/A';

  @override
  String get paymentTypeImmediate => 'Cash sale';

  @override
  String get paymentTypeCreditPayment => 'Credit payment';

  @override
  String get paymentTypePaymentInAdvance => 'Payment in advance';

  @override
  String get paymentTypeCreditNote => 'Credit note';

  @override
  String get paymentTypeExpense => 'Expense';

  @override
  String get paymentVerified => 'Verified';

  @override
  String get paymentUnverified => 'Unverified';

  @override
  String get paymentApplicationReversed => 'Reversed';

  @override
  String get paymentsColumnFolio => 'No.';

  @override
  String get paymentsColumnDate => 'Date';

  @override
  String get paymentsColumnCustomer => 'Customer';

  @override
  String get paymentsColumnAmount => 'Amount';

  @override
  String get paymentsColumnMethod => 'Payment method';

  @override
  String get paymentsColumnReference => 'Reference';

  @override
  String get paymentsColumnType => 'Type';

  @override
  String get paymentsColumnUnapplied => 'Unapplied';

  @override
  String get paymentsColumnVerified => 'Verified';

  @override
  String get paymentsFilterCustomer => 'Customer';

  @override
  String get paymentsFilterDate => 'Date';

  @override
  String get paymentsFilterMethod => 'Payment method';

  @override
  String get paymentsFilterMethodAll => 'All';

  @override
  String get paymentsFilterVerified => 'Verification';

  @override
  String get paymentsVerifiedAny => 'All';

  @override
  String get paymentsVerifiedYes => 'Verified';

  @override
  String get paymentsVerifiedNo => 'Unverified';

  @override
  String get paymentsFilterCashSession => 'Cash session';

  @override
  String get paymentsListEmpty => 'There are no payments yet.';

  @override
  String get dateRangeFilterAny => 'Any date';

  @override
  String get paymentViewTitle => 'View payment';

  @override
  String paymentHeaderTitle(int id) {
    return 'Payment $id';
  }

  @override
  String get paymentSummaryAmount => 'Amount';

  @override
  String get paymentSummaryApplied => 'Applied';

  @override
  String get paymentSummaryUnapplied => 'Unapplied';

  @override
  String get paymentFieldPaymentOption => 'Payment option';

  @override
  String get paymentFieldFacility => 'Facility';

  @override
  String get paymentFieldCashSession => 'Cash session';

  @override
  String get paymentFieldVerifier => 'Verified by';

  @override
  String get paymentFieldLastRejection => 'Last rejection';

  @override
  String get paymentRejected => 'Rejected';

  @override
  String get paymentVerificationFilterRejected => 'Rejections';

  @override
  String get paymentVerificationRejectedAny => 'All';

  @override
  String get paymentVerificationRejectedYes => 'Rejected';

  @override
  String get paymentVerificationRejectedNo => 'Never rejected';

  @override
  String get paymentApplicationsTitle => 'Applications';

  @override
  String get paymentApplicationsEmpty =>
      'This payment hasn\'t been applied to any order.';

  @override
  String get paymentApplicationsColumnOrder => 'Order';

  @override
  String get paymentApplicationsColumnApplied => 'Applied';

  @override
  String get paymentApplicationsColumnChange => 'Change';

  @override
  String get paymentApplicationsColumnApplier => 'Applied by';

  @override
  String get paymentApplicationsColumnDate => 'Date';

  @override
  String get paymentApplicationsColumnStatus => 'Status';

  @override
  String paymentNotFound(int id) {
    return 'Payment $id doesn\'t exist.';
  }

  @override
  String get paymentBackToList => 'Back to Payments';

  @override
  String get paymentsScopeFacility => 'This facility';

  @override
  String get paymentsScopeAll => 'All facilities';

  @override
  String get paymentsSearchReferenceHint => 'Search reference…';

  @override
  String get paymentsColumnFacility => 'Facility';

  @override
  String get paymentsSearchCustomerHint => 'Search customer…';

  @override
  String get paymentsListForbidden =>
      'You aren\'t allowed to see these payments.';

  @override
  String get paymentViewTicketTooltip => 'View ticket';

  @override
  String get paymentViewTicketAction => 'View ticket';

  @override
  String documentPaymentTicketTitle(int id) {
    return 'Payment ticket · #$id';
  }

  @override
  String documentRefundReceiptTitle(int id) {
    return 'Refund receipt · #$id';
  }

  @override
  String get creditNotesMenuTitle => 'Credit notes';

  @override
  String get creditNotesColumnDate => 'Date';

  @override
  String get creditNotesColumnCustomer => 'Customer';

  @override
  String get creditNotesColumnOrigin => 'Origin';

  @override
  String get creditNotesColumnIssued => 'Issued';

  @override
  String get creditNotesColumnRemaining => 'Balance';

  @override
  String creditNotesOrigin(int refund, int order) {
    return 'Refund #$refund · Order #$order';
  }

  @override
  String get creditNotesOpenOnlyFilter => 'Only spendable';

  @override
  String get creditNotesCustomerFilter => 'Customer';

  @override
  String get creditNotesEmpty => 'There are no credit notes.';

  @override
  String get creditNotesForbidden => 'You don\'t have access to credit notes.';

  @override
  String get paymentCreditNoteTile => 'Credit note';

  @override
  String paymentCreditNoteBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String get paymentCreditNoteRedeemTile => 'Redeem credit note';

  @override
  String get paymentCreditNoteRedeemHint => 'Scan the ticket';

  @override
  String paymentCreditPartlyApplied(String amount) {
    return '$amount of credit was applied; the rest could not be applied.';
  }

  @override
  String appliedPaymentCreditNoteNumber(int number) {
    return 'No. $number';
  }

  @override
  String get creditNoteTicketTitle => 'Redeem credit note';

  @override
  String get creditNoteTicketInput => 'Ticket number';

  @override
  String get creditNoteTicketHelp =>
      'Scan the ticket\'s barcode or type the number.';

  @override
  String get creditNoteTicketSearching => 'Searching…';

  @override
  String get creditNoteTicketConfirm => 'Apply';

  @override
  String creditNoteTicketHeading(int number, String date) {
    return 'Credit note No. $number · $date';
  }

  @override
  String creditNoteTicketAvailable(String amount) {
    return 'Available balance $amount';
  }

  @override
  String creditNoteTicketWillApply(String amount) {
    return 'Will apply $amount';
  }

  @override
  String get creditNoteNotFound =>
      'No credit note has that number at this store.';

  @override
  String get creditNoteUsedUp => 'This credit note has been fully used.';

  @override
  String get creditNoteAlreadyOnSale =>
      'This credit note is already applied to this sale.';

  @override
  String creditNoteOtherCustomer(String name) {
    return 'This credit note belongs to $name. Make the sale out to them to use it.';
  }

  @override
  String get refundsMenuTitle => 'Refunds';

  @override
  String get refundsColumnNumber => 'No.';

  @override
  String get refundsColumnDate => 'Date';

  @override
  String get refundsColumnCustomer => 'Customer';

  @override
  String get refundsColumnOrder => 'Order';

  @override
  String get refundsColumnStatus => 'Status';

  @override
  String get refundsColumnTotal => 'Total';

  @override
  String get refundsFilterStatus => 'Status';

  @override
  String get refundsFilterOrder => 'Order';

  @override
  String get refundsSearchHint => 'Folio, order or customer…';

  @override
  String get refundsFilterMine => 'Only my refunds';

  @override
  String get refundsFilterAll => 'All';

  @override
  String get refundsFilterOpen => 'Open';

  @override
  String get refundsFilterConfirmed => 'Confirmed';

  @override
  String get refundsFilterCancelled => 'Cancelled';

  @override
  String get refundStatusDraft => 'Open';

  @override
  String get refundStatusCompleted => 'Confirmed';

  @override
  String get refundStatusCancelled => 'Cancelled';

  @override
  String get refundsNew => 'New refund';

  @override
  String get refundsNewShort => 'New';

  @override
  String get refundsEmpty => 'There are no refunds.';

  @override
  String get refundsForbidden => 'You do not have permission to view refunds.';

  @override
  String get refundsLoadError => 'The refunds could not be loaded.';

  @override
  String get refundNewOrderLabel => 'Order number';

  @override
  String get refundNewContinue => 'Continue';

  @override
  String refundRefusalOrderNotFound(int n) {
    return 'Order $n does not exist.';
  }

  @override
  String refundRefusalNotCompleted(int n) {
    return 'Order $n is not confirmed.';
  }

  @override
  String refundRefusalNotPaid(int n) {
    return 'Order $n is not paid. Cancel it instead of refunding it.';
  }

  @override
  String refundRefusalNothingToReturn(int n) {
    return 'Order $n has nothing left to return.';
  }

  @override
  String get refundAction => 'Refund';

  @override
  String get refundDetailTitle => 'Refund';

  @override
  String refundDetailTitleWithNumber(int n) {
    return 'Refund $n';
  }

  @override
  String get refundFieldNumber => 'Folio';

  @override
  String get refundFieldDate => 'Date';

  @override
  String get refundFieldCustomer => 'Customer';

  @override
  String get refundFieldOrder => 'Order';

  @override
  String get refundFieldStatus => 'Status';

  @override
  String get refundDraftNumber => 'Draft';

  @override
  String get refundNoValue => '—';

  @override
  String get refundColumnProduct => 'Product';

  @override
  String get refundColumnPrice => 'Price';

  @override
  String get refundColumnDiscount => 'Disc.';

  @override
  String get refundColumnTax => 'VAT';

  @override
  String get refundColumnRefundable => 'Refundable';

  @override
  String get refundColumnRefundableShort => 'Refundable';

  @override
  String get refundColumnReturn => 'Return';

  @override
  String get refundColumnReturned => 'Returned';

  @override
  String get refundColumnWarehouse => 'Warehouse';

  @override
  String get refundColumnTotal => 'Total';

  @override
  String get refundSubtotal => 'Subtotal';

  @override
  String get refundTax => 'VAT';

  @override
  String get refundTotal => 'Total';

  @override
  String refundNotFound(int id) {
    return 'Refund $id does not exist.';
  }

  @override
  String get refundConfirmAction => 'Confirm refund';

  @override
  String get refundCancelAction => 'Cancel refund';

  @override
  String get refundCancelPrompt =>
      'The refund will be cancelled and can no longer be edited.';

  @override
  String refundConfirmDialogTotal(String total) {
    return '$total will be returned to the customer.';
  }

  @override
  String get refundPayoutCash => 'Cash from the drawer';

  @override
  String get refundPayoutCreditNote => 'Credit note';

  @override
  String get refundConfirmBack => 'Back';

  @override
  String get refundConfirmSubmit => 'Confirm';

  @override
  String get refundSessionBanner =>
      'Open a cash session to confirm the refund.';

  @override
  String get refundSessionOpenAction => 'Go to cash sessions';

  @override
  String get refundSessionStaleAction => 'Close previous session';

  @override
  String get refundPayoutLineLabel => 'Refund method';

  @override
  String get refundPayoutLineCash => 'Paid in cash';

  @override
  String refundPayoutLineCreditNote(int n) {
    return 'Credit note No. $n';
  }

  @override
  String get refundPayoutLineUnknown => 'Refund method not available';

  @override
  String get refundAdjustedBanner =>
      'Some quantities were adjusted because another refund was confirmed first.';

  @override
  String get refundNeedsConfirmerHint =>
      'Someone with permission to confirm must finish this refund.';

  @override
  String apiResourceCashDrawer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cash drawers',
      one: 'cash drawer',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCashDrawer => 'feminine';

  @override
  String apiResourceCashSession(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cash sessions',
      one: 'cash session',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCashSession => 'feminine';

  @override
  String apiResourceCreditNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'credit notes',
      one: 'credit note',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCreditNote => 'feminine';

  @override
  String apiResourceCustomer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'customers',
      one: 'customer',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomer => 'masculine';

  @override
  String apiResourceCustomerDiscount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'customer discounts',
      one: 'customer discount',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerDiscount => 'masculine';

  @override
  String apiResourceCustomerPayment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'payments',
      one: 'payment',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerPayment => 'masculine';

  @override
  String apiResourceCustomerRefund(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'refunds',
      one: 'refund',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerRefund => 'feminine';

  @override
  String apiResourceDeliveryItinerary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'itineraries',
      one: 'itinerary',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderDeliveryItinerary => 'masculine';

  @override
  String apiResourceDeliveryOrder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'delivery orders',
      one: 'delivery order',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderDeliveryOrder => 'feminine';

  @override
  String apiResourceDeliveryOrderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'delivery lines',
      one: 'delivery line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderDeliveryOrderLine => 'feminine';

  @override
  String apiResourceEmployee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'employees',
      one: 'employee',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderEmployee => 'masculine';

  @override
  String apiResourceExchangeRate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exchange rates',
      one: 'exchange rate',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderExchangeRate => 'masculine';

  @override
  String apiResourceExpense(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'expenses',
      one: 'expense',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderExpense => 'masculine';

  @override
  String apiResourceExpenseVoucher(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'expense vouchers',
      one: 'expense voucher',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderExpenseVoucher => 'masculine';

  @override
  String apiResourceFacility(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'facilities',
      one: 'facility',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderFacility => 'feminine';

  @override
  String apiResourceFiscalDocument(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'invoices',
      one: 'invoice',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderFiscalDocument => 'feminine';

  @override
  String apiResourceInventoryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'warehouse issues',
      one: 'warehouse issue',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderInventoryIssue => 'feminine';

  @override
  String apiResourceInventoryReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'warehouse receipts',
      one: 'warehouse receipt',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderInventoryReceipt => 'feminine';

  @override
  String apiResourceInventoryTransfer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'transfers',
      one: 'transfer',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderInventoryTransfer => 'masculine';

  @override
  String apiResourceLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'labels',
      one: 'label',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderLabel => 'feminine';

  @override
  String apiResourcePaymentMethodOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'payment methods',
      one: 'payment method',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderPaymentMethodOption => 'feminine';

  @override
  String apiResourcePointOfSale(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'points of sale',
      one: 'point of sale',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderPointOfSale => 'masculine';

  @override
  String apiResourcePriceList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'price lists',
      one: 'price list',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderPriceList => 'feminine';

  @override
  String apiResourceProduct(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'products',
      one: 'product',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderProduct => 'masculine';

  @override
  String apiResourceProductPrice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'prices',
      one: 'price',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderProductPrice => 'masculine';

  @override
  String apiResourcePurchaseOrder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'purchase orders',
      one: 'purchase order',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderPurchaseOrder => 'feminine';

  @override
  String apiResourceSalesOrder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'orders',
      one: 'order',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSalesOrder => 'masculine';

  @override
  String apiResourceSalesOrderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'order lines',
      one: 'order line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSalesOrderLine => 'feminine';

  @override
  String apiResourceSalesOrderPayment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'order payments',
      one: 'order payment',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSalesOrderPayment => 'masculine';

  @override
  String apiResourceSalesQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'quotes',
      one: 'quote',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSalesQuote => 'feminine';

  @override
  String apiResourceSalesQuoteLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'quote lines',
      one: 'quote line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSalesQuoteLine => 'feminine';

  @override
  String apiResourceStockMovement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stock movements',
      one: 'stock movement',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderStockMovement => 'masculine';

  @override
  String apiResourceSupplier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'suppliers',
      one: 'supplier',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplier => 'masculine';

  @override
  String apiResourceSupplierPayment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'supplier payments',
      one: 'supplier payment',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplierPayment => 'masculine';

  @override
  String apiResourceTaxpayerCertificate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'certificates',
      one: 'certificate',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderTaxpayerCertificate => 'masculine';

  @override
  String apiResourceTaxpayerIssuer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'issuers',
      one: 'issuer',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderTaxpayerIssuer => 'masculine';

  @override
  String apiResourceTaxpayerRecipient(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipients',
      one: 'recipient',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderTaxpayerRecipient => 'masculine';

  @override
  String apiResourceUser(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'users',
      one: 'user',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderUser => 'masculine';

  @override
  String apiResourceUserProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'profiles',
      one: 'profile',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderUserProfile => 'masculine';

  @override
  String apiResourceVehicle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vehicles',
      one: 'vehicle',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderVehicle => 'masculine';

  @override
  String apiResourceVehicleOperator(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vehicle operators',
      one: 'vehicle operator',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderVehicleOperator => 'masculine';

  @override
  String apiResourceWarehouse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'warehouses',
      one: 'warehouse',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderWarehouse => 'masculine';

  @override
  String apiResourceGeneric(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'records',
      one: 'record',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderGeneric => 'masculine';

  @override
  String get apiErrorAuthAdministratorRequired =>
      'Only administrators can do this.';

  @override
  String get apiErrorAuthForbidden =>
      'You don\'t have permission for this action.';

  @override
  String get apiErrorAuthIncorrectCurrentPassword =>
      'The current password is incorrect.';

  @override
  String get apiErrorAuthInvalidCredentials => 'Invalid username or password.';

  @override
  String get apiErrorAuthNotAuthenticated =>
      'Your session has expired. Sign in again.';

  @override
  String get apiErrorAuthPasswordChangeRequired =>
      'You must change your password before continuing.';

  @override
  String get apiErrorAuthRecoveryTokenInvalid =>
      'This recovery link is invalid or has expired. Request a new one.';

  @override
  String get apiErrorRequestMalformed =>
      'The app sent a request the server couldn\'t read. Try again.';

  @override
  String get apiErrorRequestMethodNotAllowed =>
      'The server doesn\'t allow this operation here.';

  @override
  String get apiErrorRequestRouteNotFound =>
      'The server doesn\'t offer this function. The app may need an update.';

  @override
  String get apiErrorResourceConflict =>
      'The change conflicts with existing data. Reload and try again.';

  @override
  String get apiErrorServerError =>
      'Something went wrong on the server. Try again later.';

  @override
  String get apiErrorStateTransitionInvalid =>
      'This record can\'t change from its current status to the one requested.';

  @override
  String apiErrorResourceNotFound(String gender, String resource) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'Couldn\'t find the $resource. It may have been deleted.',
      'other': 'Couldn\'t find the $resource. It may have been deleted.',
    });
    return '$_temp0';
  }

  @override
  String apiErrorResourceAlreadyExists(String gender, String resource) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'That value is already in use. Another $resource has it.',
      'other': 'That value is already in use. Another $resource has it.',
    });
    return '$_temp0';
  }

  @override
  String apiErrorResourceStillReferenced(String list) {
    return 'This record can\'t be deleted because it\'s still in use: $list.';
  }

  @override
  String get apiErrorResourceStillReferencedGeneric =>
      'This record is still in use and can\'t be deleted.';

  @override
  String apiReferenceMore(int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'and $more others',
      one: 'and 1 other',
    );
    return '$_temp0';
  }

  @override
  String get apiErrorCashSessionAlreadyClosed =>
      'This cash session is already closed.';

  @override
  String get apiErrorCashSessionClosed =>
      'The cash session was closed while you were working. Reload to continue.';

  @override
  String get apiErrorCashSessionDrawerBusy =>
      'That cash drawer already has an open session.';

  @override
  String get apiErrorCashSessionNotClosed =>
      'The cash session is still open. Close it first.';

  @override
  String get apiErrorCashSessionNotOpen =>
      'You need an open cash session for this.';

  @override
  String get apiErrorCashSessionUserBusy =>
      'You already have an open session. Close it before opening another.';

  @override
  String get apiErrorCsdCertificateNotRsa =>
      'The certificate doesn\'t use an RSA key. It isn\'t a valid CSD.';

  @override
  String get apiErrorCsdCertificateUnreadable =>
      'The certificate file (.cer) couldn\'t be read.';

  @override
  String get apiErrorCsdKeyMismatch =>
      'The key (.key) doesn\'t match the certificate (.cer).';

  @override
  String get apiErrorCsdKeyNotEncrypted =>
      'The key has no password, so it isn\'t a SAT CSD key.';

  @override
  String get apiErrorCsdKeyNotRsa => 'The key file doesn\'t hold an RSA key.';

  @override
  String get apiErrorCsdKeyUnreadable =>
      'The key couldn\'t be opened. Check the password and the .key file.';

  @override
  String apiErrorCustomerCreditHold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue credit orders. Settle them',
      one: '1 overdue credit order. Settle it',
    );
    return 'This customer has $_temp0 before creating a new credit order.';
  }

  @override
  String apiErrorCustomerCreditLimitExceeded(String outstanding, String limit) {
    return 'This order would bring the customer\'s balance to $outstanding, over their credit limit of $limit.';
  }

  @override
  String apiErrorCustomerCreditLimitReached(String outstanding, String limit) {
    return 'The customer owes $outstanding, which reaches their credit limit of $limit. They must pay before buying again.';
  }

  @override
  String get apiErrorCustomerDefaultNotDeletable =>
      'The general public customer can\'t be deleted.';

  @override
  String get apiErrorCustomerNoCreditLimit =>
      'This customer has no credit limit, so they can\'t buy on credit.';

  @override
  String get apiErrorCustomerWalkInNoCredit =>
      'The general public customer can\'t buy on credit.';

  @override
  String get apiErrorCustomerDiscountProductNotFound =>
      'The product for this discount no longer exists.';

  @override
  String get apiErrorDeliveryOrderLineAlreadyPresent =>
      'That line is already on this delivery order.';

  @override
  String get apiErrorDeliveryOrderLineNotDeliverable =>
      'That line can\'t be delivered on this order: it belongs to another sale or was already delivered.';

  @override
  String get apiErrorDeliveryOrderLineRepeated =>
      'The same line was added twice.';

  @override
  String get apiErrorDeliveryOrderMixedNotAllowed =>
      'A delivery order can\'t mix delivery and pickup.';

  @override
  String get apiErrorDeliveryOrderNotEditable =>
      'This delivery order is no longer a draft and can\'t be changed.';

  @override
  String apiErrorDeliveryOrderQuantityExceedsRemaining(
    String requested,
    String remaining,
  ) {
    return 'You asked for $requested, but only $remaining are left to deliver on that line.';
  }

  @override
  String get apiErrorDeliveryOrderReasonRequired =>
      'Enter a reason for this change.';

  @override
  String get apiErrorDeliveryOrderSalesOrderFullyDelivered =>
      'This sale has nothing left to deliver.';

  @override
  String get apiErrorDeliveryOrderSalesOrderNotDeliverable =>
      'This sale can\'t be delivered: it isn\'t completed, or it was cancelled.';

  @override
  String get apiErrorDeliveryOrderSalesOrderUnpaid =>
      'The sale must be paid, or sold on credit, before it can be delivered.';

  @override
  String get apiErrorDocumentNotEditable =>
      'This document is completed or cancelled and can\'t be edited.';

  @override
  String get apiErrorEmailNotConfigured => 'Email isn\'t set up on the server.';

  @override
  String get apiErrorEmailSendFailed =>
      'The email couldn\'t be sent. Try again later.';

  @override
  String get apiErrorFacilityNoDispatchWarehouse =>
      'This facility has no warehouse to dispatch from.';

  @override
  String apiErrorFacilityOtherFacility(String gender, String resource) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine':
          'This $resource belongs to another facility, and you don\'t have access to other facilities.',
      'other':
          'This $resource belongs to another facility, and you don\'t have access to other facilities.',
    });
    return '$_temp0';
  }

  @override
  String get apiErrorFacilityRequired =>
      'Choose a facility. Your user has none assigned.';

  @override
  String apiErrorImageTooLarge(String max) {
    return 'The image is too large. The maximum is $max.';
  }

  @override
  String get apiErrorImageUnsupportedFormat =>
      'The file isn\'t an image the server can read. Try another file.';

  @override
  String get apiErrorIncidenceReasonRequired => 'Enter a reason.';

  @override
  String get apiErrorLockBusy =>
      'Someone else is updating this right now. Try again in a moment.';

  @override
  String get apiErrorPaymentNoTicket =>
      'This kind of payment has no ticket to print.';

  @override
  String apiErrorPaymentExceedsOrderBalance(String amount, String balance) {
    return 'The amount $amount is more than the order\'s balance of $balance.';
  }

  @override
  String apiErrorPaymentExceedsUnapplied(String amount, String unapplied) {
    return 'The amount $amount is more than the $unapplied left on the payment.';
  }

  @override
  String get apiErrorPaymentOrderSettled => 'The order is already paid.';

  @override
  String get apiErrorPaymentOrderCancelled =>
      'The order is cancelled and can\'t take a payment.';

  @override
  String get apiErrorPaymentOrderNotCompleted =>
      'The order isn\'t confirmed. Confirm it before applying a payment.';

  @override
  String apiErrorPaymentCurrencyMismatch(
    String paymentCurrency,
    String orderCurrency,
  ) {
    return 'The payment is in $paymentCurrency and the order in $orderCurrency.';
  }

  @override
  String get apiErrorPaymentCustomerMismatch =>
      'The payment belongs to another customer.';

  @override
  String get apiErrorPaymentApplicationReversed =>
      'This application was already reversed.';

  @override
  String get apiErrorPaymentAlreadyApplied =>
      'This payment is already applied to this order. Reverse that application before applying it again.';

  @override
  String get apiErrorPointOfSaleWarehouseFacilityMismatch =>
      'The warehouse must belong to the same facility as the point of sale.';

  @override
  String get apiErrorPriceListCostNotAssignable =>
      'The cost list can\'t be assigned to a customer or used as a replacement.';

  @override
  String get apiErrorPriceListCostNotDeletable =>
      'The cost list can\'t be deleted.';

  @override
  String get apiErrorPriceListCostReadOnly =>
      'Prices on the cost list can\'t be edited here.';

  @override
  String get apiErrorPriceListReplaceWithItself =>
      'A price list can\'t be replaced with itself.';

  @override
  String get apiErrorProductLookupCriteriaRequired =>
      'Type something to search for.';

  @override
  String apiErrorProductLookupTooMany(String max) {
    return 'Too many products at once. The maximum is $max.';
  }

  @override
  String get apiErrorProductMergeWithItself =>
      'A product can\'t be merged into itself.';

  @override
  String get apiErrorProductPriceDuplicateEntry =>
      'The same price was entered twice.';

  @override
  String apiErrorProductPriceReferencesNotFound(
    String gender,
    String resource,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine':
          'Some of the $resource in this change no longer exist. Reload and try again.',
      'other':
          'Some of the $resource in this change no longer exist. Reload and try again.',
    });
    return '$_temp0';
  }

  @override
  String get apiErrorQuoteAlreadyCancelled =>
      'This quote is already cancelled.';

  @override
  String get apiErrorQuoteCancelled =>
      'This quote was cancelled and can\'t be converted.';

  @override
  String get apiErrorQuoteExpired => 'This quote has expired.';

  @override
  String get apiErrorQuoteNotConfirmed => 'Confirm the quote first.';

  @override
  String get apiErrorRefundAlreadyCancelled =>
      'This refund is already cancelled.';

  @override
  String get apiErrorRefundCompletedCannotCancel =>
      'A completed refund is final and can\'t be cancelled.';

  @override
  String apiErrorRefundLineInvoiced(String product, String invoice) {
    return '$product is on invoice $invoice. Cancel or adjust that invoice before refunding it.';
  }

  @override
  String apiErrorRefundLineInvoicedNoFolio(String product) {
    return '$product is on a live invoice. Cancel or adjust that invoice before refunding it.';
  }

  @override
  String get apiErrorRefundNoReturnableLines =>
      'Enter a quantity to return on at least one line.';

  @override
  String get apiErrorRefundNotConfirmed =>
      'Only a confirmed refund has a receipt to print.';

  @override
  String get apiErrorRefundNothingRefundable =>
      'Nothing on this order is left to refund.';

  @override
  String get apiErrorRefundOrderNotCompleted =>
      'This order isn\'t completed, so it can\'t be refunded.';

  @override
  String get apiErrorRefundOrderNotPaid =>
      'This order isn\'t paid. Cancel it instead of refunding it.';

  @override
  String get apiErrorSalesOrderAlreadyCancelled =>
      'This order is already cancelled.';

  @override
  String apiErrorSalesOrderBelowMinQuantity(String min) {
    return 'A product is below its minimum order of $min.';
  }

  @override
  String get apiErrorSalesOrderHasPaymentApplications =>
      'This order has payments applied. Reverse them first.';

  @override
  String get apiErrorSalesOrderInsufficientStock =>
      'Some lines don\'t have enough stock';

  @override
  String get apiErrorSalesOrderMissingDeliveryDetails =>
      'Delivery details are missing';

  @override
  String get apiErrorSalesOrderNoLines =>
      'Add at least one line before confirming.';

  @override
  String get apiErrorSalesOrderPaidCannotCancel =>
      'A paid order can\'t be cancelled. Refund it instead.';

  @override
  String get apiErrorSalesOrderZeroPricedLines => 'Some lines have no price';

  @override
  String apiErrorSupplierAgreementEndBeforeStart(String end, String start) {
    return 'The end date ($end) is before the start date ($start).';
  }

  @override
  String apiErrorTaxpayerCertificateHolderMismatch(
    String certificateTaxpayer,
    String taxpayer,
  ) {
    return 'The certificate belongs to $certificateTaxpayer, not to $taxpayer.';
  }

  @override
  String apiErrorTaxpayerIssuerUnknown(String taxpayer) {
    return 'The issuer $taxpayer isn\'t registered.';
  }

  @override
  String get apiErrorUserNoCashDrawer =>
      'Your user has no cash drawer assigned.';

  @override
  String get apiErrorUserNoFacility => 'Your user has no facility assigned.';

  @override
  String get apiErrorUserNoPointOfSale =>
      'Your user has no point of sale assigned.';

  @override
  String get apiErrorUserProfileNotActive =>
      'This profile is inactive and can\'t be applied.';

  @override
  String get apiErrorWarehouseInTransitLocation =>
      'An in-transit warehouse can\'t be used here.';

  @override
  String get apiErrorWarehouseInTransitManaged =>
      'In-transit warehouses are managed by the system and can\'t be edited.';

  @override
  String get apiErrorWarehouseRequired =>
      'Choose a warehouse. Your point of sale has none.';

  @override
  String get apiValidationContactNameBlank => 'The name can\'t be blank.';

  @override
  String get apiValidationEmailAddressInvalid =>
      'That isn\'t a valid email address.';

  @override
  String get apiValidationProductBarcodeInvalid =>
      'The barcode must be empty or exactly 13 digits (EAN-13).';

  @override
  String get apiValidationProductCodeHasWhitespace =>
      'The code can\'t contain spaces.';

  @override
  String get apiValidationProfileDuplicateSystemObject =>
      'A permission appears twice in this profile.';

  @override
  String get apiValidationProfileUnknownSystemObject =>
      'The profile has a permission the server doesn\'t recognize.';

  @override
  String get apiValidationSupplierAgreementEndBeforeStart =>
      'The end date can\'t be before the start date.';

  @override
  String get apiValidationUserIdNotAlphanumeric =>
      'The username can only have letters and numbers.';

  @override
  String apiResourceCustomerAddress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'addresses',
      one: 'address',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerAddress => 'feminine';

  @override
  String apiResourceCustomerContact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'contacts',
      one: 'contact',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerContact => 'masculine';

  @override
  String apiResourceCustomerTaxpayer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tax recipients',
      one: 'tax recipient',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCustomerTaxpayer => 'masculine';

  @override
  String apiResourceSupplierAddress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'addresses',
      one: 'address',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplierAddress => 'feminine';

  @override
  String apiResourceSupplierAgreement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'agreements',
      one: 'agreement',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplierAgreement => 'masculine';

  @override
  String apiResourceSupplierBankAccount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bank accounts',
      one: 'bank account',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplierBankAccount => 'feminine';

  @override
  String apiResourceSupplierContact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'contacts',
      one: 'contact',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderSupplierContact => 'masculine';

  @override
  String get paymentReverseTitle => 'Reverse application';

  @override
  String paymentReverseSubject(String amount, String order) {
    return '$amount applied to order #$order.';
  }

  @override
  String get paymentReverseReasonLabel => 'Reason';

  @override
  String get paymentReverseRefundWarning =>
      'This order has refunds. Reversing the payment does not undo the refund.';

  @override
  String get paymentReverseConfirm => 'Reverse';

  @override
  String get paymentReverseDone => 'Application reversed';

  @override
  String get paymentApplyAction => 'Apply to order';

  @override
  String paymentApplyTitle(String payment) {
    return 'Apply payment #$payment';
  }

  @override
  String paymentApplyUnapplied(String amount) {
    return 'Unapplied: $amount';
  }

  @override
  String get paymentApplySearchHint => 'Order or folio…';

  @override
  String get paymentApplyColumnFolio => 'Folio';

  @override
  String get paymentApplyColumnTotal => 'Total';

  @override
  String get paymentApplyColumnBalance => 'Balance';

  @override
  String get paymentApplyAmountLabel => 'Amount to apply';

  @override
  String paymentApplyAmountMax(String amount) {
    return 'Maximum $amount';
  }

  @override
  String paymentApplyAmountTooHigh(String amount) {
    return 'It can\'t be more than $amount.';
  }

  @override
  String get paymentApplyAmountInvalid => 'Enter an amount above zero.';

  @override
  String paymentApplyEmpty(String currency) {
    return 'This customer has no orders to pay in $currency.';
  }

  @override
  String get paymentApplyConfirm => 'Apply';

  @override
  String paymentApplyDone(String order) {
    return 'Payment applied to #$order';
  }

  @override
  String get paymentRecordAction => 'Record payment';

  @override
  String get paymentRecordActionShort => 'Payment';

  @override
  String get paymentRecordCurrencyLabel => 'Currency';

  @override
  String get paymentRecordSave => 'Record';

  @override
  String get paymentRecordSaving => 'Recording…';

  @override
  String get paymentRecordErrorWalkIn =>
      'Choose a named customer: the general public can\'t hold advances or credit payments.';

  @override
  String get paymentRecordErrorReference => 'This method needs a reference.';

  @override
  String get paymentRecordErrorAmount => 'Enter an amount above zero.';

  @override
  String get paymentRecordErrorCashSession =>
      'To record cash you need a cash session open today.';

  @override
  String get paymentRecordGoToSessions => 'Go to cash sessions';

  @override
  String get paymentRecordUnknownResult =>
      'We don\'t know whether the payment was recorded: the connection was lost. Look for it in Payments before trying again.';

  @override
  String get salesOrderPaymentsButton => 'Payments';

  @override
  String salesOrderPaymentsTitle(String order) {
    return 'Payments on order #$order';
  }

  @override
  String get salesOrderPaymentOpenTooltip => 'Open payment';

  @override
  String get paymentApplyNoMatches => 'No order matches the search.';

  @override
  String get paymentVerificationMenuTitle => 'Payment verification';

  @override
  String get paymentVerificationEmpty =>
      'There are no unverified payments for these filters.';

  @override
  String get paymentVerificationMethodAll => 'All';

  @override
  String get paymentVerificationFacilityAll => 'All';

  @override
  String get paymentVerifyAction => 'Verify';

  @override
  String get paymentRejectAction => 'Reject';

  @override
  String get paymentVerifyTitle => 'Verify payment';

  @override
  String get paymentRejectTitle => 'Reject payment';

  @override
  String get paymentVerifyIrreversible =>
      'Confirm the money is in the bank. This can\'t be undone.';

  @override
  String get paymentRejectReasonLabel => 'Reason';

  @override
  String get paymentRejectNote =>
      'The payment stays unverified; the rejection is recorded with your name and the date.';

  @override
  String paymentVerifiedSnack(String id) {
    return 'Payment $id verified.';
  }

  @override
  String paymentRejectedSnack(String id) {
    return 'Rejection recorded. Payment $id stays unverified and stays in the verification list.';
  }

  @override
  String get paymentVerifyUnknown =>
      'We don\'t know whether it was verified: the connection was lost. The list was refreshed.';

  @override
  String get paymentRejectUnknown =>
      'We don\'t know whether the rejection was recorded: the connection was lost. The list was refreshed.';

  @override
  String get apiErrorPaymentAlreadyVerified =>
      'Someone else already verified this payment.';

  @override
  String get navDeliveryOrders => 'Delivery orders';

  @override
  String deliveryOrderTitle(String serial) {
    return 'Delivery order $serial';
  }

  @override
  String get deliveryOrderTitleDraft => 'Delivery order · Draft';

  @override
  String get deliveryOrderDraftFolio => 'Draft';

  @override
  String get deliveryOrdersEmpty => 'No delivery orders match these filters.';

  @override
  String get deliveryOrdersSearchHint => 'Folio';

  @override
  String get deliveryOrdersNoFacilityTitle => 'No facility configured';

  @override
  String get deliveryOrdersNoFacilityMessage =>
      'Your account has no facility assigned, so delivery orders cannot be listed. Ask your administrator to configure one on your user.';

  @override
  String get deliveryOrderBackToList => 'Back to delivery orders';

  @override
  String get deliveryOrderStatusDraft => 'Draft';

  @override
  String get deliveryOrderStatusPendingApproval => 'Pending approval';

  @override
  String get deliveryOrderStatusApproved => 'Approved';

  @override
  String get deliveryOrderStatusReadyForPickup => 'Ready for pickup';

  @override
  String get deliveryOrderStatusPickedUp => 'Picked up';

  @override
  String get deliveryOrderStatusInPreparation => 'In preparation';

  @override
  String get deliveryOrderStatusInTransit => 'In transit';

  @override
  String get deliveryOrderStatusDelivered => 'Delivered';

  @override
  String get deliveryOrderStatusPartiallyDelivered => 'Partially delivered';

  @override
  String get deliveryOrderStatusFailed => 'Failed';

  @override
  String get deliveryOrderStatusCancelled => 'Cancelled';

  @override
  String get deliveryOrderTypeDelivery => 'Delivery';

  @override
  String get deliveryOrderTypePickup => 'Store pickup';

  @override
  String get deliveryOrderColumnSerial => 'Folio';

  @override
  String get deliveryOrderColumnCustomer => 'Customer';

  @override
  String get deliveryOrderColumnType => 'Type';

  @override
  String get deliveryOrderColumnScheduled => 'Scheduled';

  @override
  String get deliveryOrderColumnDestination => 'Destination';

  @override
  String get deliveryOrderColumnSalesOrders => 'Sales';

  @override
  String get deliveryOrderColumnStatus => 'Status';

  @override
  String get deliveryOrderFactFacility => 'Facility';

  @override
  String get deliveryOrderFactPriority => 'Priority';

  @override
  String get deliveryOrderFactContact => 'Contact';

  @override
  String get deliveryOrderFactComment => 'Comment';

  @override
  String get deliveryOrderFactParent => 'From order';

  @override
  String get deliveryOrderFactChild => 'Derived order';

  @override
  String get deliveryOrderLineColumnCode => 'Code';

  @override
  String get deliveryOrderLineColumnProduct => 'Product';

  @override
  String get deliveryOrderLineColumnWarehouse => 'Warehouse';

  @override
  String get deliveryOrderLineColumnSalesOrder => 'Sale';

  @override
  String get deliveryOrderLineColumnOrdered => 'Ordered';

  @override
  String get deliveryOrderLineColumnCommitted => 'Committed';

  @override
  String get deliveryOrderLineColumnDelivered => 'Delivered';

  @override
  String get deliveryOrderLineColumnReturned => 'Returned';

  @override
  String get deliveryOrderLineColumnOpen => 'Open';

  @override
  String get deliveryOrderLinesTitle => 'Lines';

  @override
  String get deliveryOrderHistoryTitle => 'History';

  @override
  String get deliveryOrderProofTitle => 'Proof of delivery';

  @override
  String get deliveryOrderProofReceiver => 'Received by';

  @override
  String get deliveryOrderProofIdShown => 'Identification shown';

  @override
  String get deliveryOrderProofCapturedAt => 'Captured';

  @override
  String get deliveryOrderProofCapturedBy => 'Captured by';

  @override
  String get deliveryOrderProofLoadFailed => 'The proof could not be loaded';

  @override
  String get deliveryOrderProofEnlargeTooltip => 'Enlarge photo';

  @override
  String get deliveryOrderEventsEmpty => 'No history yet.';

  @override
  String deliveryOrderRejectionBanner(String reason) {
    return 'Rejection reason: $reason';
  }

  @override
  String get deliveryOrderFilterStatus => 'Status';

  @override
  String get deliveryOrderFilterType => 'Type';

  @override
  String get deliveryOrderFilterScheduled => 'Scheduled date';

  @override
  String get deliveryOrderFilterCustomer => 'Customer';

  @override
  String get deliveryOrderFilterSalesOrder => 'Sale';

  @override
  String get deliveryOrderFilterFacility => 'Facility';

  @override
  String get deliveryOrderFilterActiveStatuses => 'Active';

  @override
  String get deliveryOrderFilterAllStatuses => 'All';

  @override
  String get deliveryOrderFilterAllTypes => 'All';

  @override
  String get deliveryOrderFilterMyFacility => 'My facility';

  @override
  String get deliveryOrderFilterSalesOrderHint => 'Sale number';

  @override
  String get deliveryOrderEditHeader => 'Edit header';

  @override
  String get deliveryOrderAddLine => 'Add line';

  @override
  String get deliveryOrderConfirmAction => 'Confirm';

  @override
  String get deliveryOrderCancelAction => 'Cancel order';

  @override
  String get deliveryOrderRequeueAction => 'Reschedule';

  @override
  String get deliveryOrderReadyAction => 'Ready for pickup';

  @override
  String get deliveryOrderPickupAction => 'Hand over to customer';

  @override
  String get deliveryOrderBackButton => 'Back';

  @override
  String get deliveryOrderLineEditTooltip => 'Change quantity';

  @override
  String get deliveryOrderLineRemoveTooltip => 'Remove line';

  @override
  String get deliveryOrderConfirmTitle => 'Confirm delivery order?';

  @override
  String deliveryOrderConfirmSummary(String customer, String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# lines',
      one: '# line',
    );
    return '$customer · Scheduled $date · $_temp0';
  }

  @override
  String get deliveryOrderConfirmIrreversible =>
      'Once confirmed, it can no longer be edited.';

  @override
  String get deliveryOrderConfirmNeedsLines =>
      'Add at least one line to confirm.';

  @override
  String deliveryOrderRequeueTitle(String serial) {
    return 'Reschedule order $serial?';
  }

  @override
  String deliveryOrderRequeueBody(String customer) {
    return '$customer. The order goes back to In preparation and its quantities become open again.';
  }

  @override
  String deliveryOrderReadyTitle(String serial) {
    return 'Mark order $serial ready for pickup?';
  }

  @override
  String deliveryOrderReadyBody(String customer) {
    return '$customer. The customer will be able to come and pick the goods up.';
  }

  @override
  String deliveryOrderCancelTitle(String serial) {
    return 'Cancel order $serial';
  }

  @override
  String deliveryOrderCancelSummary(String customer, String date) {
    return '$customer · Scheduled $date';
  }

  @override
  String get deliveryOrderCancelReasonLabel => 'Reason';

  @override
  String get deliveryOrderAddLineStep1Title => 'Add line · 1 of 2';

  @override
  String deliveryOrderAddLineStep2Title(String serial) {
    return 'Add line · 2 of 2 · Sale $serial';
  }

  @override
  String deliveryOrderAddLineStep1Intro(String customer, String facility) {
    return 'Completed sales of $customer at $facility';
  }

  @override
  String get deliveryOrderAddLineSearchHint => 'Sale folio';

  @override
  String get deliveryOrderAddLineSaleColumnSerial => 'Folio';

  @override
  String get deliveryOrderAddLineSaleColumnDate => 'Date';

  @override
  String get deliveryOrderAddLineSaleColumnTotal => 'Total';

  @override
  String get deliveryOrderAddLineLoadMore => 'Load more';

  @override
  String get deliveryOrderAddLineColumnRemaining => 'Remaining';

  @override
  String get deliveryOrderAddLineColumnQuantity => 'Quantity';

  @override
  String get deliveryOrderAddLineAnotherSale => 'Another sale';

  @override
  String get deliveryOrderAddLineSubmit => 'Add';

  @override
  String get deliveryOrderAddLineEmptySales =>
      'This customer has no sales with goods left to deliver at this facility.';

  @override
  String get deliveryOrderAddLineEmptyLines =>
      'This sale has nothing left to deliver.';

  @override
  String deliveryOrderAddLineQuantityInvalid(String remaining) {
    return 'Enter a quantity greater than 0 and at most $remaining.';
  }

  @override
  String get deliveryOrderLineQuantityTitle => 'Change quantity';

  @override
  String deliveryOrderLineQuantityOrdered(String quantity) {
    return 'Ordered on the sale: $quantity';
  }

  @override
  String get deliveryOrderLineQuantityLabel => 'Quantity';

  @override
  String get deliveryOrderLineQuantityInvalid =>
      'Enter a quantity greater than 0.';

  @override
  String deliveryOrderLineRemoveTitle(String product) {
    return 'Remove $product from the order?';
  }

  @override
  String get deliveryOrderLineRemoveBody =>
      'The quantity becomes available for delivery again.';

  @override
  String get deliveryOrderLineRemoveAction => 'Remove';

  @override
  String deliveryOrderPickupTitle(String serial) {
    return 'Hand over to customer · Order $serial';
  }

  @override
  String get deliveryOrderPickupNameLabel => 'Receiver name';

  @override
  String get deliveryOrderPickupIdLabel => 'Identification shown';

  @override
  String get deliveryOrderPickupPhotoLabel => 'Photo';

  @override
  String get deliveryOrderPickupChooseFile => 'Choose file';

  @override
  String get deliveryOrderPickupClearFile => 'Remove file';

  @override
  String get deliveryOrderPickupSubmit => 'Hand over';

  @override
  String get deliveryOrderHeaderTitle => 'Edit header';

  @override
  String get deliveryOrderHeaderScheduledLabel => 'Scheduled date';

  @override
  String get deliveryOrderHeaderPriorityLabel => 'Priority';

  @override
  String get deliveryOrderHeaderDestinationLabel => 'Destination';

  @override
  String get deliveryOrderHeaderContactLabel => 'Contact';

  @override
  String get deliveryOrderHeaderCommentLabel => 'Comment';

  @override
  String get deliveryOrderHeaderPriorityInvalid =>
      'Enter a whole number, 0 or more.';

  @override
  String deliveryOrderHeaderPickupDestination(String facility) {
    return 'Store $facility';
  }

  @override
  String deliveryOrderSnackConfirmed(String serial) {
    return 'Order $serial confirmed';
  }

  @override
  String deliveryOrderSnackCancelled(String serial) {
    return 'Order $serial cancelled';
  }

  @override
  String deliveryOrderSnackRequeued(String serial) {
    return 'Order $serial rescheduled';
  }

  @override
  String deliveryOrderSnackReady(String serial) {
    return 'Order $serial ready for pickup';
  }

  @override
  String deliveryOrderSnackPickedUp(String serial) {
    return 'Order $serial handed over to the customer';
  }

  @override
  String deliveryOrderSnackHeaderSaved(String serial) {
    return 'Order $serial header saved';
  }

  @override
  String deliveryOrderSnackLineAdded(String serial) {
    return 'Line added to order $serial';
  }

  @override
  String deliveryOrderSnackLineUpdated(String serial) {
    return 'Quantity updated on order $serial';
  }

  @override
  String deliveryOrderSnackLineRemoved(String serial) {
    return 'Line removed from order $serial';
  }

  @override
  String get deliveryOrderActionUnknown =>
      'We don\'t know whether it completed: the connection was lost. The order was refreshed.';

  @override
  String apiErrorDeliveryOrderInsufficientNotice(
    String minHours,
    String earliest,
  ) {
    return 'At least $minHours h of notice are required. Earliest date: $earliest.';
  }

  @override
  String get apiErrorDeliveryOrderNoLines => 'The delivery order has no lines.';

  @override
  String get apiErrorDeliveryOrderNotFailed =>
      'Only a failed order can be rescheduled.';

  @override
  String get apiErrorDeliveryOrderOnItinerary =>
      'This order is on an open delivery itinerary. Remove it from the itinerary before cancelling it.';

  @override
  String get apiErrorDeliveryOrderProofIncomplete =>
      'The proof is incomplete: enter who received the goods and the identification they showed.';

  @override
  String get navDeliveryOrderApproval => 'Delivery approval';

  @override
  String get deliveryOrderApprovalColumnPriority => 'Prio.';

  @override
  String get deliveryOrderApprovalEmpty =>
      'No delivery orders are waiting for approval.';

  @override
  String get deliveryOrderApprovalNoFacilityTitle => 'No facility configured';

  @override
  String get deliveryOrderApprovalNoFacilityMessage =>
      'Your account has no facility assigned. Delivery approval shows your facility\'s orders. Ask your administrator to configure one on your user.';

  @override
  String get deliveryOrderApprovalForbidden =>
      'You don\'t have access to delivery approval.';

  @override
  String get deliveryOrderApproveAction => 'Approve';

  @override
  String get deliveryOrderRejectAction => 'Reject';

  @override
  String deliveryOrderApproveTitle(String serial) {
    return 'Approve delivery order $serial?';
  }

  @override
  String get deliveryOrderApproveNextDelivery =>
      'It will move to In preparation and appear for the warehouse.';

  @override
  String get deliveryOrderApproveNextPickup =>
      'It will move to Approved; then it is marked ready for pickup.';

  @override
  String deliveryOrderRejectTitle(String serial) {
    return 'Reject delivery order $serial';
  }

  @override
  String deliveryOrderRejectSummary(String customer, String date) {
    return '$customer · Scheduled $date';
  }

  @override
  String get deliveryOrderRejectReasonLabel => 'Reason';

  @override
  String get deliveryOrderRejectNote =>
      'The order goes back to its author as a draft so they can fix it and confirm it again. The reason stays on the order.';

  @override
  String deliveryOrderSnackApproved(String serial, String status) {
    return 'Order $serial approved: $status';
  }

  @override
  String deliveryOrderSnackRejected(String serial) {
    return 'Order $serial rejected. It went back to draft with the reason.';
  }

  @override
  String get apiErrorDeliveryOrderNotPendingApproval =>
      'This order is no longer pending approval.';

  @override
  String get navForDelivery => 'For delivery';

  @override
  String get forDeliveryPeriodLabel => 'Period';

  @override
  String get forDeliveryPeriodEarlier => 'Earlier';

  @override
  String get forDeliveryPeriodYesterday => 'Yesterday';

  @override
  String get forDeliveryPeriodToday => 'Today';

  @override
  String get forDeliveryPeriodTomorrow => 'Tomorrow';

  @override
  String get forDeliveryPeriodDayAfter => 'Day after tomorrow';

  @override
  String get forDeliveryPeriodLater => 'Later';

  @override
  String forDeliveryPeriodOptionDated(String label, String date, int total) {
    return '$label · $date ($total)';
  }

  @override
  String forDeliveryPeriodOptionUndated(String label, int total) {
    return '$label ($total)';
  }

  @override
  String get forDeliveryNoDate => 'No date';

  @override
  String get forDeliveryEmpty => 'No deliveries pending for this period.';

  @override
  String get forDeliveryColumnPriority => 'Prio.';

  @override
  String get forDeliveryColumnProduct => 'Product';

  @override
  String get forDeliveryColumnWarehouse => 'Warehouse';

  @override
  String get forDeliveryColumnOpenQuantity => 'Pending';

  @override
  String get deliveryOrderViewTicket => 'View ticket';

  @override
  String get deliveryOrderViewLetter => 'View letter format';

  @override
  String get deliveryTicketScopeTitle => 'Which lines to print?';

  @override
  String get deliveryTicketScopeAll => 'All warehouses';

  @override
  String documentDeliveryTicketTitle(String folio) {
    return 'Delivery ticket · $folio';
  }

  @override
  String documentDeliveryTicketWarehouseTitle(String folio, String warehouse) {
    return 'Delivery ticket · $folio · $warehouse';
  }

  @override
  String documentDeliveryOrderLetterTitle(String folio) {
    return 'Delivery order · $folio (letter)';
  }

  @override
  String get apiErrorDeliveryOrderNotApproved =>
      'The delivery order isn\'t approved yet, so it can\'t be printed.';

  @override
  String get apiErrorDeliveryOrderUnknownWarehouse =>
      'The chosen warehouse doesn\'t exist.';

  @override
  String get apiErrorDeliveryOrderNoLinesFromWarehouse =>
      'No line of this order leaves from the chosen warehouse.';

  @override
  String get taxpayerBatchesSectionTitle => 'Series';

  @override
  String taxpayerBatchesSectionTitleWithCount(int count) {
    return 'Series ($count)';
  }

  @override
  String get taxpayerBatchesEmpty =>
      'This issuer has no series. Without a series of the right type it can\'t issue that document.';

  @override
  String get taxpayerBatchColumnSeries => 'Series';

  @override
  String get taxpayerBatchColumnType => 'Type';

  @override
  String get taxpayerBatchColumnTemplate => 'Template';

  @override
  String get taxpayerBatchColumnInUse => 'In use';

  @override
  String get taxpayerBatchDialogCreateTitle => 'New series';

  @override
  String get taxpayerBatchDialogViewTitle => 'View series';

  @override
  String get taxpayerBatchDialogEditTitle => 'Edit series';

  @override
  String get taxpayerBatchSeriesLabel => 'Series';

  @override
  String get taxpayerBatchTypeLabel => 'Document type';

  @override
  String get taxpayerBatchTemplateNameLabel => 'Template name';

  @override
  String get taxpayerBatchLogoLabel => 'Logo (file name)';

  @override
  String get taxpayerBatchHeaderHeightLabel => 'Header height (mm)';

  @override
  String get taxpayerBatchFooterHeightLabel => 'Footer height (mm)';

  @override
  String get taxpayerBatchInUseNote =>
      'Documents have already been issued with this series; only the template can change.';

  @override
  String get taxpayerBatchAccountsTitle => 'Bank accounts';

  @override
  String get taxpayerBatchAccountBank => 'Bank';

  @override
  String get taxpayerBatchAccountNumber => 'Account';

  @override
  String get taxpayerBatchAccountClabe => 'CLABE';

  @override
  String get taxpayerBatchAccountCurrency => 'Currency';

  @override
  String get taxpayerBatchAddAccount => 'Add account';

  @override
  String get taxpayerBatchMoveAccountUp => 'Move up';

  @override
  String get taxpayerBatchMoveAccountDown => 'Move down';

  @override
  String get taxpayerBatchRemoveAccount => 'Remove account';

  @override
  String get taxpayerBatchNoAccounts => 'No bank accounts';

  @override
  String get taxpayerBatchCloseButton => 'Close';

  @override
  String get taxpayerBatchDeleteTitle => 'Delete series?';

  @override
  String taxpayerBatchDeleteMessage(String series, String type) {
    return 'Series $series ($type) will be deleted.';
  }

  @override
  String get taxpayerBatchSeriesRequiredError => 'Enter the series.';

  @override
  String get taxpayerBatchSeriesTooLongError =>
      'The series can have at most 10 characters.';

  @override
  String get taxpayerBatchTypeRequiredError => 'Choose the document type.';

  @override
  String get taxpayerBatchTemplateNameRequiredError =>
      'Enter the template name.';

  @override
  String get taxpayerBatchTemplateNameTooLongError =>
      'The template name can have at most 50 characters.';

  @override
  String get taxpayerBatchHeightInvalidError =>
      'Enter a whole number, 0 or more.';

  @override
  String get fiscalDocumentKindInvoice => 'Invoice';

  @override
  String get fiscalDocumentKindFeeReceipt => 'Fee receipt';

  @override
  String get fiscalDocumentKindRentReceipt => 'Rent receipt';

  @override
  String get fiscalDocumentKindDebitNote => 'Debit note';

  @override
  String get fiscalDocumentKindCreditNote => 'Credit note';

  @override
  String get fiscalDocumentKindPaymentReceipt => 'Payment receipt';

  @override
  String get fiscalDocumentKindAdvancePaymentsApplied =>
      'Advance payments applied';

  @override
  String fiscalDocumentKindUnknown(int code) {
    return 'Unknown type ($code)';
  }

  @override
  String get apiErrorTaxpayerBatchInUseUpdate =>
      'The series is already used by issued documents; only its template can change.';

  @override
  String get apiErrorTaxpayerBatchInUseDelete =>
      'The series is already used by issued documents and can\'t be deleted.';

  @override
  String get apiValidationTaxpayerBatchSeriesBlank =>
      'The series can\'t be blank.';

  @override
  String apiResourceTaxpayerBatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'series',
      one: 'series',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderTaxpayerBatch => 'feminine';

  @override
  String get taxpayerBatchSaveFailed => 'The series couldn\'t be saved.';

  @override
  String get taxpayerBatchDeleteFailed => 'The series couldn\'t be deleted.';

  @override
  String get navFiscalDocuments => 'Invoices';

  @override
  String fiscalDocumentTitle(String folio) {
    return 'Invoice $folio';
  }

  @override
  String fiscalDocumentTitleKind(String kind, String folio) {
    return '$kind $folio';
  }

  @override
  String fiscalDocumentTitleDraft(int id) {
    return 'Draft #$id';
  }

  @override
  String get fiscalDocumentDraftFolio => 'Draft';

  @override
  String get fiscalDocumentsEmpty => 'There are no invoices yet.';

  @override
  String get fiscalDocumentsSearchHint => 'Folio, UUID, recipient RFC or name';

  @override
  String get fiscalDocumentBackToList => 'Back to invoices';

  @override
  String get fiscalDocumentNotFound => 'We could not find this document.';

  @override
  String get fiscalDocumentLoadFailed => 'The document could not be loaded.';

  @override
  String get fiscalDocumentStatusDraft => 'Draft';

  @override
  String get fiscalDocumentStatusSealed => 'Sealed';

  @override
  String get fiscalDocumentStatusIssued => 'Stamped';

  @override
  String get fiscalDocumentStatusCancelled => 'Cancelled';

  @override
  String get fiscalDocumentColFolio => 'Folio';

  @override
  String get fiscalDocumentColType => 'Type';

  @override
  String get fiscalDocumentColIssuer => 'Issuer';

  @override
  String get fiscalDocumentColRecipient => 'Recipient';

  @override
  String get fiscalDocumentColIssued => 'Issue date';

  @override
  String get fiscalDocumentColStatus => 'Status';

  @override
  String get fiscalDocumentColTotal => 'Total';

  @override
  String get fiscalDocumentFacetStatus => 'Status';

  @override
  String get fiscalDocumentFacetType => 'Type';

  @override
  String get fiscalDocumentFacetIssuer => 'Issuer';

  @override
  String get fiscalDocumentFacetIssued => 'Issue date';

  @override
  String get fiscalDocumentFacetAll => 'All';

  @override
  String get fiscalDocumentDateFacetHelper =>
      'Drafts have no issue date and do not appear when filtering by date.';

  @override
  String get fiscalDocumentBannerSealed => 'Sealed, no fiscal validity yet.';

  @override
  String get fiscalDocumentBannerReadOnlyKind =>
      'This type of document can only be viewed.';

  @override
  String fiscalDocumentBannerCancelled(String date) {
    return 'Cancelled on $date.';
  }

  @override
  String get fiscalDocumentNoCustomerNote =>
      'This draft has no customer: the recipient cannot be changed and orders cannot be added.';

  @override
  String get fiscalDocumentFactIssuer => 'Issuer';

  @override
  String get fiscalDocumentFactRecipient => 'Recipient';

  @override
  String get fiscalDocumentFactCustomer => 'Customer';

  @override
  String get fiscalDocumentFactFacility => 'Facility';

  @override
  String get fiscalDocumentFactSeriesFolio => 'Series and folio';

  @override
  String get fiscalDocumentFactIssued => 'Issue date';

  @override
  String get fiscalDocumentFactPaymentTerms => 'Payment method';

  @override
  String get fiscalDocumentFactPaymentForm => 'Payment form';

  @override
  String get fiscalDocumentFactUsage => 'CFDI use';

  @override
  String get fiscalDocumentFactCurrency => 'Currency';

  @override
  String get fiscalDocumentFactReference => 'Reference';

  @override
  String get fiscalDocumentFactComment => 'Notes';

  @override
  String get fiscalDocumentFactUuid => 'UUID';

  @override
  String get fiscalDocumentFactStamped => 'Stamp date';

  @override
  String get fiscalDocumentFactRegime => 'Regime';

  @override
  String get fiscalDocumentFactPostalCode => 'Postal code';

  @override
  String get fiscalDocumentFactIssuedOnConfirm => 'when confirmed';

  @override
  String get fiscalDocumentTermsPue => 'Payment in a single installment (PUE)';

  @override
  String get fiscalDocumentTermsPpd =>
      'Payment in installments or deferred (PPD)';

  @override
  String get fiscalDocumentLinesTitle => 'Lines';

  @override
  String get fiscalDocumentLineQuantity => 'Quantity';

  @override
  String get fiscalDocumentLineUnit => 'Unit';

  @override
  String get fiscalDocumentLineSatKey => 'SAT key';

  @override
  String get fiscalDocumentLineDescription => 'Description';

  @override
  String get fiscalDocumentLinePrice => 'Unit price';

  @override
  String get fiscalDocumentLineDiscount => 'Discount';

  @override
  String get fiscalDocumentLineTax => 'VAT';

  @override
  String get fiscalDocumentLineAmount => 'Amount';

  @override
  String fiscalDocumentLineInternalCode(String code) {
    return 'Internal code: $code';
  }

  @override
  String get fiscalDocumentLineFromOrder => 'Order';

  @override
  String get fiscalDocumentLinesEmpty => 'The document has no lines.';

  @override
  String get fiscalDocumentTaxIva16 => '16 %';

  @override
  String get fiscalDocumentTaxZero => '0 %';

  @override
  String get fiscalDocumentTaxExempt => 'Exempt';

  @override
  String fiscalDocumentTaxOther(String rate) {
    return '$rate';
  }

  @override
  String get fiscalDocumentRelationsTitle => 'Related documents';

  @override
  String get fiscalDocumentTotalSubtotal => 'Subtotal';

  @override
  String get fiscalDocumentTotalDiscount => 'Discount';

  @override
  String get fiscalDocumentTotalTax => 'VAT';

  @override
  String get fiscalDocumentTotalTotal => 'Total';

  @override
  String get fiscalDocumentTotalEstimated => 'Total (estimated)';

  @override
  String get fiscalDocumentRelationSubstitution =>
      '04 · Substitution of a cancelled CFDI';

  @override
  String get fiscalDocumentRelationAdvance => '07 · Application of an advance';

  @override
  String get fiscalDocumentRelationCreditNote => '01 · Credit note';

  @override
  String get fiscalDocumentNewAction => 'New invoice';

  @override
  String get fiscalDocumentEditHeader => 'Edit header';

  @override
  String get fiscalDocumentAddOrder => 'Add order';

  @override
  String get fiscalDocumentAddProduct => 'Add product';

  @override
  String get fiscalDocumentAddRelation => 'Add relation';

  @override
  String get fiscalDocumentConfirmAction => 'Confirm';

  @override
  String get fiscalDocumentReopenAction => 'Reopen';

  @override
  String get fiscalDocumentViewPdf => 'View PDF';

  @override
  String get fiscalDocumentDownloadXml => 'Download XML';

  @override
  String get fiscalDocumentNewTitle => 'New invoice';

  @override
  String get fiscalDocumentNewCustomer => 'Customer';

  @override
  String get fiscalDocumentNewRecipient => 'Recipient RFC';

  @override
  String get fiscalDocumentNewNoTaxpayers =>
      'This customer has no registered RFC.';

  @override
  String get fiscalDocumentNewCreate => 'Create';

  @override
  String get fiscalDocumentHeaderTitle => 'Edit header';

  @override
  String get fiscalDocumentHeaderRecipient => 'Recipient (RFC)';

  @override
  String get fiscalDocumentHeaderSeries => 'Series';

  @override
  String get fiscalDocumentHeaderUsage => 'CFDI use';

  @override
  String get fiscalDocumentHeaderTerms => 'Payment method';

  @override
  String get fiscalDocumentHeaderForm => 'Payment form';

  @override
  String get fiscalDocumentHeaderIssued => 'Issue date';

  @override
  String get fiscalDocumentHeaderFacility => 'Facility';

  @override
  String get fiscalDocumentHeaderReference => 'Reference';

  @override
  String get fiscalDocumentHeaderComment => 'Notes';

  @override
  String get fiscalDocumentHeaderSeriesLocked =>
      'The series cannot change once the folio is assigned.';

  @override
  String get fiscalDocumentHeaderFormPpd => '99 — To be defined';

  @override
  String get fiscalDocumentHeaderIssuedHelper =>
      'Empty: the confirmation date is used. If set, it must be within the last 72 hours.';

  @override
  String get fiscalDocumentHeaderIssuedOutOfRange =>
      'The date must be within the last 72 hours and not in the future.';

  @override
  String get fiscalDocumentHeaderSaved => 'Header updated.';

  @override
  String get fiscalDocumentLineDialogTitle => 'Edit line';

  @override
  String get fiscalDocumentLineFieldQuantity => 'Quantity';

  @override
  String get fiscalDocumentLineFieldPrice => 'Unit price';

  @override
  String get fiscalDocumentLineFieldDiscount => 'Discount %';

  @override
  String get fiscalDocumentLineFieldTax => 'VAT';

  @override
  String get fiscalDocumentLineFieldCode => 'Internal code';

  @override
  String get fiscalDocumentLineFieldName => 'Description';

  @override
  String get fiscalDocumentLineFieldComment => 'Comment';

  @override
  String get fiscalDocumentLineNameHelper =>
      'If left blank, it resets to the product name.';

  @override
  String get fiscalDocumentLineQuantityInvalid =>
      'Enter a quantity greater than 0.';

  @override
  String get fiscalDocumentLinePriceInvalid => 'Enter a price of 0 or more.';

  @override
  String get fiscalDocumentLineDiscountInvalid =>
      'Enter a discount between 0 and 100.';

  @override
  String get fiscalDocumentLineCodeTooLong =>
      'The internal code can be up to 35 characters.';

  @override
  String get fiscalDocumentRemoveLineTitle => 'Remove line';

  @override
  String get fiscalDocumentRemoveLineBody =>
      'Remove this line from the document?';

  @override
  String get fiscalDocumentRemoveAction => 'Remove';

  @override
  String get fiscalDocumentAddOrderTitle => 'Add order';

  @override
  String get fiscalDocumentAddOrderSearch => 'Search orders';

  @override
  String get fiscalDocumentAddOrderEmpty =>
      'The customer has no completed orders.';

  @override
  String fiscalDocumentOrderAdded(String folio) {
    return 'The lines of order $folio were added.';
  }

  @override
  String get fiscalDocumentAddProductTitle => 'Add product';

  @override
  String get fiscalDocumentAddProductPicker => 'Product';

  @override
  String get fiscalDocumentProductAdded => 'Product added.';

  @override
  String get fiscalDocumentAddRelationTitle => 'Add relation';

  @override
  String get fiscalDocumentRelationType => 'Relation type';

  @override
  String get fiscalDocumentRelationDocument => 'Document';

  @override
  String get fiscalDocumentRelationSearch => 'Search documents';

  @override
  String get fiscalDocumentRelationEmpty => 'There are no documents to relate.';

  @override
  String get fiscalDocumentRelationAdded => 'Relation added.';

  @override
  String get fiscalDocumentRemoveRelationTitle => 'Remove relation';

  @override
  String get fiscalDocumentRemoveRelationBody =>
      'Remove this related document?';

  @override
  String get fiscalDocumentConfirmTitle => 'Confirm document';

  @override
  String fiscalDocumentConfirmBody(String series) {
    return 'The next folio of series $series will be assigned and the document will be sealed. After that it can only be reopened while it is not stamped.';
  }

  @override
  String fiscalDocumentConfirmBodyKeepsFolio(String folio) {
    return 'The document keeps folio $folio and will be sealed. After that it can only be reopened while it is not stamped.';
  }

  @override
  String fiscalDocumentConfirmed(String kind, String folio) {
    return '$kind $folio sealed.';
  }

  @override
  String get fiscalDocumentReopenTitle => 'Reopen document';

  @override
  String fiscalDocumentReopenBody(String folio) {
    return 'The document goes back to draft and keeps folio $folio. The seal is discarded.';
  }

  @override
  String fiscalDocumentReopened(String kind, String folio) {
    return '$kind $folio reopened.';
  }

  @override
  String get fiscalDocumentXmlSaved => 'XML saved.';

  @override
  String get fiscalDocumentUnknownResult =>
      'We do not know if it completed: the connection was lost. The document was refreshed.';

  @override
  String get apiErrorFiscalDocumentNotIssued =>
      'This document has not been stamped yet, so it has no PDF or XML and cannot be cancelled.';

  @override
  String apiErrorFiscalDocumentVersionNotPrintable(String version) {
    return 'This document is CFDI version $version and cannot be printed.';
  }

  @override
  String get apiErrorFiscalDocumentNotStamped =>
      'This document is not stamped, so its PDF cannot be generated.';

  @override
  String get apiErrorFiscalDocumentXmlUnavailable =>
      'The XML of this document is not available.';

  @override
  String get apiErrorFiscalDocumentIssuerHasNoSeries =>
      'The issuer has no series for this type of document. Create one on the issuer and try again.';

  @override
  String apiErrorFiscalDocumentSeriesNotOfType(String batch) {
    return 'Series $batch is not for this type of document.';
  }

  @override
  String get apiErrorFiscalDocumentRecipientNotLinked =>
      'That RFC is not registered on the customer.';

  @override
  String get apiErrorFiscalDocumentFieldNotForType =>
      'Some fields do not apply to this type of document.';

  @override
  String get apiErrorFiscalDocumentUnknownFacility =>
      'The chosen facility does not exist.';

  @override
  String get apiErrorFiscalDocumentSeriesLocked =>
      'The series cannot be changed because the invoice already has a folio.';

  @override
  String apiErrorFiscalDocumentUnknownUsage(String usage) {
    return 'CFDI use $usage does not exist.';
  }

  @override
  String get apiErrorFiscalDocumentIssueDateOutOfRange =>
      'The issue date must be within the last 72 hours and not in the future.';

  @override
  String get apiErrorFiscalDocumentNotDraft =>
      'This document is no longer a draft and cannot be changed.';

  @override
  String get apiErrorFiscalDocumentNotSealed =>
      'Only a sealed document that is not being stamped can be stamped or reopened.';

  @override
  String get apiErrorFiscalDocumentTypeNotSupported =>
      'This type of document cannot be changed here.';

  @override
  String get apiErrorFiscalDocumentOrderNotInvoiceable =>
      'That order cannot be invoiced: it must be completed and not cancelled.';

  @override
  String get apiErrorFiscalDocumentNoInvoiceableLines =>
      'That order has no lines left to invoice.';

  @override
  String get apiErrorFiscalDocumentProductUnpriced =>
      'The product is not on the customer’s price list.';

  @override
  String apiErrorFiscalDocumentQuantityExceedsInvoiceable(String remaining) {
    return 'Only $remaining are left to invoice on this order line.';
  }

  @override
  String apiErrorFiscalDocumentQuantityExceedsInvoiceableLine(
    String line,
    String remaining,
  ) {
    return 'Line $line: only $remaining are left to invoice on this order line.';
  }

  @override
  String get apiErrorFiscalDocumentRelationNotAllowed =>
      'That document cannot be related to this invoice: it must have the same issuer and recipient and the status the relation type requires.';

  @override
  String get apiErrorFiscalDocumentAlreadyRelated =>
      'That document is already related to this invoice.';

  @override
  String get apiErrorFiscalDocumentRelationTypesMixed =>
      'An invoice can only have relations of one type.';

  @override
  String get apiErrorFiscalDocumentNoLines => 'The document has no lines.';

  @override
  String apiErrorFiscalDocumentLineMissingSatKey(String line) {
    return 'Line $line: the SAT product key or unit is missing.';
  }

  @override
  String apiErrorFiscalDocumentLineQuantityNotPositive(String line) {
    return 'Line $line: the quantity must be greater than 0.';
  }

  @override
  String get apiErrorFiscalDocumentRecipientIncomplete =>
      'The recipient’s tax data is incomplete (name, regime or postal code).';

  @override
  String get apiErrorFiscalDocumentNoValidCertificate =>
      'The issuer has no valid certificate to seal or cancel with.';

  @override
  String apiErrorFiscalDocumentSeriesMissing(String batch) {
    return 'Series $batch no longer exists.';
  }

  @override
  String get apiErrorFiscalDocumentCertificateCannotSign =>
      'The issuer’s certificate cannot sign this document.';

  @override
  String get apiValidationFiscalDocumentTaxRateInvalid =>
      'The VAT rate must be 16 %, 0 % or exempt.';

  @override
  String get apiValidationFiscalDocumentPaymentFormUnknown =>
      'The payment form is not valid.';

  @override
  String apiResourceFiscalDocumentLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'invoice lines',
      one: 'invoice line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderFiscalDocumentLine => 'feminine';

  @override
  String apiResourceFiscalDocumentRelation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'related documents',
      one: 'related document',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderFiscalDocumentRelation => 'masculine';

  @override
  String fiscalDocumentAddOrderIntro(String customer) {
    return 'Completed orders of $customer. Pick the one to invoice.';
  }

  @override
  String get fiscalDocumentAddOrderColFolio => 'Order';

  @override
  String get fiscalDocumentAddOrderColDate => 'Date';

  @override
  String get fiscalDocumentAddOrderColTotal => 'Total';

  @override
  String get fiscalDocumentAddOrderLoadMore => 'Load more';

  @override
  String get fiscalDocumentHeaderIssuedOnConfirm => 'When confirmed';

  @override
  String get fiscalDocumentHeaderPickIssued => 'Pick date and time';

  @override
  String get fiscalDocumentHeaderReferenceTooLong =>
      'The reference can be up to 25 characters.';

  @override
  String get fiscalDocumentHeaderCommentTooLong =>
      'The notes can be up to 1000 characters.';

  @override
  String get fiscalDocumentHeaderTermsPue => 'PUE';

  @override
  String get fiscalDocumentHeaderTermsPpd => 'PPD';

  @override
  String get fiscalDocumentLineEditTooltip => 'Edit line';

  @override
  String get fiscalDocumentLineRemoveTooltip => 'Remove line';

  @override
  String get fiscalDocumentRelationRemoveTooltip => 'Remove relation';

  @override
  String get navInventoryGroup => 'Inventory';

  @override
  String get navOperationGroup => 'Operations';

  @override
  String get navFinanceGroup => 'Finance';

  @override
  String get navSystemGroup => 'System';

  @override
  String get navInventoryReceipts => 'Warehouse receipts';

  @override
  String inventoryReceiptTitle(String folio) {
    return 'Receipt $folio';
  }

  @override
  String inventoryReceiptTitleDraft(String id) {
    return 'Receipt · Draft #$id';
  }

  @override
  String inventoryReceiptTitleUnnumbered(String id) {
    return 'Receipt · #$id';
  }

  @override
  String get inventoryDocumentStatusDraft => 'Draft';

  @override
  String get documentDraftMarker => 'Draft';

  @override
  String get inventoryDocumentStatusCompleted => 'Confirmed';

  @override
  String get inventoryDocumentStatusCancelled => 'Cancelled';

  @override
  String get inventoryReceiptColFolio => 'Folio';

  @override
  String get inventoryReceiptColWarehouse => 'Warehouse';

  @override
  String get inventoryReceiptColFacility => 'Facility';

  @override
  String get inventoryReceiptColPurchaseOrder => 'Purchase order';

  @override
  String get inventoryReceiptColStatus => 'Status';

  @override
  String get inventoryReceiptColCreator => 'Created by';

  @override
  String get inventoryReceiptColDate => 'Date';

  @override
  String get inventoryReceiptFacetStatus => 'Status';

  @override
  String get inventoryReceiptFacetWarehouse => 'Warehouse';

  @override
  String get inventoryReceiptFacetAll => 'All';

  @override
  String get inventoryReceiptEmpty => 'There are no warehouse receipts';

  @override
  String get inventoryReceiptFilteredEmpty => 'No receipt matches the filters.';

  @override
  String get inventoryReceiptFactStatus => 'Status';

  @override
  String get inventoryReceiptFactFolio => 'Folio';

  @override
  String get inventoryReceiptFactWarehouse => 'Warehouse';

  @override
  String get inventoryReceiptFactFacility => 'Facility';

  @override
  String get inventoryReceiptFactPurchaseOrder => 'Purchase order';

  @override
  String get inventoryReceiptFactComment => 'Notes';

  @override
  String get inventoryReceiptFactCreatedBy => 'Created by';

  @override
  String get inventoryReceiptFactModifiedBy => 'Modified by';

  @override
  String get inventoryReceiptLinesTitle => 'Lines';

  @override
  String get inventoryReceiptLineColCode => 'Code';

  @override
  String get inventoryReceiptLineColProduct => 'Product';

  @override
  String get inventoryReceiptLineColQuantity => 'Quantity received';

  @override
  String get inventoryReceiptLineColOrdered => 'Ordered';

  @override
  String get inventoryReceiptLineColElsewhere => 'Received in other receipts';

  @override
  String get inventoryReceiptLinesEmpty => 'Add the products received.';

  @override
  String get inventoryDocumentNoFacility =>
      'Your user has no facility assigned.';

  @override
  String get inventoryReceiptNewAction => 'New receipt';

  @override
  String get inventoryReceiptEditHeader => 'Edit header';

  @override
  String get inventoryReceiptAddProduct => 'Add product';

  @override
  String get inventoryReceiptConfirm => 'Confirm';

  @override
  String get inventoryReceiptCancel => 'Cancel receipt';

  @override
  String get inventoryReceiptComplementary => 'Complementary receipt';

  @override
  String get inventoryReceiptLineEditTooltip => 'Edit quantity';

  @override
  String get inventoryReceiptLineRemoveTooltip => 'Remove line';

  @override
  String get inventoryReceiptNewTitle => 'New receipt';

  @override
  String get inventoryReceiptNewSubmit => 'Create';

  @override
  String get inventoryReceiptEditHeaderTitle => 'Edit header';

  @override
  String get inventoryReceiptFieldWarehouse => 'Warehouse';

  @override
  String get inventoryReceiptFieldComment => 'Notes';

  @override
  String get inventoryReceiptFieldProduct => 'Product';

  @override
  String get inventoryReceiptFieldQuantity => 'Quantity';

  @override
  String get inventoryReceiptWarehouseFixed => 'Fixed: purchase order';

  @override
  String get inventoryReceiptAddProductTitle => 'Add product';

  @override
  String get inventoryReceiptAddProductSubmit => 'Add';

  @override
  String get inventoryReceiptLineQuantityTitle => 'Line quantity';

  @override
  String inventoryReceiptRemoveTitle(String product) {
    return 'Remove $product from the receipt?';
  }

  @override
  String get inventoryReceiptRemoveBody =>
      'The line is removed from the draft.';

  @override
  String get inventoryReceiptRemoveAction => 'Remove';

  @override
  String get inventoryReceiptConfirmTitle => 'Confirm receipt';

  @override
  String get inventoryReceiptConfirmBody =>
      'Confirming the receipt assigns a folio and adds the stock to the warehouse. It can\'t be edited afterwards.';

  @override
  String get inventoryReceiptConfirmAction => 'Confirm';

  @override
  String get inventoryReceiptBack => 'Back';

  @override
  String get inventoryReceiptCancelTitle => 'Cancel receipt';

  @override
  String get inventoryReceiptCancelDraftBody =>
      'Cancelling the draft adds no stock to the warehouse.';

  @override
  String get inventoryReceiptCancelCompletedBody =>
      'Cancelling the receipt removes from the warehouse the stock it added.';

  @override
  String get inventoryReceiptCancelAction => 'Cancel receipt';

  @override
  String inventoryReceiptOverReceipt(
    String code,
    String excess,
    String received,
    String ordered,
  ) {
    return 'Over-received $code: $excess (received $received of $ordered ordered)';
  }

  @override
  String get inventoryReceiptCostNotice =>
      'Costs were updated with exceptions.';

  @override
  String get inventoryReceiptCostNoticeClose => 'Close';

  @override
  String inventoryReceiptCostZeroPrice(String code) {
    return '$code is priced at 0; its cost was not changed.';
  }

  @override
  String inventoryReceiptCostNotRestored(String code, String receipt) {
    return 'The cost of $code was not restored: receipt $receipt changed it since.';
  }

  @override
  String inventoryReceiptRefusalProduct(String code) {
    return 'Product: $code';
  }

  @override
  String get inventoryReceiptQuantityInvalid =>
      'Enter a quantity greater than 0.';

  @override
  String get inventoryReceiptBackToList => 'Back to warehouse receipts';

  @override
  String get navInventoryIssues => 'Warehouse issues';

  @override
  String inventoryIssueTitle(String folio) {
    return 'Issue $folio';
  }

  @override
  String inventoryIssueTitleDraft(String id) {
    return 'Issue · Draft #$id';
  }

  @override
  String inventoryIssueTitleUnnumbered(String id) {
    return 'Issue · #$id';
  }

  @override
  String get inventoryIssueColFolio => 'Folio';

  @override
  String get inventoryIssueColWarehouse => 'Warehouse';

  @override
  String get inventoryIssueColFacility => 'Facility';

  @override
  String get inventoryIssueColStatus => 'Status';

  @override
  String get inventoryIssueColCreator => 'Created by';

  @override
  String get inventoryIssueColDate => 'Date';

  @override
  String get inventoryIssueFacetStatus => 'Status';

  @override
  String get inventoryIssueFacetWarehouse => 'Warehouse';

  @override
  String get inventoryIssueFacetAll => 'All';

  @override
  String get inventoryIssueEmpty => 'There are no warehouse issues';

  @override
  String get inventoryIssueFilteredEmpty => 'No issue matches the filters.';

  @override
  String get inventoryIssueFactStatus => 'Status';

  @override
  String get inventoryIssueFactFolio => 'Folio';

  @override
  String get inventoryIssueFactWarehouse => 'Warehouse';

  @override
  String get inventoryIssueFactFacility => 'Facility';

  @override
  String inventoryIssueFactSupplierReturn(String id) {
    return 'Supplier return #$id';
  }

  @override
  String get inventoryIssueFactComment => 'Reason / notes';

  @override
  String get inventoryIssueFactCreatedBy => 'Created by';

  @override
  String get inventoryIssueFactModifiedBy => 'Modified by';

  @override
  String get inventoryIssueLinesTitle => 'Lines';

  @override
  String get inventoryIssueLineColCode => 'Code';

  @override
  String get inventoryIssueLineColProduct => 'Product';

  @override
  String get inventoryIssueLineColQuantity => 'Quantity';

  @override
  String get inventoryIssueLinesEmpty =>
      'Add the products that leave the warehouse.';

  @override
  String get inventoryIssueNewAction => 'New issue';

  @override
  String get inventoryIssueEditHeader => 'Edit header';

  @override
  String get inventoryIssueAddProduct => 'Add product';

  @override
  String get inventoryIssueConfirm => 'Confirm';

  @override
  String get inventoryIssueCancel => 'Cancel';

  @override
  String get inventoryIssueLineEditTooltip => 'Edit quantity';

  @override
  String get inventoryIssueLineRemoveTooltip => 'Remove line';

  @override
  String get inventoryIssueNewTitle => 'New issue';

  @override
  String get inventoryIssueNewSubmit => 'Create';

  @override
  String get inventoryIssueEditHeaderTitle => 'Edit header';

  @override
  String get inventoryIssueFieldWarehouse => 'Warehouse';

  @override
  String get inventoryIssueFieldComment => 'Reason / notes';

  @override
  String get inventoryIssueFieldCommentHint =>
      'e.g. shrinkage, damage, internal use';

  @override
  String get inventoryIssueFieldProduct => 'Product';

  @override
  String get inventoryIssueFieldQuantity => 'Quantity';

  @override
  String get inventoryIssueAddProductTitle => 'Add product';

  @override
  String get inventoryIssueAddProductSubmit => 'Add';

  @override
  String get inventoryIssueLineQuantityTitle => 'Line quantity';

  @override
  String inventoryIssueRemoveTitle(String product) {
    return 'Remove $product from the issue?';
  }

  @override
  String get inventoryIssueRemoveBody => 'The line is deleted from the draft.';

  @override
  String get inventoryIssueRemoveAction => 'Remove';

  @override
  String get inventoryIssueConfirmTitle => 'Confirm issue';

  @override
  String inventoryIssueConfirmBody(String warehouse) {
    return 'Confirming assigns a folio and takes the stock out of $warehouse. It can\'t be edited afterwards.';
  }

  @override
  String get inventoryIssueConfirmAction => 'Confirm';

  @override
  String get inventoryIssueCancelTitle => 'Cancel issue';

  @override
  String inventoryIssueCancelDraftBody(String warehouse) {
    return 'Cancelling the draft takes no stock out of $warehouse.';
  }

  @override
  String inventoryIssueCancelCompletedBody(String folio, String warehouse) {
    return 'Cancelling issue $folio puts back into $warehouse the stock it took out.';
  }

  @override
  String get inventoryIssueCancelAction => 'Cancel issue';

  @override
  String inventoryIssueRefusalProductWarehouse(String code, String warehouse) {
    return 'Product: $code · Warehouse: $warehouse';
  }

  @override
  String get inventoryIssueQuantityInvalid =>
      'Enter a quantity greater than 0.';

  @override
  String get inventoryIssueBackToList => 'Back to warehouse issues';

  @override
  String get inventoryIssueBack => 'Back';

  @override
  String get apiErrorInventoryReceiptWarehouseFixed =>
      'A purchase order\'s receipt can\'t move to another warehouse.';

  @override
  String get apiErrorInventoryReceiptComplementaryNoPurchaseOrder =>
      'The receipt isn\'t linked to a purchase order.';

  @override
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderCancelled =>
      'The purchase order is cancelled.';

  @override
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderNotCompleted =>
      'The purchase order isn\'t completed yet.';

  @override
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderFullyReceived =>
      'The purchase order was already fully received in this warehouse.';

  @override
  String get apiErrorInventoryReceiptComplementaryUnavailable =>
      'No complementary receipt can be created for this receipt.';

  @override
  String apiErrorInventoryDocumentInsufficientStock(
    String requested,
    String available,
  ) {
    return 'Not enough stock: $requested required, $available available.';
  }

  @override
  String apiErrorInventoryDocumentNoLines(String gender, String resource) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'The $resource has no lines.',
      'other': 'The $resource has no lines.',
    });
    return '$_temp0';
  }

  @override
  String apiErrorInventoryDocumentLineWithoutQuantity(String product) {
    return 'Line $product has no quantity.';
  }

  @override
  String apiErrorInventoryDocumentAlreadyCancelled(
    String gender,
    String resource,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'The $resource is already cancelled.',
      'other': 'The $resource is already cancelled.',
    });
    return '$_temp0';
  }

  @override
  String apiErrorProductNotStockable(String product) {
    return 'Product $product isn\'t stockable.';
  }

  @override
  String get apiErrorFacilityNoInTransitLocation =>
      'The facility has no in-transit location configured.';

  @override
  String get apiErrorStatusFilterUnsupported =>
      'The status filter isn\'t valid.';

  @override
  String get apiErrorInventoryTransferSameWarehouse =>
      'The source and destination warehouses must be different.';

  @override
  String get apiErrorInventoryTransferNotInTransit =>
      'The transfer isn\'t in transit.';

  @override
  String apiErrorInventoryTransferOverReceived(
    String product_code,
    String received,
    String outstanding,
  ) {
    return '$product_code: trying to receive $received but only $outstanding are outstanding.';
  }

  @override
  String get apiErrorInventoryTransferLineRepeated =>
      'A line is being received more than once.';

  @override
  String get apiErrorSalesOrderNotConfirmed =>
      'The order isn\'t confirmed or is cancelled.';

  @override
  String get apiValidationInventoryTransferDuplicateLine =>
      'A line is being received more than once.';

  @override
  String get navInventoryTransfers => 'Transfers';

  @override
  String inventoryTransferTitle(String folio) {
    return 'Transfer $folio';
  }

  @override
  String inventoryTransferTitleDraft(String id) {
    return 'Transfer · Draft #$id';
  }

  @override
  String inventoryTransferTitleUnnumbered(String id) {
    return 'Transfer · #$id';
  }

  @override
  String get inventoryTransferStatusDraft => 'Draft';

  @override
  String get inventoryTransferStatusInTransit => 'In transit';

  @override
  String get inventoryTransferStatusReceived => 'Received';

  @override
  String get inventoryTransferStatusCancelled => 'Cancelled';

  @override
  String get inventoryTransferColFolio => 'Folio';

  @override
  String get inventoryTransferColSource => 'Source';

  @override
  String get inventoryTransferColDestination => 'Destination';

  @override
  String get inventoryTransferColFacility => 'Facility';

  @override
  String get inventoryTransferColStatus => 'Status';

  @override
  String get inventoryTransferColCreator => 'Created by';

  @override
  String get inventoryTransferColDate => 'Date';

  @override
  String get inventoryTransferFacetStatus => 'Status';

  @override
  String get inventoryTransferFacetWarehouse =>
      'Warehouse (source or destination)';

  @override
  String get inventoryTransferFacetAll => 'All';

  @override
  String get inventoryTransferEmpty => 'There are no transfers';

  @override
  String get inventoryTransferFilteredEmpty =>
      'No transfer matches the filters.';

  @override
  String get inventoryTransferInTransitAction => 'In transit';

  @override
  String get inventoryTransferNewAction => 'New transfer';

  @override
  String get inventoryTransferFactStatus => 'Status';

  @override
  String get inventoryTransferFactFolio => 'Folio';

  @override
  String get inventoryTransferFactSource => 'Source';

  @override
  String get inventoryTransferFactDestination => 'Destination';

  @override
  String get inventoryTransferFactFacility => 'Facility';

  @override
  String get inventoryTransferFactNotes => 'Notes';

  @override
  String get inventoryTransferFactCreatedBy => 'Created by';

  @override
  String get inventoryTransferFactModifiedBy => 'Modified by';

  @override
  String get inventoryTransferLinesTitle => 'Lines';

  @override
  String get inventoryTransferLineColCode => 'Code';

  @override
  String get inventoryTransferLineColProduct => 'Product';

  @override
  String get inventoryTransferLineColQuantity => 'Quantity';

  @override
  String get inventoryTransferLineColSent => 'Sent';

  @override
  String get inventoryTransferLineColReceived => 'Received';

  @override
  String get inventoryTransferLineColOutstanding => 'Outstanding';

  @override
  String get inventoryTransferLinesEmpty =>
      'Add the products to be transferred.';

  @override
  String get inventoryDocumentNoLines => 'No lines.';

  @override
  String get inventoryTransferEditHeader => 'Edit header';

  @override
  String get inventoryTransferAddProduct => 'Add product';

  @override
  String get inventoryTransferAddFromOrder => 'Add from order';

  @override
  String get inventoryTransferDispatch => 'Dispatch';

  @override
  String get inventoryTransferReceive => 'Receive';

  @override
  String get inventoryTransferClose => 'Close outstanding';

  @override
  String get inventoryTransferCancel => 'Cancel';

  @override
  String get inventoryTransferLineEditTooltip => 'Edit quantity';

  @override
  String get inventoryTransferLineRemoveTooltip => 'Remove line';

  @override
  String get inventoryTransferNewTitle => 'New transfer';

  @override
  String get inventoryTransferNewSubmit => 'Create';

  @override
  String get inventoryTransferEditHeaderTitle => 'Edit header';

  @override
  String get inventoryTransferFieldSource => 'Source';

  @override
  String get inventoryTransferFieldDestination => 'Destination';

  @override
  String get inventoryTransferFieldNotes => 'Notes';

  @override
  String get inventoryTransferFieldProduct => 'Product';

  @override
  String get inventoryTransferFieldQuantity => 'Quantity';

  @override
  String get inventoryTransferAddProductTitle => 'Add product';

  @override
  String get inventoryTransferAddProductSubmit => 'Add';

  @override
  String get inventoryTransferLineQuantityTitle => 'Line quantity';

  @override
  String get inventoryTransferQuantityInvalid =>
      'Enter a quantity greater than 0.';

  @override
  String inventoryTransferRemoveTitle(String product) {
    return 'Remove $product from the transfer?';
  }

  @override
  String get inventoryTransferRemoveBody =>
      'The line is deleted from the draft.';

  @override
  String get inventoryTransferRemoveAction => 'Remove';

  @override
  String get inventoryTransferDispatchTitle => 'Dispatch transfer';

  @override
  String inventoryTransferDispatchBody(String source, String destination) {
    return 'Dispatching assigns a folio and takes the stock out of $source. It stays in transit until $destination receives it. It can\'t be edited afterwards.';
  }

  @override
  String get inventoryTransferDispatchAction => 'Dispatch';

  @override
  String get inventoryTransferCloseTitle => 'Close outstanding';

  @override
  String inventoryTransferCloseBody(int count, String source) {
    return 'What is outstanding ($count lines) goes back to $source and the transfer becomes Received. If it was lost, record it afterwards with a warehouse issue.';
  }

  @override
  String get inventoryTransferCloseAction => 'Close outstanding';

  @override
  String get inventoryTransferCancelTitle => 'Cancel transfer';

  @override
  String get inventoryTransferCancelDraftBody =>
      'Cancelling the draft moves no stock.';

  @override
  String inventoryTransferCancelDispatchedBody(String folio, String source) {
    return 'Cancelling transfer $folio puts back into $source what is in transit.';
  }

  @override
  String inventoryTransferCancelDispatchedReceivedBody(
    String folio,
    String source,
    String destination,
  ) {
    return 'Cancelling transfer $folio puts back into $source what is in transit and what $destination already received.';
  }

  @override
  String get inventoryTransferCancelAction => 'Cancel transfer';

  @override
  String get inventoryTransferBack => 'Back';

  @override
  String inventoryTransferRefusalProductWarehouse(
    String code,
    String warehouse,
  ) {
    return 'Product: $code · Warehouse: $warehouse';
  }

  @override
  String get inventoryTransferBackToList => 'Back to transfers';

  @override
  String inventoryTransferReceiveTitle(String folio) {
    return 'Receive transfer $folio';
  }

  @override
  String get inventoryTransferReceiveHint =>
      'Leave 0 for what didn\'t arrive. What is outstanding can be received later.';

  @override
  String get inventoryTransferReceiveColReceive => 'Receive';

  @override
  String inventoryTransferReceiveMax(String outstanding) {
    return 'Maximum $outstanding';
  }

  @override
  String get inventoryTransferReceiveSubmit => 'Receive';

  @override
  String get inventoryTransferReceiveInvalid =>
      'Enter a quantity of 0 or more.';

  @override
  String get inventoryTransferFromOrderTitle => 'Add from order';

  @override
  String get inventoryTransferFromOrderField => 'Order';

  @override
  String inventoryTransferFromOrderOption(
    String folio,
    String customer,
    String date,
  ) {
    return '$folio · $customer · $date';
  }

  @override
  String get inventoryTransferFromOrderSubmit => 'Add';

  @override
  String inventoryTransferFromOrderAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count products to the transfer.',
      one: 'Added 1 product to the transfer.',
    );
    return '$_temp0 Products already on it were left unchanged.';
  }

  @override
  String get inventoryTransferFromOrderNone =>
      'The order\'s products were already on the transfer.';

  @override
  String get inventoryTransferInTransitTitle => 'In transit';

  @override
  String inventoryTransferInTransitTitleFacility(String facility) {
    return 'In transit · $facility';
  }

  @override
  String get inventoryTransferInTransitFacilityField => 'Facility';

  @override
  String get inventoryTransferInTransitMyFacility => 'My facility';

  @override
  String get inventoryTransferInTransitSelectFacility => 'Select a facility.';

  @override
  String get inventoryTransferInTransitByProduct => 'By product';

  @override
  String get inventoryTransferInTransitByTransfer => 'By transfer';

  @override
  String get inventoryTransferInTransitEmpty => 'There is no stock in transit.';

  @override
  String get apiErrorInventoryCountBatchInvalid =>
      'Some products in the list cannot be recorded. Check the marked rows.';

  @override
  String get apiErrorInventoryCountConfirmedCannotCancel =>
      'A confirmed count cannot be cancelled. Correct it with a new count.';

  @override
  String get apiErrorInventoryCountLineProductUnknown =>
      'The product does not exist.';

  @override
  String get apiErrorInventoryCountLineNotStockable =>
      'The product is not stockable.';

  @override
  String get apiErrorInventoryCountLineRepeated =>
      'The product is repeated in the list.';

  @override
  String get apiErrorInventoryCountLineProductReference =>
      'Name the product by its id or by its code, not both.';

  @override
  String apiResourceInventoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'counts',
      one: 'count',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderInventoryCount => 'masculine';

  @override
  String get navInventoryCounts => 'Physical counts';

  @override
  String get inventoryCountStatusDraft => 'Draft';

  @override
  String get inventoryCountStatusCompleted => 'Confirmed';

  @override
  String get inventoryCountStatusCancelled => 'Cancelled';

  @override
  String get inventoryCountColFolio => 'Folio';

  @override
  String get inventoryCountColWarehouse => 'Warehouse';

  @override
  String get inventoryCountColFacility => 'Facility';

  @override
  String get inventoryCountColStatus => 'Status';

  @override
  String get inventoryCountColCreatedBy => 'Created by';

  @override
  String get inventoryCountColDate => 'Date';

  @override
  String get inventoryCountFilterStatus => 'Status';

  @override
  String get inventoryCountFilterWarehouse => 'Warehouse';

  @override
  String get inventoryCountFilterAll => 'All';

  @override
  String get inventoryCountListEmpty => 'There are no physical counts';

  @override
  String inventoryCountDraftFolio(String id) {
    return 'Draft #$id';
  }

  @override
  String inventoryCountTitleDraft(String id) {
    return 'Count · Draft #$id';
  }

  @override
  String inventoryCountTitleUnnumbered(String id) {
    return 'Count · #$id';
  }

  @override
  String inventoryCountTitle(String folio) {
    return 'Count $folio';
  }

  @override
  String get inventoryCountFactComment => 'Comment';

  @override
  String get inventoryCountFactLines => 'Lines';

  @override
  String get inventoryCountLineColCode => 'Code';

  @override
  String get inventoryCountLineColProduct => 'Product';

  @override
  String get inventoryCountLineColCounted => 'Counted';

  @override
  String get inventoryCountLineColExpected => 'Expected';

  @override
  String get inventoryCountLineColDifference => 'Difference';

  @override
  String get inventoryCountLinesSearchHint => 'Search by code or name';

  @override
  String get inventoryCountDraftEmpty =>
      'Record what you counted. Expected stock is shown on confirm.';

  @override
  String get inventoryCountQuickEntryTitle => 'Quick entry';

  @override
  String get inventoryCountQuickEntryCode => 'Code';

  @override
  String get inventoryCountQuickEntryQuantity => 'Quantity';

  @override
  String get inventoryCountQuickEntrySubmit => 'Record';

  @override
  String inventoryCountQuickEntryFeedback(
    String code,
    String name,
    String newQty,
  ) {
    return '$code $name: $newQty';
  }

  @override
  String inventoryCountQuickEntryFeedbackReplaced(
    String code,
    String name,
    String oldQty,
    String newQty,
  ) {
    return '$code $name: $oldQty → $newQty (replaced)';
  }

  @override
  String get inventoryCountActionNew => 'New count';

  @override
  String get inventoryCountActionEditHeader => 'Edit header';

  @override
  String get inventoryCountActionPaste => 'Paste list';

  @override
  String get inventoryCountActionAddProduct => 'Add product';

  @override
  String get inventoryCountActionConfirm => 'Confirm';

  @override
  String get inventoryCountActionCancel => 'Cancel';

  @override
  String get inventoryCountDialogNewTitle => 'New count';

  @override
  String get inventoryCountDialogEditTitle => 'Edit header';

  @override
  String get inventoryCountDialogAddTitle => 'Add product';

  @override
  String get inventoryCountDialogQuantityTitle => 'Counted quantity';

  @override
  String get inventoryCountDialogRemoveTitle => 'Remove line';

  @override
  String inventoryCountDialogRemoveBody(String name) {
    return 'Remove $name from the count?';
  }

  @override
  String get inventoryCountDialogPasteTitle => 'Paste list';

  @override
  String get inventoryCountDialogConfirmTitle => 'Confirm count';

  @override
  String get inventoryCountDialogCancelTitle => 'Cancel draft';

  @override
  String get inventoryCountFieldWarehouse => 'Warehouse';

  @override
  String get inventoryCountFieldComment => 'Comment';

  @override
  String get inventoryCountFieldProduct => 'Product';

  @override
  String get inventoryCountFieldCounted => 'Counted';

  @override
  String get inventoryCountDialogCreate => 'Create';

  @override
  String get inventoryCountDialogSave => 'Save';

  @override
  String get inventoryCountDialogRecord => 'Record';

  @override
  String get inventoryCountDialogBack => 'Back';

  @override
  String get inventoryCountDialogClose => 'Close';

  @override
  String get inventoryCountDialogCancelDraft => 'Cancel draft';

  @override
  String inventoryCountReplaceNote(String qty) {
    return 'Already counted: $qty. It will be replaced.';
  }

  @override
  String inventoryCountConfirmBody(String warehouse) {
    return 'On confirm, the stock of $warehouse is set to the counted quantities and a folio is assigned. A confirmed count cannot be cancelled: correct it with a new count.';
  }

  @override
  String get inventoryCountConfirmIncludeUncounted =>
      'Count as 0 the products with stock that are not in this count';

  @override
  String inventoryCountCancelBody(String id) {
    return 'Cancel draft #$id. No stock is changed.';
  }

  @override
  String get inventoryCountPasteInstructions =>
      'Paste two columns from your spreadsheet: code and quantity.';

  @override
  String inventoryCountPasteSummary(String n, String m) {
    return '$n rows read · $m with problems';
  }

  @override
  String inventoryCountPasteProblemRow(int row, String reason) {
    return 'Row $row: $reason';
  }

  @override
  String get inventoryCountPasteProblemFieldCount =>
      'separate the code and the quantity';

  @override
  String get inventoryCountPasteProblemMissingCode => 'the code is missing';

  @override
  String get inventoryCountPasteProblemNotANumber =>
      'the quantity is not a number';

  @override
  String get inventoryCountPasteProblemNegative => 'the quantity is negative';

  @override
  String get inventoryCountPasteProblemTooManyDecimals =>
      'the quantity has more than 4 decimals';

  @override
  String get inventoryCountPasteProblemRepeatedCode => 'the code is repeated';

  @override
  String get inventoryCountPasteSend => 'Send';

  @override
  String get inventoryCountPasteSending => 'Sending…';

  @override
  String inventoryCountPasteProgress(String sent, String total) {
    return '$sent of $total';
  }

  @override
  String inventoryCountPasteBatch(int k, int n) {
    return 'Batch $k of $n';
  }

  @override
  String inventoryCountPasteStopped(String applied, String total) {
    return 'Sending stopped. $applied of $total rows were applied.';
  }

  @override
  String inventoryCountPasteRejectedHeading(int k) {
    return 'Codes rejected in batch $k:';
  }

  @override
  String inventoryCountPasteRejectedLine(String code, String reason, int row) {
    return '$code  $reason (row $row)';
  }

  @override
  String get inventoryCountPasteSafeNote =>
      'Fix your list and paste it again: quantities are replaced, not added.';

  @override
  String get inventoryCountWarningsTitle => 'Count confirmed with warnings';

  @override
  String get inventoryCountWarningsNegativeHeading =>
      'Counted below what is reserved:';

  @override
  String get inventoryCountWarningsCorrectedHeading =>
      'Also corrected by another count of this warehouse:';

  @override
  String inventoryCountWarningsNegativeLine(
    String code,
    String counted,
    String reserved,
    String available,
  ) {
    return '$code  counted $counted · reserved $reserved · available $available';
  }

  @override
  String inventoryCountWarningsCorrectedLine(String code, String serial) {
    return '$code  count $serial';
  }

  @override
  String get inventoryCountWarningsDismiss => 'Dismiss warnings';

  @override
  String get inventoryCountQuantityInvalid =>
      'Enter a quantity of 0 or more, with up to 4 decimals.';

  @override
  String get inventoryCountLineEditTooltip => 'Edit quantity';

  @override
  String get inventoryCountLineRemoveTooltip => 'Remove line';

  @override
  String get inventoryCountRemoveAction => 'Remove';

  @override
  String get inventoryCountBackToList => 'Back to physical counts';

  @override
  String get inventoryCountFactModifiedBy => 'Modified by';

  @override
  String get apiErrorKardexRangeReversed =>
      'The end date cannot be before the start date.';

  @override
  String apiErrorKardexRangeTooLong(String maxDays) {
    return 'The range cannot exceed $maxDays days.';
  }

  @override
  String get navInventoryStock => 'Stock';

  @override
  String get navInventoryKardex => 'Kardex';

  @override
  String get inventoryStockColumnCode => 'Code';

  @override
  String get inventoryStockColumnProduct => 'Product';

  @override
  String get inventoryStockColumnOnHand => 'On hand';

  @override
  String get inventoryStockColumnReserved => 'Reserved';

  @override
  String get inventoryStockColumnAvailable => 'Available';

  @override
  String get inventoryStockColumnIncoming => 'Incoming';

  @override
  String get inventoryStockFilterWarehouse => 'Warehouse';

  @override
  String get inventoryStockFilterIncludeZero => 'Show out of stock';

  @override
  String get inventoryStockSelectionWarehouse => 'Warehouse';

  @override
  String get inventoryStockPickWarehousePrompt =>
      'Choose a warehouse to see its stock.';

  @override
  String get inventoryStockPickWarehouseButton => 'Choose warehouse';

  @override
  String get inventoryStockEmpty => 'This warehouse has no stock.';

  @override
  String get inventoryStockFilteredEmpty => 'No product matches the search.';

  @override
  String get inventoryStockSearchLabel => 'Search by code or name';

  @override
  String inventoryStockProductTitle(String code, String name) {
    return 'Stock · $code $name';
  }

  @override
  String get inventoryStockColumnWarehouse => 'Warehouse';

  @override
  String get inventoryStockColumnFacility => 'Facility';

  @override
  String get inventoryStockTotalOnHand => 'On hand';

  @override
  String get inventoryStockTotalReserved => 'Reserved';

  @override
  String get inventoryStockTotalAvailable => 'Available';

  @override
  String get inventoryStockTotalIncoming => 'Incoming';

  @override
  String get inventoryStockViewKardex => 'View kardex';

  @override
  String get inventoryStockInTransitHeading => 'In transit';

  @override
  String get inventoryStockProductEmpty =>
      'This product has no stock in any warehouse.';

  @override
  String get inventoryKardexFilterProduct => 'Product';

  @override
  String get inventoryKardexFilterWarehouse => 'Warehouse';

  @override
  String get inventoryKardexFilterRange => 'Range';

  @override
  String get inventoryKardexSelectionProduct => 'Product';

  @override
  String get inventoryKardexSelectionWarehouse => 'Warehouse';

  @override
  String get inventoryKardexSelectionRange => 'Range';

  @override
  String get inventoryKardexSummaryOpening => 'Opening balance';

  @override
  String get inventoryKardexSummaryIn => 'Inflows';

  @override
  String get inventoryKardexSummaryOut => 'Outflows';

  @override
  String get inventoryKardexSummaryClosing => 'Closing balance';

  @override
  String get inventoryKardexColumnDate => 'Date';

  @override
  String get inventoryKardexColumnSource => 'Source';

  @override
  String get inventoryKardexColumnDocument => 'Document';

  @override
  String get inventoryKardexColumnIn => 'In';

  @override
  String get inventoryKardexColumnOut => 'Out';

  @override
  String get inventoryKardexColumnBalance => 'Balance';

  @override
  String get inventoryKardexIncompletePrompt =>
      'Choose a product and a warehouse to see its kardex.';

  @override
  String get inventoryKardexIncompleteButton => 'Choose';

  @override
  String get inventoryStockKpiNotSearched =>
      'Not calculated for a text search.';

  @override
  String get inventoryStockKpiTurnoverNoYear =>
      'Needs a year of history before this day.';

  @override
  String get inventoryKardexNoPickersMessage =>
      'To choose a product and a warehouse you need permission to view Products and Warehouses. Ask your administrator for it.';

  @override
  String get inventoryKardexNoProductsMessage =>
      'To choose a product you need permission to view Products. Ask your administrator for it.';

  @override
  String get inventoryKardexNoWarehousesMessage =>
      'To choose a warehouse you need permission to view Warehouses. Ask your administrator for it.';

  @override
  String get inventoryKardexRangeReversed =>
      'The end date cannot be before the start date.';

  @override
  String inventoryKardexRangeTooLong(String max) {
    return 'The range cannot exceed $max days.';
  }

  @override
  String get inventoryKardexEmpty => 'No movements in this range.';

  @override
  String get inventoryKardexSourceSalesOrder => 'Order';

  @override
  String get inventoryKardexSourceSalesReturn => 'Return';

  @override
  String get inventoryKardexSourceWarehouseIssue => 'Warehouse issue';

  @override
  String get inventoryKardexSourceWarehouseReceipt => 'Warehouse receipt';

  @override
  String get inventoryKardexSourceTransfer => 'Transfer';

  @override
  String get inventoryKardexSourcePurchaseOrder => 'Purchase order';

  @override
  String get inventoryKardexSourceLegacyAdjustment =>
      'Adjustment (legacy system)';

  @override
  String get inventoryKardexSourceDeliveryItinerary => 'Delivery itinerary';

  @override
  String get inventoryKardexSourceCount => 'Physical count';

  @override
  String get inventoryKardexSourceCounterDelivery => 'Counter delivery';

  @override
  String get inventoryKardexSourceFallback => 'Movement';

  @override
  String get catalogViewStockButton => 'View stock';

  @override
  String get fiscalDocumentStatusStamping => 'Stamping';

  @override
  String get fiscalDocumentStatusCancellationPending => 'Cancellation pending';

  @override
  String get fiscalDocumentBannerSealedStampOrReopen =>
      'Sealed, no fiscal validity yet. Stamp it to give it fiscal validity, or reopen it if it needs correcting (it keeps its folio).';

  @override
  String get fiscalDocumentBannerSealedStamp =>
      'Sealed, no fiscal validity yet. Stamp it to give it fiscal validity.';

  @override
  String fiscalDocumentBannerStamping(String since) {
    return 'Stamping since $since. The PAC has not confirmed the result yet; the system checks every 10 minutes, or you can check now.';
  }

  @override
  String fiscalDocumentBannerStampingNoRefresh(String since) {
    return 'Stamping since $since. The PAC has not confirmed the result yet; the system checks every 10 minutes.';
  }

  @override
  String fiscalDocumentBannerCancellationPending(String requested) {
    return 'Cancellation requested on $requested. SAT is waiting for the receiver to accept it; meanwhile the document remains valid.';
  }

  @override
  String get fiscalDocumentBannerCancellationPendingNoDate =>
      'Cancellation in process. SAT is waiting for the receiver to accept it; meanwhile the document remains valid.';

  @override
  String get fiscalDocumentFactSatCertificate => 'SAT certificate';

  @override
  String get fiscalDocumentFactProviderRfc => 'PAC';

  @override
  String get fiscalDocumentFactSubstitution => 'Replaced by';

  @override
  String get fiscalDocumentSimulatedBadge =>
      'Simulated stamp, no fiscal validity';

  @override
  String get fiscalDocumentStampAction => 'Stamp';

  @override
  String get fiscalDocumentCancelCfdiAction => 'Cancel with SAT';

  @override
  String get fiscalDocumentRefreshAction => 'Check status';

  @override
  String get fiscalDocumentCancelSubmit => 'Send cancellation';

  @override
  String get fiscalDocumentCancelBack => 'Back';

  @override
  String fiscalDocumentStampTitle(String kind, String folio) {
    return 'Stamp $kind $folio?';
  }

  @override
  String get fiscalDocumentStampBody =>
      'It will be sent to the PAC to be stamped with SAT. Once stamped it can no longer be reopened or edited; it can only be cancelled.';

  @override
  String fiscalDocumentStamped(String folio) {
    return '$folio stamped.';
  }

  @override
  String fiscalDocumentStampedSimulated(String folio) {
    return '$folio stamped (simulated).';
  }

  @override
  String fiscalDocumentCancelTitle(String folio) {
    return 'Cancel $folio with SAT';
  }

  @override
  String get fiscalDocumentCancelReasonLabel => 'Reason';

  @override
  String get fiscalDocumentCancelReason01 =>
      'Document issued with errors, with relation';

  @override
  String get fiscalDocumentCancelReason02 =>
      'Document issued with errors, without relation';

  @override
  String get fiscalDocumentCancelReason03 =>
      'The operation was not carried out';

  @override
  String get fiscalDocumentCancelReason04 =>
      'Nominative operation related to a global invoice';

  @override
  String get fiscalDocumentCancelSubstituteLabel => 'Replacement document';

  @override
  String get fiscalDocumentCancelSubstituteHint =>
      'It must be stamped and have the same issuer and recipient.';

  @override
  String get fiscalDocumentCancelSubstituteChange => 'Change';

  @override
  String get fiscalDocumentCancelNoCandidates =>
      'There are no stamped documents for this recipient that could replace it. Cancel with reason 02 and issue the new document afterwards, relating it to the cancelled one (04).';

  @override
  String get fiscalDocumentCancelNote =>
      'The request is sent to SAT and cannot be undone from here. If SAT needs the receiver to accept, it will stay pending.';

  @override
  String fiscalDocumentCancelSent(String state) {
    return 'Cancellation sent: $state.';
  }

  @override
  String fiscalDocumentRefreshMoved(String folio, String state) {
    return '$folio: $state.';
  }

  @override
  String get fiscalDocumentStillInProcess =>
      'Still in process. Check again in a few minutes.';

  @override
  String get fiscalDocumentCancellationStillPending =>
      'The cancellation is still in process. SAT and the receiver can take up to 72 hours to settle it; the document stays valid meanwhile.';

  @override
  String get fiscalDocumentCancellationsTitle => 'Cancellations';

  @override
  String get fiscalDocumentCancellationOutcomeRequested => 'Requested';

  @override
  String get fiscalDocumentCancellationOutcomePending => 'Pending';

  @override
  String get fiscalDocumentCancellationOutcomeAccepted => 'Accepted';

  @override
  String get fiscalDocumentCancellationOutcomeExpired => 'Expired';

  @override
  String get fiscalDocumentCancellationOutcomeRejected => 'Rejected';

  @override
  String get fiscalDocumentCancellationOutcomeNotCancellable =>
      'Not cancellable';

  @override
  String get fiscalDocumentCancellationOutcomeFailed => 'Failed';

  @override
  String fiscalDocumentCancellationOutcomeUnknown(String value) {
    return 'Unknown ($value)';
  }

  @override
  String fiscalDocumentCancellationRequestedBy(String who, String when) {
    return 'Requested by $who · $when';
  }

  @override
  String fiscalDocumentCancellationAnswered(String when) {
    return 'Answered $when';
  }

  @override
  String fiscalDocumentCancellationResolved(String when) {
    return 'Resolved $when';
  }

  @override
  String fiscalDocumentCancellationPac(String detail) {
    return 'PAC $detail';
  }

  @override
  String get fiscalDocumentStampIssueDateHint =>
      'Reopen it, change the issue date (or leave it empty) and confirm it again.';

  @override
  String get apiErrorFiscalDocumentCancellationOpen =>
      'A cancellation is already in process for this document. Check its status.';

  @override
  String apiErrorFiscalDocumentHasLiveDocuments(String documents) {
    return 'It can\'t be cancelled: cancel the documents that depend on it first: $documents.';
  }

  @override
  String get apiErrorFiscalDocumentNotCancellable =>
      'SAT says this document cannot be cancelled.';

  @override
  String get apiErrorFiscalDocumentNothingToRefresh =>
      'Nothing is in process for this document: it has already been resolved.';

  @override
  String get apiErrorFiscalDocumentStamping =>
      'This document is being stamped. Check its status in a few minutes.';

  @override
  String get apiErrorFiscalDocumentSubstitutionInvalid =>
      'The replacement document is not valid: it must be stamped, live, and have the same issuer and recipient.';

  @override
  String get apiErrorFiscalDocumentSubstitutionRequired =>
      'Reason 01 requires the document that replaces the cancelled one.';

  @override
  String apiErrorFiscalDocumentUnknownCancellationReason(String reason) {
    return 'The cancellation reason \"$reason\" is not valid.';
  }

  @override
  String get apiErrorPacNotConfigured =>
      'This system has no PAC configured, so documents can\'t be stamped or cancelled.';

  @override
  String apiErrorPacRejected(String code, String message) {
    return 'The PAC rejected the request: $code · \"$message\".';
  }

  @override
  String get apiErrorPacTimeout =>
      'The PAC did not answer in time. The document is left in process; check its status.';

  @override
  String get apiErrorPacUnavailable =>
      'The PAC could not be reached. Nothing changed; try again.';

  @override
  String get fiscalDocumentIssueCreditNoteAction => 'Issue credit note';

  @override
  String get fiscalDocumentIssueCreditNoteTitle => 'Issue a credit note?';

  @override
  String fiscalDocumentIssueCreditNoteBody(String folio, String recipient) {
    return 'A draft credit note will be created for invoice $folio ($recipient), related with type 01. It takes the invoice\'s customer, recipient, payment form and CFDI use.';
  }

  @override
  String get fiscalDocumentIssueCreditNoteCreate => 'Create';

  @override
  String get fiscalDocumentCopyInvoiceLinesAction => 'Add from invoice';

  @override
  String fiscalDocumentCopyInvoiceLinesTitle(String folio) {
    return 'Lines of invoice $folio';
  }

  @override
  String get fiscalDocumentCopyInvoiceLinesIntro =>
      'Check the lines you are crediting and adjust the quantity; it cannot exceed the invoiced one.';

  @override
  String fiscalDocumentCopyInvoiceLinesSubmit(int count) {
    return 'Add ($count)';
  }

  @override
  String get fiscalDocumentCopyInvoiceLinesEmpty => 'The invoice has no lines.';

  @override
  String fiscalDocumentCopyInvoiceLineMax(String max) {
    return 'Maximum $max (the invoiced quantity)';
  }

  @override
  String get fiscalDocumentCopyInvoiceLineQtyPositive =>
      'Must be greater than 0';

  @override
  String get fiscalDocumentCopyInvoiceLineAdded => 'Added';

  @override
  String fiscalDocumentCopyInvoiceLineFailed(String code, String message) {
    return 'Line $code: $message';
  }

  @override
  String fiscalDocumentCopyInvoiceLinesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines added',
      one: '1 line added',
    );
    return '$_temp0';
  }

  @override
  String get fiscalDocumentInvoiceQuantity => 'Invoiced qty';

  @override
  String get fiscalDocumentBannerCreditNoteForm =>
      'The payment form is 99 (To be defined). Choose the real payment form in the header before confirming.';

  @override
  String get fiscalDocumentHeaderTermsFixedPue => 'PUE (fixed on credit notes)';

  @override
  String fiscalDocumentCreditExceedsInvoice(String folio, String remaining) {
    return 'The credit note exceeds what is left of invoice $folio: $remaining.';
  }

  @override
  String get apiErrorFiscalDocumentInvoiceNotCreditable =>
      'This invoice no longer accepts credit notes: it must be stamped, valid and without a cancellation in progress.';

  @override
  String apiErrorFiscalDocumentCreditExceedsInvoice(String remaining) {
    return 'The credit note exceeds what is left to credit on the invoice: $remaining.';
  }

  @override
  String apiErrorFiscalDocumentCreditQuantityExceedsLine(String max) {
    return 'The quantity exceeds the invoice\'s: maximum $max.';
  }

  @override
  String get apiErrorFiscalDocumentPaymentFormRequired =>
      'Choose the real payment form; 99 (To be defined) is not accepted on this document.';

  @override
  String get paymentIssueReceiptAction => 'Issue payment receipt';

  @override
  String get fiscalDocumentNewReceiptAction => 'New payment receipt';

  @override
  String get fiscalDocumentNewReceiptTitle => 'New payment receipt';

  @override
  String get fiscalDocumentIssueReceiptTitle => 'Issue payment receipt';

  @override
  String get fiscalDocumentNewReceiptHint =>
      'Enter the payment and the invoices it settles in the draft.';

  @override
  String get fiscalDocumentIssueReceiptHint =>
      'A draft will be created with the payment\'s date, amount, payment form and reference, and the PPD invoices of its orders.';

  @override
  String fiscalDocumentIssueReceiptPaymentSummary(
    int id,
    String customer,
    String amount,
    String date,
  ) {
    return 'Payment #$id · $customer · $amount · $date';
  }

  @override
  String get fiscalDocumentReceiptOpenExisting => 'Open receipt';

  @override
  String get fiscalDocumentReceiptPaymentSection => 'Payment';

  @override
  String get fiscalDocumentReceiptPaymentDate => 'Payment date';

  @override
  String get fiscalDocumentReceiptPaymentAmount => 'Payment amount';

  @override
  String get fiscalDocumentReceiptPaymentForm => 'Payment form';

  @override
  String get fiscalDocumentReceiptOperationNumber => 'Operation no.';

  @override
  String get fiscalDocumentReceiptOrderingBank => 'Ordering bank';

  @override
  String get fiscalDocumentReceiptSourcePayment => 'Source payment';

  @override
  String fiscalDocumentReceiptSourcePaymentValue(int id) {
    return 'Payment #$id';
  }

  @override
  String get fiscalDocumentPaidInvoicesSection => 'Paid invoices';

  @override
  String get fiscalDocumentPaidInvoicesEmpty => 'No invoices.';

  @override
  String get fiscalDocumentPaidInvoicesColumnInvoice => 'Invoice';

  @override
  String get fiscalDocumentPaidInvoicesColumnUuid => 'UUID';

  @override
  String get fiscalDocumentPaidInvoicesColumnInstallment => 'Installment';

  @override
  String get fiscalDocumentPaidInvoicesColumnPreviousBalance =>
      'Previous balance';

  @override
  String get fiscalDocumentPaidInvoicesColumnAmount => 'Amount paid';

  @override
  String get fiscalDocumentPaidInvoicesColumnRemaining => 'Remaining balance';

  @override
  String get fiscalDocumentAddPaidInvoiceAction => 'Add invoice';

  @override
  String get fiscalDocumentReceiptSummaryPayment => 'Payment amount';

  @override
  String get fiscalDocumentReceiptSummaryAssigned => 'Assigned';

  @override
  String get fiscalDocumentReceiptSummaryUnassigned => 'Unassigned';

  @override
  String get fiscalDocumentBannerReceiptNoProposal =>
      'No stamped PPD invoices were found for this payment\'s orders and this recipient. Add them with \"Add invoice\".';

  @override
  String get addPaidInvoiceTitle => 'Add invoice';

  @override
  String addPaidInvoiceIntro(String issuer, String recipient) {
    return 'Stamped invoices of $issuer for $recipient.';
  }

  @override
  String get addPaidInvoiceEmpty =>
      'There are no stamped invoices for this recipient.';

  @override
  String get addPaidInvoiceAmountLabel => 'Amount paid';

  @override
  String get addPaidInvoiceAmountHelper =>
      'Empty = the balance, up to what is left to assign';

  @override
  String get addPaidInvoiceSubmit => 'Add';

  @override
  String editPaidInvoiceTitle(String folio) {
    return 'Amount paid · $folio';
  }

  @override
  String editPaidInvoicePreviousBalance(String amount) {
    return 'Previous balance $amount';
  }

  @override
  String editPaidInvoiceAmountMax(String max) {
    return 'Maximum $max (the previous balance)';
  }

  @override
  String get editPaidInvoiceAmountPositive => 'Must be greater than 0';

  @override
  String get removePaidInvoiceTitle => 'Remove paid invoice';

  @override
  String removePaidInvoiceBody(String folio) {
    return 'Remove invoice $folio from this receipt?';
  }

  @override
  String get fiscalDocumentHeaderPaymentDate => 'Payment date';

  @override
  String get fiscalDocumentHeaderPaymentAmount => 'Payment amount';

  @override
  String get fiscalDocumentHeaderOperationNumber => 'Operation no.';

  @override
  String get fiscalDocumentHeaderOrderingBank => 'Ordering bank';

  @override
  String get fiscalDocumentHeaderOrderingBankHelper =>
      'Only if the ordering bank is foreign';

  @override
  String get fiscalDocumentHeaderReceiptFixed =>
      'CFDI usage CP01 · Currency MXN (fixed on payment receipts)';

  @override
  String get apiErrorFiscalDocumentInvoiceNotPayable =>
      'The invoice cannot be paid by this receipt: it must be PPD, stamped and live, with no cancellation in process, and of the same issuer and recipient.';

  @override
  String get apiErrorFiscalDocumentInvoiceAlreadyOnReceipt =>
      'The invoice is already on this receipt.';

  @override
  String apiErrorFiscalDocumentAmountExceedsBalance(String balance) {
    return 'The amount exceeds the invoice balance: $balance.';
  }

  @override
  String get apiErrorFiscalDocumentAmountsExceedPayment =>
      'The amounts paid exceed the payment amount.';

  @override
  String get apiErrorFiscalDocumentAmountsNotEqualPayment =>
      'The amounts paid must equal the payment amount.';

  @override
  String get apiErrorFiscalDocumentPaymentDateOutOfRange =>
      'The payment date must be between the invoices\' dates and today.';

  @override
  String get apiErrorFiscalDocumentPaymentAlreadyReceipted =>
      'This payment already has a payment receipt.';

  @override
  String get apiErrorFiscalDocumentPaymentOtherCustomer =>
      'The payment belongs to another customer.';

  @override
  String get apiErrorFiscalDocumentReceiptNeedsPaymentData =>
      'Enter the payment date and amount before confirming.';

  @override
  String get apiErrorFiscalDocumentReceiptPaysNoInvoice =>
      'Add at least one paid invoice before confirming.';

  @override
  String get fiscalDocumentPaidInvoiceEditTooltip => 'Edit amount';

  @override
  String get fiscalDocumentPaidInvoiceRemoveTooltip => 'Remove invoice';

  @override
  String get fiscalDocumentHeaderOperationNumberTooLong =>
      'The operation number can have up to 50 characters.';

  @override
  String get fiscalDocumentHeaderOrderingBankTooLong =>
      'The ordering bank can have up to 25 characters.';

  @override
  String get apiErrorItineraryNotOpen =>
      'The itinerary is no longer open and can\'t be changed.';

  @override
  String get apiErrorItineraryNotDeparted => 'The itinerary hasn\'t left yet.';

  @override
  String get apiErrorItineraryCancelled => 'The itinerary is cancelled.';

  @override
  String get apiErrorItineraryEmptyStops =>
      'Some stops have nothing loaded. Load or remove them before departing.';

  @override
  String apiErrorItineraryEmptyStopsListed(String stops) {
    return 'These stops have nothing loaded: $stops. Load or remove them before departing.';
  }

  @override
  String get apiErrorItineraryNothingCommitted =>
      'Nothing is loaded on this itinerary.';

  @override
  String get apiErrorItineraryLinesOvercommitted =>
      'These lines are loaded beyond what\'s left to deliver';

  @override
  String get apiErrorItineraryStopAlreadyResolved =>
      'This stop is already closed.';

  @override
  String get apiErrorItineraryStopLinesIncomplete =>
      'A line of the stop has no result.';

  @override
  String get apiErrorItineraryStopLinesMalformed =>
      'The lines\' results aren\'t valid.';

  @override
  String apiErrorItineraryStopDeliveredExceedsSent(
    String line,
    String sent,
    String delivered,
  ) {
    return 'Line $line: $sent were sent and $delivered are recorded as delivered.';
  }

  @override
  String apiErrorItineraryStopShortfallNeedsReason(String line) {
    return 'Line $line: give a reason for what wasn\'t delivered.';
  }

  @override
  String apiErrorVehicleOpenItineraryExists(String itinerary) {
    return 'This vehicle already has itinerary $itinerary open.';
  }

  @override
  String get apiErrorDeliveryOrderNotInPreparation =>
      'The delivery order is no longer in preparation; only orders in preparation can be loaded.';

  @override
  String get apiErrorDeliveryOrderPickupNotLoadable =>
      'A store-pickup order can\'t be loaded on an itinerary.';

  @override
  String get apiErrorDeliveryOrderLineNothingToLoad =>
      'This line has nothing left to load.';

  @override
  String apiErrorDeliveryOrderLineQuantityUnavailable(
    String requested,
    String available,
  ) {
    return 'You asked to load $requested, but only $available are available.';
  }

  @override
  String apiResourceDeliveryItineraryStop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stops',
      one: 'stop',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderDeliveryItineraryStop => 'feminine';

  @override
  String apiResourceDeliveryItineraryLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'itinerary lines',
      one: 'itinerary line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderDeliveryItineraryLine => 'feminine';

  @override
  String get navDeliveryItineraries => 'Itineraries';

  @override
  String itineraryTitle(int id) {
    return 'Itinerary $id';
  }

  @override
  String get itinerariesEmpty => 'There are no itineraries yet.';

  @override
  String get itineraryNotFoundBack => 'Back to Itineraries';

  @override
  String get itineraryActionUnknown =>
      'We can\'t tell whether it went through: the connection was lost. The itinerary was refreshed.';

  @override
  String get itineraryColumnNumber => 'No.';

  @override
  String get itineraryColumnDate => 'Date';

  @override
  String get itineraryColumnVehicle => 'Vehicle';

  @override
  String get itineraryColumnOperator => 'Operator';

  @override
  String get itineraryColumnWarehouse => 'Warehouse';

  @override
  String get itineraryColumnStatus => 'Status';

  @override
  String get itineraryColumnDeparture => 'Departure';

  @override
  String get itineraryColumnReturn => 'Return';

  @override
  String itineraryDeparted(String time) {
    return 'Departure $time';
  }

  @override
  String itineraryReturned(String time) {
    return 'Return $time';
  }

  @override
  String get itineraryStatusOpen => 'Open';

  @override
  String get itineraryStatusDeparted => 'On the road';

  @override
  String get itineraryStatusClosed => 'Closed';

  @override
  String get itineraryStatusCancelled => 'Cancelled';

  @override
  String get itineraryStopOutcomePending => 'Pending';

  @override
  String get itineraryStopOutcomeDelivered => 'Delivered';

  @override
  String get itineraryStopOutcomePartiallyDelivered => 'Partially delivered';

  @override
  String get itineraryStopOutcomeFailed => 'Failed';

  @override
  String get itineraryReasonCustomerRefused => 'Customer refused';

  @override
  String get itineraryReasonNobodyPresent => 'Nobody there';

  @override
  String get itineraryReasonWrongAddress => 'Wrong address';

  @override
  String get itineraryReasonDamagedGoods => 'Damaged goods';

  @override
  String get itineraryReasonOther => 'Other';

  @override
  String get itineraryFilterStatus => 'Status';

  @override
  String get itineraryFilterStatusAll => 'All';

  @override
  String get itineraryFilterDate => 'Date';

  @override
  String get itineraryFilterVehicle => 'Vehicle';

  @override
  String get itineraryFilterOperator => 'Operator';

  @override
  String get itineraryFilterWarehouse => 'Dispatch warehouse';

  @override
  String get itineraryFilterAny => 'Any';

  @override
  String get itineraryHeaderComment => 'Comment';

  @override
  String get itineraryEditHeader => 'Edit header';

  @override
  String get itineraryNoOperator => 'No operator';

  @override
  String get itineraryNoneAssigned => '—';

  @override
  String itineraryLicenseExpired(String operator, String date) {
    return '$operator\'s licence expired on $date.';
  }

  @override
  String get itineraryActionNew => 'New itinerary';

  @override
  String get itineraryActionAddStop => 'Add stop';

  @override
  String get itineraryActionCancel => 'Cancel itinerary';

  @override
  String get itineraryActionDepart => 'Depart';

  @override
  String get itineraryActionLoadAll => 'Load all';

  @override
  String get itineraryActionLoadLine => 'Load line';

  @override
  String get itineraryActionRemoveStop => 'Remove stop';

  @override
  String get itineraryActionCloseStop => 'Close stop';

  @override
  String get itineraryActionPrintTicket => 'Print ticket';

  @override
  String get itineraryActionPrintNotes => 'Print delivery notes';

  @override
  String get itineraryDepartGuardNothing => 'Nothing is loaded yet.';

  @override
  String itineraryDepartGuardEmptyStop(int n) {
    return 'Stop $n has nothing loaded.';
  }

  @override
  String get itineraryCancelledNote =>
      'This itinerary was cancelled before departure. What was loaded is pending again.';

  @override
  String itineraryStopTitle(int n) {
    return 'Stop $n';
  }

  @override
  String itineraryStopOrder(int id) {
    return 'Order $id';
  }

  @override
  String itineraryStopOrders(String ids) {
    return 'Orders $ids';
  }

  @override
  String get itineraryStopEmpty => 'Nothing loaded yet.';

  @override
  String itineraryStopClosedAt(String time) {
    return 'closed $time';
  }

  @override
  String get itineraryStopMenuTooltip => 'Stop actions';

  @override
  String get itineraryStopOrderLinkTooltip => 'Open the delivery order';

  @override
  String get itineraryLineCode => 'Code';

  @override
  String get itineraryLineProduct => 'Product';

  @override
  String get itineraryLineUnit => 'Unit';

  @override
  String get itineraryLinePending => 'Pending';

  @override
  String get itineraryLineLoaded => 'Loaded';

  @override
  String get itineraryLineSent => 'Sent';

  @override
  String get itineraryLineDelivered => 'Delivered';

  @override
  String get itineraryLineReturned => 'Returned';

  @override
  String get itineraryLineReason => 'Reason';

  @override
  String get itineraryLineEditTooltip => 'Change the loaded quantity';

  @override
  String get itineraryLineReleaseTooltip => 'Release the line';

  @override
  String get itineraryNewTitle => 'New itinerary';

  @override
  String get itineraryFieldDate => 'Date';

  @override
  String get itineraryFieldVehicle => 'Vehicle';

  @override
  String get itineraryFieldOperator => 'Operator';

  @override
  String get itineraryFieldWarehouse => 'Dispatch warehouse';

  @override
  String get itineraryWarehouseHint =>
      'Empty uses your point of sale\'s warehouse.';

  @override
  String get itineraryFieldComment => 'Comment';

  @override
  String get itineraryCreateButton => 'Create';

  @override
  String itineraryHeaderTitle(int id) {
    return 'Edit header · Itinerary $id';
  }

  @override
  String get itineraryAddStopTitle => 'Add stop';

  @override
  String get itineraryAddStopSearch => 'Folio';

  @override
  String get itineraryAddStopEmpty => 'There are no orders in preparation.';

  @override
  String get itineraryAddStopColumnFolio => 'Folio';

  @override
  String get itineraryAddStopColumnCustomer => 'Customer';

  @override
  String get itineraryAddStopColumnAddress => 'Address';

  @override
  String get itineraryAddStopColumnDate => 'Date';

  @override
  String get itineraryAddStopConfirm => 'Add';

  @override
  String get itineraryPickOrderTitle => 'Choose the stop\'s order';

  @override
  String itineraryLoadLineTitle(int id) {
    return 'Load line · Order $id';
  }

  @override
  String get itineraryLoadLineEmpty => 'This order has no lines left to load.';

  @override
  String itineraryLoadLinePending(String qty) {
    return '$qty pend.';
  }

  @override
  String get itineraryLoadLineConfirm => 'Load';

  @override
  String get itineraryQuantityLabel => 'Quantity';

  @override
  String itineraryQuantityMax(String max) {
    return 'Maximum $max';
  }

  @override
  String itineraryQuantityMaxBreakdown(
    String max,
    String pending,
    String loaded,
  ) {
    return 'Maximum $max ($pending pend. + $loaded loaded)';
  }

  @override
  String get itineraryQuantityInvalid =>
      'Enter a quantity above 0 and no more than the maximum.';

  @override
  String itineraryAdjustTitle(String code) {
    return 'Loaded quantity · $code';
  }

  @override
  String itineraryLoadAllTitle(int id) {
    return 'Load all of order $id?';
  }

  @override
  String get itineraryLoadAllBody =>
      'What is left to deliver of each line is loaded.';

  @override
  String get itineraryLoadAllConfirm => 'Load all';

  @override
  String itineraryReleaseTitle(String code) {
    return 'Release $code?';
  }

  @override
  String get itineraryReleaseBody =>
      'The loaded quantity is pending again on the order.';

  @override
  String get itineraryReleaseConfirm => 'Release';

  @override
  String itineraryRemoveStopTitle(int n) {
    return 'Remove stop $n?';
  }

  @override
  String get itineraryRemoveStopBody =>
      'What is loaded on this stop is released; the order is pending again.';

  @override
  String get itineraryRemoveStopConfirm => 'Remove';

  @override
  String itineraryCancelTitle(int id) {
    return 'Cancel itinerary $id?';
  }

  @override
  String get itineraryCancelBody =>
      'Everything loaded is released and the orders stay in preparation. This can\'t be undone.';

  @override
  String get itineraryCancelConfirm => 'Cancel itinerary';

  @override
  String get itineraryCancelDismiss => 'Keep';

  @override
  String itineraryDepartTitle(int id) {
    return 'Depart itinerary $id?';
  }

  @override
  String itineraryDepartVehicleOperator(String vehicle, String operator) {
    return 'Vehicle $vehicle · Operator $operator';
  }

  @override
  String itineraryDepartCounts(int stops, int lines) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lines',
      one: '1 line',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get itineraryDepartWarning =>
      'Once it departs, what is loaded can\'t be changed.';

  @override
  String get itineraryDepartConfirm => 'Depart';

  @override
  String itineraryCloseTitle(int n) {
    return 'Close stop $n';
  }

  @override
  String itineraryCloseSubtitle(String title, String order, String customer) {
    return '$title · Order $order · $customer';
  }

  @override
  String get itineraryCloseReceiverSection => 'Who received';

  @override
  String get itineraryCloseReceiverName => 'Name';

  @override
  String get itineraryCloseReceiverId => 'Identification';

  @override
  String get itineraryCloseLinesSection => 'What they received';

  @override
  String get itineraryCloseAllDelivered => 'All delivered';

  @override
  String get itineraryCloseNothingDelivered => 'Nothing delivered';

  @override
  String itineraryCloseSentLabel(String qty) {
    return 'Sent $qty';
  }

  @override
  String get itineraryCloseDeliveredField => 'Delivered';

  @override
  String get itineraryCloseReasonField => 'Reason';

  @override
  String get itineraryCloseProofSection => 'Proof of delivery';

  @override
  String get itineraryCloseProofImage => 'Image';

  @override
  String get itineraryCloseProofSignature => 'Signature';

  @override
  String get itineraryCloseChooseImage => 'Choose image';

  @override
  String get itineraryCloseRemoveImage => 'Remove';

  @override
  String get itineraryCloseClearSignature => 'Clear';

  @override
  String get itineraryCloseSignatureHint => 'Sign here';

  @override
  String get itineraryCloseSignatureTooltip => 'Signature area';

  @override
  String get itineraryCloseImageTooLarge => 'The image is over 2 MB.';

  @override
  String get itineraryCloseImageFormat => 'Choose a jpg or png image.';

  @override
  String get itineraryCloseMissingTitle => 'Missing:';

  @override
  String get itineraryCloseMissingReceiver => 'the receiver\'s name';

  @override
  String get itineraryCloseMissingId => 'the identification';

  @override
  String get itineraryCloseMissingProof => 'the proof of delivery';

  @override
  String itineraryCloseMissingReason(String product) {
    return 'the reason for $product';
  }

  @override
  String get itineraryCloseConfirm => 'Close stop';

  @override
  String documentItineraryTicketTitle(String id) {
    return 'Itinerary ticket · $id';
  }

  @override
  String documentItineraryNotesTitle(String id) {
    return 'Delivery notes · itinerary $id';
  }

  @override
  String apiErrorCommissionPeriodNotEnded(String period) {
    return '$period hasn\'t ended yet; it can\'t be closed.';
  }

  @override
  String apiErrorCommissionPeriodPreviousNotClosed(String period) {
    return 'To close $period, the previous month must be closed first.';
  }

  @override
  String apiErrorCommissionPeriodLaterClosed(String period) {
    return 'A month after $period is already closed.';
  }

  @override
  String apiErrorCommissionPeriodAlreadyClosed(String period) {
    return 'The month of $period is already closed.';
  }

  @override
  String apiErrorCommissionPeriodAlreadyPaid(String period) {
    return 'The month of $period is already paid.';
  }

  @override
  String apiErrorCommissionPeriodNotClosed(String period) {
    return 'The month of $period is not closed.';
  }

  @override
  String apiErrorCommissionPeriodPaidCannotReopen(String period) {
    return 'The month of $period is already paid and can\'t be reopened.';
  }

  @override
  String apiErrorCommissionAgentSalespersonNotAgent(String salespersonId) {
    return 'Employee #$salespersonId is not a commission agent.';
  }

  @override
  String apiResourceCommission(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commission labels',
      one: 'commission label',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommission => 'feminine';

  @override
  String apiResourceCommissionAgent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'agents',
      one: 'agent',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionAgent => 'masculine';

  @override
  String apiResourceCommissionParticipation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'participation types',
      one: 'participation type',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionParticipation => 'masculine';

  @override
  String apiResourceCommissionSalesperson(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'agent rates',
      one: 'agent rate',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionSalesperson => 'feminine';

  @override
  String apiResourceCommissionProduct(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'product labels',
      one: 'product label',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionProduct => 'feminine';

  @override
  String apiResourceCommissionPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commission periods',
      one: 'commission period',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionPeriod => 'masculine';

  @override
  String apiResourceCommissionPeriodLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commission lines',
      one: 'commission line',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderCommissionPeriodLine => 'feminine';

  @override
  String get navCommissions => 'Commissions';

  @override
  String get commissionMonthsTitle => 'Commissions';

  @override
  String get commissionColumnMonth => 'Month';

  @override
  String get commissionColumnTotal => 'Total';

  @override
  String get commissionColumnClosedAt => 'Closed on';

  @override
  String get commissionColumnPaidAt => 'Paid on';

  @override
  String get commissionMonthsEmptyTitle => 'No month has been closed yet.';

  @override
  String get commissionMonthsEmptyBody =>
      'You can review any month; the first one you close starts the history.';

  @override
  String get commissionMonthsLoadFailed => 'Couldn\'t load the months.';

  @override
  String get commissionOpenMonthAction => 'Open month…';

  @override
  String get commissionSettingsAction => 'Settings';

  @override
  String commissionViewMonthAction(String month) {
    return 'View $month';
  }

  @override
  String get commissionOpenMonthTitle => 'Open month';

  @override
  String get commissionOpenMonthMonthLabel => 'Month';

  @override
  String get commissionOpenMonthYearLabel => 'Year';

  @override
  String get commissionOpenMonthConfirm => 'Open';

  @override
  String commissionMonthTitle(String month) {
    return 'Commissions · $month';
  }

  @override
  String get commissionMonthLoadFailed => 'Couldn\'t load the month.';

  @override
  String get commissionPreviousMonthTooltip => 'Previous month';

  @override
  String get commissionNextMonthTooltip => 'Next month';

  @override
  String get commissionAgentFilterLabel => 'Agent';

  @override
  String get commissionClearAgentTooltip => 'Clear agent filter';

  @override
  String get commissionLiveNotice =>
      'Live calculation, not final. Amounts can change until the month is closed.';

  @override
  String get commissionMonthTotal => 'Month total';

  @override
  String commissionAgentTotal(String agent) {
    return 'Total for $agent';
  }

  @override
  String commissionAgentFallback(String id) {
    return 'Agent #$id';
  }

  @override
  String commissionClosedOn(String date, String employee) {
    return 'Closed on $date by $employee';
  }

  @override
  String commissionReopenedOn(String date, String employee) {
    return 'Reopened on $date by $employee';
  }

  @override
  String commissionPaidOn(String date, String employee) {
    return 'Paid on $date by $employee';
  }

  @override
  String get commissionColumnAgent => 'Agent';

  @override
  String get commissionColumnScheme => 'Scheme';

  @override
  String get commissionColumnLines => 'Lines';

  @override
  String get commissionColumnCommission => 'Commission';

  @override
  String get commissionColumnLabel => 'Label';

  @override
  String get commissionColumnOrder => 'Order';

  @override
  String get commissionColumnPaid => 'Paid';

  @override
  String get commissionColumnCustomer => 'Customer';

  @override
  String get commissionColumnProduct => 'Product';

  @override
  String get commissionColumnParticipation => 'Participation';

  @override
  String get commissionColumnRate => 'Rate';

  @override
  String get commissionColumnAmount => 'Amount';

  @override
  String get commissionNoLabel => 'No label';

  @override
  String get commissionRefund => 'Refund';

  @override
  String get commissionAssignAction => 'Assign…';

  @override
  String get commissionMonthEmpty => 'This month has no commissions.';

  @override
  String get commissionLinesEmpty => 'This agent has no lines this month.';

  @override
  String get commissionStatusOpen => 'Open';

  @override
  String get commissionStatusClosed => 'Closed';

  @override
  String get commissionStatusPaid => 'Paid';

  @override
  String get commissionSchemeFullyPaid => 'Full payment';

  @override
  String get commissionSchemePartialPayments => 'Partial payments';

  @override
  String get commissionActionClose => 'Close month';

  @override
  String get commissionActionReopen => 'Reopen';

  @override
  String get commissionActionPay => 'Mark as paid';

  @override
  String commissionCloseTitle(String month) {
    return 'Close $month';
  }

  @override
  String commissionCloseBody(int count, String formatted, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted lines will be saved for $total.',
      one: '$formatted line will be saved for $total.',
    );
    return '$_temp0 From now on the month won\'t change, even if customers, rates or labels do.';
  }

  @override
  String commissionReopenTitle(String month) {
    return 'Reopen $month';
  }

  @override
  String get commissionReopenBody =>
      'The saved lines will be discarded. The month will be recalculated with current data and will have to be closed again.';

  @override
  String commissionPayTitle(String month) {
    return 'Mark $month as paid';
  }

  @override
  String commissionPayBody(String total) {
    return 'Total $total. A paid month is final: it can\'t be reopened or changed.';
  }

  @override
  String get commissionCloseBlockedNotEnded =>
      'Can\'t be closed: the month hasn\'t ended yet.';

  @override
  String commissionCloseBlockedPrevious(String month) {
    return 'Can\'t be closed: $month has to be closed first.';
  }

  @override
  String get commissionCloseBlockedLater =>
      'Can\'t be closed: a later month is already closed.';

  @override
  String commissionLineTitle(String n) {
    return 'Order line $n';
  }

  @override
  String get commissionLineFieldOrderDate => 'Order date';

  @override
  String get commissionLineFieldPaidDate => 'Payment date';

  @override
  String get commissionLineFieldCustomer => 'Customer';

  @override
  String get commissionLineFieldProduct => 'Product';

  @override
  String get commissionLineFieldLabel => 'Label';

  @override
  String get commissionLineFieldLabelRate => 'Label rate';

  @override
  String get commissionLineFieldParticipation => 'Participation';

  @override
  String get commissionLineFieldAgentShare => 'Agent share';

  @override
  String get commissionLineFieldEffectiveRate => 'Effective rate';

  @override
  String get commissionLineFieldPrice => 'Price';

  @override
  String get commissionLineFieldQuantity => 'Quantity';

  @override
  String get commissionLineFieldAmount => 'Amount';

  @override
  String get commissionLineFieldFullCommission => 'Full commission';

  @override
  String get commissionLineFieldPaidPercent => 'Percent paid';

  @override
  String get commissionLineFieldMonthCommission => 'Month commission';

  @override
  String get commissionLineFieldScheme => 'Scheme';

  @override
  String get commissionLineFieldOrderSalesperson => 'Order salesperson';

  @override
  String get commissionLineFieldCustomerSalesperson => 'Customer salesperson';

  @override
  String get commissionLineFieldMovement => 'Movement';

  @override
  String get commissionLineFieldSale => 'Sale';

  @override
  String get commissionSectionLabels => 'Labels';

  @override
  String get commissionSectionParticipations => 'Participations';

  @override
  String get commissionSectionAgents => 'Agents';

  @override
  String get commissionSectionRates => 'Agent rates';

  @override
  String get commissionSectionProducts => 'Products';

  @override
  String get commissionSettingsTitle => 'Commission settings';

  @override
  String get commissionSettingsNote =>
      'Changes apply to open months and future calculations, never to closed months.';

  @override
  String get commissionSettingsLoadFailed => 'Couldn\'t load the settings.';

  @override
  String get commissionSearchLabel => 'Search';

  @override
  String get commissionNewLabelAction => '+ New label';

  @override
  String get commissionNewParticipationAction => '+ New participation';

  @override
  String get commissionNewAgentAction => '+ New agent';

  @override
  String get commissionViewRatesAction => 'View rates';

  @override
  String get commissionAssignLabelAction => '+ Assign label';

  @override
  String get commissionRemoveLabelAction => 'Remove label';

  @override
  String get commissionLabelsEmpty => 'There are no commission labels.';

  @override
  String get commissionParticipationsEmpty =>
      'There are no participation types.';

  @override
  String get commissionAgentsEmpty => 'There are no commission agents.';

  @override
  String get commissionProductLabelsEmpty =>
      'There are no products with a commission label.';

  @override
  String get commissionRatesEmpty => 'Choose an agent to see their rates.';

  @override
  String get commissionRatesNoLabels =>
      'Create labels and participation types first.';

  @override
  String get commissionFieldRate => 'Rate (%)';

  @override
  String get commissionFieldComment => 'Comment';

  @override
  String get commissionFieldEmployee => 'Employee';

  @override
  String get commissionFieldScheme => 'Scheme';

  @override
  String get commissionSchemeChangeNote =>
      'Changing the scheme applies to open months and future calculations, never to closed months.';

  @override
  String get commissionColumnRateLabel => 'Rate';

  @override
  String get commissionNewLabelTitle => 'New commission label';

  @override
  String get commissionEditLabelTitle => 'Edit commission label';

  @override
  String get commissionViewLabelTitle => 'View commission label';

  @override
  String get commissionNewParticipationTitle => 'New participation';

  @override
  String get commissionEditParticipationTitle => 'Edit participation';

  @override
  String get commissionViewParticipationTitle => 'View participation';

  @override
  String get commissionNewAgentTitle => 'New agent';

  @override
  String get commissionEditAgentTitle => 'Edit agent';

  @override
  String get commissionViewAgentTitle => 'View agent';

  @override
  String get commissionDeleteLabelTitle => 'Delete label?';

  @override
  String get commissionDeleteParticipationTitle => 'Delete participation?';

  @override
  String get commissionDeleteAgentTitle => 'Delete agent?';

  @override
  String commissionDeleteConfirmBody(String name) {
    return '\"$name\" will be deleted. This can\'t be undone.';
  }

  @override
  String get commissionRateClearNotAllowed =>
      'You don\'t have permission to clear rates.';

  @override
  String get commissionRateSaved => 'Saved';

  @override
  String commissionRateSavedBefore(String previous) {
    return 'Saved · was $previous';
  }

  @override
  String get commissionProductLabelTitle => 'Commission label';

  @override
  String get commissionProductLabelProduct => 'Product';

  @override
  String get commissionProductLabelLabel => 'Label';

  @override
  String get commissionProductLabelAssign => 'Assign';

  @override
  String get commissionProductFilterLabel => 'Product';

  @override
  String get commissionLabelFilterLabel => 'Label';

  @override
  String get commissionNameRequired => 'The name is required.';

  @override
  String get commissionEmployeeRequired => 'Choose an employee.';

  @override
  String get commissionPercentInvalid => 'Enter a number, e.g. 2.5.';

  @override
  String get commissionPercentOutOfRange => 'Must be between 0 and 100.';

  @override
  String get commissionPercentTooPrecise => 'At most 4 decimal places.';

  @override
  String get navPurchasesGroup => 'Purchases';

  @override
  String get navPurchaseRequests => 'Purchase requests';

  @override
  String get navPurchaseRequestApproval => 'Request approval';

  @override
  String purchaseRequestTitle(String folio) {
    return 'Request $folio';
  }

  @override
  String purchaseRequestTitleDraft(String id) {
    return 'Request · Draft #$id';
  }

  @override
  String get purchaseRequestStatusDraft => 'Draft';

  @override
  String get purchaseRequestStatusSubmitted => 'Submitted';

  @override
  String get purchaseRequestStatusApproved => 'Approved';

  @override
  String get purchaseRequestStatusCancelled => 'Cancelled';

  @override
  String get purchaseRequestColFolio => 'Folio';

  @override
  String get purchaseRequestColFacility => 'Facility';

  @override
  String get purchaseRequestColWarehouse => 'Warehouse';

  @override
  String get purchaseRequestColStatus => 'Status';

  @override
  String get purchaseRequestColCreator => 'Requested by';

  @override
  String get purchaseRequestColDate => 'Date';

  @override
  String get purchaseRequestColLines => 'Lines';

  @override
  String get purchaseRequestColComment => 'Notes';

  @override
  String get purchaseRequestSearchHint => 'Folio';

  @override
  String get purchaseRequestFacetScope => 'Show';

  @override
  String get purchaseRequestScopeMine => 'My requests';

  @override
  String get purchaseRequestScopeAll => 'All';

  @override
  String get purchaseRequestFacetStatus => 'Status';

  @override
  String get purchaseRequestFacetFacility => 'Facility';

  @override
  String get purchaseRequestFacetWarehouse => 'Warehouse';

  @override
  String get purchaseRequestFacetCreator => 'Requested by';

  @override
  String get purchaseRequestFacetDate => 'Date';

  @override
  String get purchaseRequestEmptyMine => 'You have no purchase requests.';

  @override
  String get purchaseRequestEmptyAll => 'There are no purchase requests.';

  @override
  String get purchaseRequestFilteredEmpty => 'No request matches the filters.';

  @override
  String get purchaseRequestFactStatus => 'Status';

  @override
  String get purchaseRequestFactFolio => 'Folio';

  @override
  String get purchaseRequestFactWarehouse => 'Warehouse';

  @override
  String get purchaseRequestFactFacility => 'Facility';

  @override
  String get purchaseRequestFactComment => 'Notes';

  @override
  String get purchaseRequestFactCreator => 'Requested by';

  @override
  String get purchaseRequestFactApprover => 'Approved by';

  @override
  String get purchaseRequestFactLastRejection => 'Last rejection';

  @override
  String purchaseRequestRejectedTooltip(String reason) {
    return 'Rejected before: $reason';
  }

  @override
  String get purchaseRequestRejectedBefore => 'Rejected before';

  @override
  String get purchaseRequestQueueHintOpen =>
      'Tap a request to review its lines and approve or reject it.';

  @override
  String get purchaseRequestLineColCode => 'Code';

  @override
  String get purchaseRequestLineColProduct => 'Product';

  @override
  String get purchaseRequestLineColQuantity => 'Quantity';

  @override
  String get purchaseRequestLineColDestination => 'Destination';

  @override
  String get purchaseRequestLineColToPurchase => 'Buy';

  @override
  String get purchaseRequestLineColPurchaseOrder => 'Purchase order';

  @override
  String get purchaseRequestLinesEmpty => 'Add the products you need.';

  @override
  String get purchaseRequestNoFacility => 'Your user has no facility assigned.';

  @override
  String get purchaseRequestLineEditTooltip => 'Edit line';

  @override
  String get purchaseRequestLineRemoveTooltip => 'Remove line';

  @override
  String get purchaseRequestBackToList => 'Back to purchase requests';

  @override
  String get purchaseRequestNewAction => 'New request';

  @override
  String get purchaseRequestEditHeader => 'Edit header';

  @override
  String get purchaseRequestAddProduct => 'Add product';

  @override
  String get purchaseRequestSubmit => 'Submit';

  @override
  String get purchaseRequestCancel => 'Cancel';

  @override
  String get purchaseRequestApprove => 'Approve';

  @override
  String get purchaseRequestReject => 'Reject';

  @override
  String get purchaseRequestNewTitle => 'New request';

  @override
  String get purchaseRequestNewSubmit => 'Create';

  @override
  String get purchaseRequestEditHeaderTitle => 'Edit header';

  @override
  String get purchaseRequestFieldWarehouse => 'Warehouse';

  @override
  String get purchaseRequestFieldComment => 'Notes';

  @override
  String get purchaseRequestFieldProduct => 'Product';

  @override
  String get purchaseRequestFieldName => 'Name';

  @override
  String get purchaseRequestFieldQuantity => 'Quantity';

  @override
  String get purchaseRequestFieldDestination => 'Destination';

  @override
  String get purchaseRequestFieldReason => 'Reason';

  @override
  String purchaseRequestQuantityMinimum(String n) {
    return 'minimum $n';
  }

  @override
  String get purchaseRequestQuantityInvalid =>
      'Enter a quantity greater than 0, with at most 2 decimals.';

  @override
  String purchaseRequestWarehouseFacilityHelper(String facility) {
    return 'only warehouses of $facility';
  }

  @override
  String get purchaseRequestAddProductTitle => 'Add product';

  @override
  String get purchaseRequestAddProductSubmit => 'Add';

  @override
  String get purchaseRequestEditLineTitle => 'Edit line';

  @override
  String get purchaseRequestSaveButton => 'Save';

  @override
  String get purchaseRequestRemoveTitle => 'Remove line';

  @override
  String purchaseRequestRemoveBody(String code) {
    return 'Remove $code from the request.';
  }

  @override
  String get purchaseRequestRemoveAction => 'Remove';

  @override
  String get purchaseRequestSubmitTitle => 'Submit request';

  @override
  String get purchaseRequestSubmitFirstBody =>
      'Submitting gives it its folio and sends it for approval. It can\'t be edited afterwards.';

  @override
  String purchaseRequestSubmitResubmitBody(String serial) {
    return 'It goes back to approval with folio $serial. It can\'t be edited afterwards.';
  }

  @override
  String get purchaseRequestSubmitBelowMinimum => 'Below the purchase minimum:';

  @override
  String purchaseRequestApproveTitle(String folio) {
    return 'Approve request $folio?';
  }

  @override
  String purchaseRequestApproveSummary(
    String facility,
    String warehouse,
    int lines,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lines',
      one: '1 line',
    );
    return '$facility · $warehouse · $_temp0';
  }

  @override
  String get purchaseRequestApproveAction => 'Approve';

  @override
  String purchaseRequestRejectTitle(String folio) {
    return 'Reject request $folio';
  }

  @override
  String get purchaseRequestRejectNote =>
      'The request returns to draft and keeps its folio.';

  @override
  String get purchaseRequestRejectAction => 'Reject';

  @override
  String get purchaseRequestCancelTitle => 'Cancel request';

  @override
  String purchaseRequestCancelBody(String folio) {
    return 'Cancel request $folio: it becomes cancelled and can no longer be used.';
  }

  @override
  String get purchaseRequestCancelDraftBody => 'Cancel the draft.';

  @override
  String get purchaseRequestCancelAction => 'Cancel request';

  @override
  String get purchaseRequestBack => 'Back';

  @override
  String purchaseRequestApproveSelected(String n) {
    return 'Approve selected ($n)';
  }

  @override
  String get purchaseRequestQueueEmpty =>
      'There are no requests pending approval.';

  @override
  String purchaseRequestApprovedSnack(String folio) {
    return 'Request $folio approved.';
  }

  @override
  String purchaseRequestBulkApprovedSnack(String n) {
    return '$n requests approved.';
  }

  @override
  String get purchaseRequestBulkResultTitle => 'Approval result';

  @override
  String purchaseRequestBulkResultSummary(String approved, String total) {
    return '$approved of $total requests approved.';
  }

  @override
  String get purchaseRequestBulkResultRefused => 'Not approved:';

  @override
  String purchaseRequestBulkResultRefusedItem(
    String folio,
    String facility,
    String reason,
  ) {
    return '$folio · $facility: $reason';
  }

  @override
  String get purchaseRequestResultClose => 'Close';

  @override
  String purchaseRequestBelowMinimum(
    String code,
    String quantity,
    String minimum,
  ) {
    return '$code: $quantity is less than the purchase minimum ($minimum).';
  }

  @override
  String purchaseRequestRefusalOrder(String n) {
    return 'Purchase order $n';
  }

  @override
  String get apiErrorPurchaseRequestNotDraft =>
      'Only a draft request can be changed or submitted.';

  @override
  String get apiErrorPurchaseRequestNotSubmitted =>
      'The request is no longer submitted; someone else approved, rejected or cancelled it.';

  @override
  String get apiErrorPurchaseRequestNoLines => 'The request has no lines.';

  @override
  String get apiErrorPurchaseRequestLineWithoutQuantity =>
      'A line of the request has no quantity.';

  @override
  String get apiErrorPurchaseRequestFacilityLocked =>
      'A numbered request can only move to a warehouse of its own facility.';

  @override
  String get apiErrorPurchaseRequestWarehouseFacilityChanged =>
      'The warehouse changed facility while saving. Try again.';

  @override
  String get apiErrorPurchaseRequestAlreadyCancelled =>
      'The request is already cancelled.';

  @override
  String get apiErrorPurchaseRequestLinesNotMarkable =>
      'Lines can be marked only on a submitted or approved request.';

  @override
  String get apiErrorPurchaseRequestLineOnLiveOrder =>
      'The line is on a live purchase order and can\'t be unmarked.';

  @override
  String apiErrorPurchaseRequestLinesOnLiveOrder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines of the request are',
      one: 'One line of the request is',
    );
    return '$_temp0 on a live purchase order.';
  }

  @override
  String apiErrorProductNotPurchasable(String product) {
    return 'Product $product isn\'t purchasable.';
  }

  @override
  String get navToPurchase => 'To purchase';

  @override
  String get navPurchaseOrders => 'Purchase orders';

  @override
  String purchaseOrderTitle(String id) {
    return 'Purchase order $id';
  }

  @override
  String get toPurchaseNoSupplier => 'No supplier';

  @override
  String toPurchaseLineCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String toPurchaseEstimate(String total) {
    return 'est. $total';
  }

  @override
  String toPurchaseLineCountMatching(int shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      shown,
      locale: localeName,
      other: '$shown of $total lines match',
      one: '1 of $total lines matches',
    );
    return '$_temp0';
  }

  @override
  String toPurchaseWholeGroup(int total, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lines',
      one: '1 line',
    );
    return 'Whole group: $_temp0 · est. $amount';
  }

  @override
  String get toPurchaseCreateOrder => 'Create order';

  @override
  String toPurchaseCreateOrderWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Create order with $n lines',
      one: 'Create order with 1 line',
    );
    return '$_temp0';
  }

  @override
  String get toPurchaseCreateOrderNoSelection =>
      'Choose a group with a supplier to create the order.';

  @override
  String get toPurchaseRefresh => 'Refresh';

  @override
  String get toPurchaseNoSupplierHint => 'Add them by hand to an order.';

  @override
  String get toPurchaseColRequest => 'Request';

  @override
  String get toPurchaseColCode => 'Code';

  @override
  String get toPurchaseColProduct => 'Product';

  @override
  String get toPurchaseColQuantity => 'Quantity';

  @override
  String get toPurchaseColWarehouse => 'Warehouse';

  @override
  String get toPurchaseColCost => 'Cost';

  @override
  String get toPurchaseNoCost => 'no cost';

  @override
  String get toPurchaseFacetFacility => 'Facility';

  @override
  String get toPurchaseFacetSupplier => 'Supplier';

  @override
  String get toPurchaseSearchHint => 'Product code or name';

  @override
  String get toPurchaseEmpty => 'There are no lines pending purchase.';

  @override
  String toPurchasePaginationSummary(String start, String end, String total) {
    return '$start–$end of $total groups';
  }

  @override
  String toPurchaseCreatedSnack(String id, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines',
      one: '1 line',
    );
    return 'Order $id created with $_temp0.';
  }

  @override
  String purchaseOrderLeftOutSnack(int k) {
    String _temp0 = intl.Intl.pluralLogic(
      k,
      locale: localeName,
      other: '$k lines were',
      one: '1 line was',
    );
    return ' $_temp0 already on another order.';
  }

  @override
  String purchaseOrderSkippedNotApprovedSnack(int k) {
    String _temp0 = intl.Intl.pluralLogic(
      k,
      locale: localeName,
      other: '$k lines are from requests that are no longer approved.',
      one: '1 line is from a request that is no longer approved.',
    );
    return ' $_temp0';
  }

  @override
  String purchaseOrderSkippedNotMarkedSnack(int k) {
    String _temp0 = intl.Intl.pluralLogic(
      k,
      locale: localeName,
      other: '$k lines are no longer marked to purchase.',
      one: '1 line is no longer marked to purchase.',
    );
    return ' $_temp0';
  }

  @override
  String purchaseOrderSkippedOtherSnack(int k) {
    String _temp0 = intl.Intl.pluralLogic(
      k,
      locale: localeName,
      other: '$k lines were left out.',
      one: '1 line was left out.',
    );
    return ' $_temp0';
  }

  @override
  String get purchaseOrderColNumber => 'Number';

  @override
  String get purchaseOrderColSupplier => 'Supplier';

  @override
  String get purchaseOrderColStatus => 'Status';

  @override
  String get purchaseOrderColDelivery => 'Delivery';

  @override
  String get purchaseOrderColCreator => 'Created by';

  @override
  String get purchaseOrderColDate => 'Date';

  @override
  String get purchaseOrderColLines => 'Lines';

  @override
  String get purchaseOrderColTotal => 'Total';

  @override
  String get purchaseOrderSearchHint => 'Number';

  @override
  String get purchaseOrderFacetScope => 'Show';

  @override
  String get purchaseOrderScopeMine => 'My orders';

  @override
  String get purchaseOrderScopeAll => 'All';

  @override
  String get purchaseOrderFacetStatus => 'Status';

  @override
  String get purchaseOrderFacetSupplier => 'Supplier';

  @override
  String get purchaseOrderFacetCreator => 'Created by';

  @override
  String get purchaseOrderFacetDate => 'Date';

  @override
  String get purchaseOrderEmptyMine => 'You have no purchase orders.';

  @override
  String get purchaseOrderEmptyAll => 'There are no purchase orders.';

  @override
  String get purchaseOrderNewAction => 'New order';

  @override
  String get purchaseOrderFactStatus => 'Status';

  @override
  String get purchaseOrderFactSupplier => 'Supplier';

  @override
  String get purchaseOrderFactDelivery => 'Delivery';

  @override
  String get purchaseOrderFactNotes => 'Notes';

  @override
  String get purchaseOrderFactCreator => 'Created by';

  @override
  String get purchaseOrderLineColCode => 'Code';

  @override
  String get purchaseOrderLineColProduct => 'Product';

  @override
  String get purchaseOrderLineColWarehouse => 'Warehouse';

  @override
  String get purchaseOrderLineColQuantity => 'Quantity';

  @override
  String get purchaseOrderLineColPrice => 'Price';

  @override
  String get purchaseOrderLineColTax => 'VAT';

  @override
  String get purchaseOrderLineColAmount => 'Amount';

  @override
  String get purchaseOrderLineColReceived => 'Received';

  @override
  String get purchaseOrderLineColPending => 'Pending';

  @override
  String purchaseOrderLineRequest(String serial) {
    return 'Req. $serial';
  }

  @override
  String get purchaseOrderLineEditTooltip => 'Edit line';

  @override
  String get purchaseOrderLineRemoveTooltip => 'Remove line';

  @override
  String get purchaseOrderTotalSubtotal => 'Subtotal';

  @override
  String get purchaseOrderTotalTax => 'VAT';

  @override
  String get purchaseOrderTotalTotal => 'Total';

  @override
  String get purchaseOrderLinesEmpty =>
      'Add products or the lines of an approved request.';

  @override
  String get purchaseOrderReceiptsTitle => 'Receipts';

  @override
  String purchaseOrderReceiptItem(String id) {
    return 'Receipt $id';
  }

  @override
  String get purchaseOrderReceiptOpen => 'Open';

  @override
  String get purchaseOrderBackToList => 'Back to purchase orders';

  @override
  String get purchaseOrderEditHeader => 'Edit header';

  @override
  String get purchaseOrderAddProduct => 'Add product';

  @override
  String get purchaseOrderAddRequest => 'Add request';

  @override
  String get purchaseOrderConfirm => 'Confirm';

  @override
  String get purchaseOrderConfirmNoLinesTooltip =>
      'Add at least one line to confirm.';

  @override
  String get purchaseOrderCancelAction => 'Cancel order';

  @override
  String get purchaseOrderPrint => 'Print';

  @override
  String get purchaseOrderEmailAction => 'Send by email';

  @override
  String get purchaseOrderRemoveAction => 'Remove';

  @override
  String get purchaseOrderBack => 'Back';

  @override
  String get purchaseOrderAddAction => 'Add';

  @override
  String get purchaseOrderCreateAction => 'Create';

  @override
  String get purchaseOrderNewTitle => 'New purchase order';

  @override
  String get purchaseOrderEditHeaderTitle => 'Edit header';

  @override
  String get purchaseOrderAddProductTitle => 'Add product';

  @override
  String get purchaseOrderEditLineTitle => 'Edit line';

  @override
  String get purchaseOrderAddRequestTitle => 'Add lines from a request';

  @override
  String get purchaseOrderFieldSupplier => 'Supplier';

  @override
  String get purchaseOrderFieldDelivery => 'Delivery';

  @override
  String get purchaseOrderClearDelivery => 'Clear delivery date';

  @override
  String get purchaseOrderFieldNotes => 'Notes';

  @override
  String get purchaseOrderFieldProduct => 'Product';

  @override
  String get purchaseOrderFieldQuantity => 'Quantity';

  @override
  String get purchaseOrderFieldWarehouse => 'Warehouse';

  @override
  String get purchaseOrderFieldPrice => 'Price';

  @override
  String get purchaseOrderFieldPriceHelper => 'before VAT';

  @override
  String get purchaseOrderFieldTax => 'VAT';

  @override
  String purchaseOrderTaxRateOption(String rate) {
    return '$rate %';
  }

  @override
  String get purchaseOrderFieldRequest => 'Request';

  @override
  String get purchaseOrderFieldRequestHelper => 'approved requests only';

  @override
  String purchaseOrderRequestOption(
    String serial,
    String facility,
    String warehouse,
  ) {
    return '$serial · $facility · $warehouse';
  }

  @override
  String get purchaseOrderQuantityInvalid =>
      'Enter a quantity above 0, with at most 4 decimals.';

  @override
  String get purchaseOrderPriceInvalid =>
      'Enter a price of 0 or more, with at most 7 decimals.';

  @override
  String get purchaseOrderRemoveTitle => 'Remove line';

  @override
  String purchaseOrderRemoveBody(String product) {
    return 'Remove $product from the order.';
  }

  @override
  String purchaseOrderConfirmTitle(String id) {
    return 'Confirm order $id?';
  }

  @override
  String purchaseOrderConfirmSummary(
    String supplier,
    String lines,
    String total,
  ) {
    return '$supplier · $lines · Total $total';
  }

  @override
  String purchaseOrderConfirmReceipts(String warehouses) {
    return 'Receipts will be created in $warehouses.';
  }

  @override
  String purchaseOrderConfirmZeroPrice(int n, String products) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines with price 0',
      one: '1 line with price 0',
    );
    return '$_temp0: $products.';
  }

  @override
  String get purchaseOrderConfirmIrreversible => 'It can no longer be edited.';

  @override
  String purchaseOrderConfirmedSnack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Order confirmed; $n receipts created.',
      one: 'Order confirmed; 1 receipt created.',
    );
    return '$_temp0';
  }

  @override
  String purchaseOrderCancelTitle(String id) {
    return 'Cancel order $id';
  }

  @override
  String get purchaseOrderCancelBody =>
      'The order is cancelled. Its request lines go back to Por comprar.';

  @override
  String purchaseOrderAddRequestSnack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines added.',
      one: '1 line added.',
    );
    return '$_temp0';
  }

  @override
  String purchaseOrderZeroPriceWarning(String code, String name) {
    return '$code $name: price 0; it won\'t update the cost.';
  }

  @override
  String purchaseOrderSupplierMismatchWarning(String code, String supplier) {
    return '$code: its supplier is $supplier, not the order\'s.';
  }

  @override
  String purchaseOrderSupplierMismatchWarningUnnamed(String code) {
    return '$code: it belongs to another supplier, not the order\'s.';
  }

  @override
  String purchaseOrderEmailTitle(String id) {
    return 'Send order $id by email';
  }

  @override
  String get purchaseOrderEmailRecipients => 'To';

  @override
  String get purchaseOrderEmailMessage => 'Message';

  @override
  String purchaseOrderEmailMessageCounter(String count) {
    return '$count / 1000';
  }

  @override
  String get purchaseOrderEmailSuggestions =>
      'Suggested from the supplier\'s contacts';

  @override
  String get purchaseOrderEmailNoSuggestions =>
      'No suggested addresses; type one.';

  @override
  String purchaseOrderEmailSentSnack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Order sent to $n recipients.',
      one: 'Order sent to 1 recipient.',
    );
    return '$_temp0';
  }

  @override
  String get purchaseQuotationEmailAction => 'Email quotation';

  @override
  String get purchaseQuotationPrintAction => 'Print quotation';

  @override
  String get purchaseQuotationNoLinesTooltip =>
      'Add at least one line to request a quotation.';

  @override
  String purchaseQuotationTitle(String id) {
    return 'Quotation request $id';
  }

  @override
  String purchaseQuotationEmailTitle(String id) {
    return 'Email quotation request $id';
  }

  @override
  String purchaseQuotationEmailSentSnack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Quotation request sent to $n recipients.',
      one: 'Quotation request sent to 1 recipient.',
    );
    return '$_temp0';
  }

  @override
  String get apiErrorPurchaseOrderNoSupplier => 'The order has no supplier.';

  @override
  String get apiErrorPurchaseOrderNoLines => 'The order has no lines.';

  @override
  String get apiErrorPurchaseOrderLineWithoutQuantity =>
      'Every line must have a quantity above zero.';

  @override
  String get apiErrorPurchaseOrderAlreadyCancelled =>
      'The order is already cancelled.';

  @override
  String get apiErrorPurchaseOrderConfirmedCannotCancel =>
      'A confirmed order cannot be cancelled.';

  @override
  String get apiErrorPurchaseOrderNotConfirmed =>
      'Only a confirmed order can be printed or emailed.';

  @override
  String get apiErrorPurchaseOrderNotDraft =>
      'Only a draft order can be sent as a quotation request.';

  @override
  String get apiErrorPurchaseOrderNothingPending =>
      'There are no pending lines to order for that supplier and facility.';

  @override
  String get apiErrorPurchaseOrderLinesNotInGroup =>
      'Some of those lines are no longer pending in this group. The list was reloaded; check it and try again.';

  @override
  String get apiErrorPurchaseOrderNothingToAdd =>
      'The request has no pending lines to order.';

  @override
  String get apiErrorPurchaseOrderRequestNotApproved =>
      'The request is not approved.';

  @override
  String get navExpenseVouchers => 'Expense vouchers';

  @override
  String expenseVoucherTitle(String id) {
    return 'Expense voucher $id';
  }

  @override
  String get expenseVoucherColNumber => 'Number';

  @override
  String get expenseVoucherColDate => 'Date';

  @override
  String get expenseVoucherColCreator => 'Created by';

  @override
  String get expenseVoucherColStatus => 'Status';

  @override
  String get expenseVoucherColFacility => 'Facility';

  @override
  String get expenseVoucherColLines => 'Lines';

  @override
  String get expenseVoucherColTotal => 'Total';

  @override
  String get expenseVoucherFacetScope => 'Show';

  @override
  String get expenseVoucherScopeMine => 'My vouchers';

  @override
  String get expenseVoucherScopeAll => 'All';

  @override
  String get expenseVoucherFacetStatus => 'Status';

  @override
  String get expenseVoucherStatusFilterCancelled => 'Cancelled/Voided';

  @override
  String get expenseVoucherFacetCreator => 'Created by';

  @override
  String get expenseVoucherFacetDate => 'Date';

  @override
  String get expenseVoucherFacetFacility => 'Facility';

  @override
  String get expenseVoucherNewAction => 'New voucher';

  @override
  String get expenseVoucherEmpty => 'There are no expense vouchers yet.';

  @override
  String get expenseVoucherEmptyFiltered => 'No voucher matches the filters.';

  @override
  String get expenseVoucherStatusDraft => 'Draft';

  @override
  String get expenseVoucherStatusConfirmed => 'Confirmed';

  @override
  String get expenseVoucherStatusCancelled => 'Cancelled';

  @override
  String get expenseVoucherStatusVoided => 'Voided';

  @override
  String get expenseVoucherFactStatus => 'Status';

  @override
  String get expenseVoucherFactCreator => 'Created by';

  @override
  String get expenseVoucherFactDate => 'Date';

  @override
  String expenseVoucherFactSession(String id, String drawer) {
    return 'Session $id · $drawer';
  }

  @override
  String get expenseVoucherFactSessionClosed => '(closed)';

  @override
  String get expenseVoucherFactNotes => 'Notes';

  @override
  String get expenseVoucherFactFacility => 'Facility';

  @override
  String get expenseVoucherLineColExpense => 'Expense';

  @override
  String get expenseVoucherLineColNote => 'Note';

  @override
  String get expenseVoucherLineColAmount => 'Amount';

  @override
  String get expenseVoucherLineEditTooltip => 'Edit expense';

  @override
  String get expenseVoucherLineRemoveTooltip => 'Delete expense';

  @override
  String get expenseVoucherTotalLabel => 'Total';

  @override
  String get expenseVoucherNoLines => 'No lines.';

  @override
  String get expenseVoucherLinesEmpty =>
      'Add at least one expense to be able to confirm the voucher.';

  @override
  String get expenseVoucherBannerNoSession =>
      'Open a cash session to record expense vouchers.';

  @override
  String expenseVoucherBannerStaleSession(String id) {
    return 'Your cash session $id is from a previous day. Close it to record expense vouchers.';
  }

  @override
  String expenseVoucherBannerDraftStaleSession(String id) {
    return 'Your cash session $id is from a previous day. Close it to confirm this voucher.';
  }

  @override
  String get expenseVoucherBannerViewSession => 'View session';

  @override
  String get expenseVoucherBannerDraftNoSession =>
      'Open a cash session to confirm this voucher.';

  @override
  String expenseVoucherBannerDraftMoves(String id) {
    return 'When you confirm it, it moves to your current session $id.';
  }

  @override
  String get expenseVoucherAddAction => 'Add expense';

  @override
  String get expenseVoucherAddDisabledEmpty =>
      'There are no expenses in the catalog.';

  @override
  String get expenseVoucherAddDisabledNoAccess =>
      'You have no access to the expenses catalog.';

  @override
  String get expenseVoucherEditNotes => 'Notes';

  @override
  String get expenseVoucherConfirmAction => 'Confirm';

  @override
  String get expenseVoucherConfirmDisabledTooltip =>
      'Add at least one expense with an amount above zero.';

  @override
  String get expenseVoucherCancelAction => 'Cancel voucher';

  @override
  String get expenseVoucherVoidAction => 'Void voucher';

  @override
  String get expenseVoucherPrintAction => 'Print';

  @override
  String get expenseVoucherRemoveAction => 'Delete';

  @override
  String get expenseVoucherBackAction => 'Back';

  @override
  String get expenseVoucherAddButton => 'Add';

  @override
  String get expenseVoucherBackToList => 'Back to expense vouchers';

  @override
  String get expenseVoucherAddTitle => 'Add expense';

  @override
  String get expenseVoucherEditTitle => 'Edit expense';

  @override
  String get expenseVoucherNotesTitle => 'Voucher notes';

  @override
  String get expenseVoucherFieldExpense => 'Expense';

  @override
  String get expenseVoucherFieldAmount => 'Amount';

  @override
  String get expenseVoucherFieldNote => 'Note';

  @override
  String get expenseVoucherFieldNotes => 'Notes';

  @override
  String get expenseVoucherFieldReason => 'Reason';

  @override
  String get expenseVoucherAmountInvalid =>
      'Enter an amount above zero, with up to 2 decimals.';

  @override
  String get expenseVoucherRemoveTitle => 'Delete expense?';

  @override
  String expenseVoucherRemoveBody(String expense, String amount) {
    return '$expense · $amount';
  }

  @override
  String expenseVoucherConfirmTitle(String id) {
    return 'Confirm voucher $id?';
  }

  @override
  String expenseVoucherConfirmSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n expenses',
      one: '1 expense',
    );
    return '$_temp0 · Total $total';
  }

  @override
  String expenseVoucherConfirmSession(String id) {
    return 'It will be deducted from the expected cash of session $id.';
  }

  @override
  String get expenseVoucherConfirmIrreversible => 'It can no longer be edited.';

  @override
  String expenseVoucherConfirmMove(String from, String to) {
    return 'It moves from session $from to your current session $to.';
  }

  @override
  String get expenseVoucherConfirmedSnack => 'Voucher confirmed';

  @override
  String expenseVoucherCancelTitle(String id) {
    return 'Cancel voucher $id';
  }

  @override
  String get expenseVoucherCancelBody =>
      'The voucher is cancelled and does not count in the cash cut.';

  @override
  String expenseVoucherVoidTitle(String id) {
    return 'Void voucher $id';
  }

  @override
  String expenseVoucherVoidSummary(int n, String total, String session) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n expenses',
      one: '1 expense',
    );
    return '$_temp0 · Total $total · Session $session';
  }

  @override
  String get expenseVoucherVoidBody =>
      'The amount goes back to the expected cash.';

  @override
  String get expenseVoucherVoidedSnack => 'Voucher voided';

  @override
  String get apiErrorExpenseVoucherNotCashier =>
      'Only the cashier who made this expense voucher can change it.';

  @override
  String get apiErrorExpenseVoucherNotConfirmed =>
      'The expense voucher is not confirmed.';

  @override
  String get apiErrorExpenseVoucherTotalNotPositive =>
      'The voucher total must be above zero.';

  @override
  String get apiErrorExpenseVoucherUnknownCategory =>
      'The chosen expense category no longer exists.';

  @override
  String get navSupplierPayments => 'Supplier payments';

  @override
  String supplierPaymentTitle(String id) {
    return 'Supplier payment $id';
  }

  @override
  String get supplierPaymentColNumber => 'Payment';

  @override
  String get supplierPaymentColDate => 'Date';

  @override
  String get supplierPaymentColSupplier => 'Supplier';

  @override
  String get supplierPaymentColMethod => 'Method';

  @override
  String get supplierPaymentColReference => 'Ref.';

  @override
  String get supplierPaymentColAmount => 'Amount';

  @override
  String get supplierPaymentColCredit => 'Credit';

  @override
  String get supplierPaymentColStatus => 'Status';

  @override
  String get supplierPaymentFacetSupplier => 'Supplier';

  @override
  String get supplierPaymentFacetDate => 'Date';

  @override
  String get supplierPaymentFacetMethod => 'Method';

  @override
  String get supplierPaymentFacetStatus => 'Status';

  @override
  String get supplierPaymentFacetFacility => 'Facility';

  @override
  String get supplierPaymentFilterAll => 'All';

  @override
  String get supplierPaymentStatusActive => 'Active';

  @override
  String get supplierPaymentStatusCancelled => 'Cancelled';

  @override
  String get supplierPaymentRecordAction => 'Record payment';

  @override
  String get supplierPaymentRecordActionShort => 'Payment';

  @override
  String get supplierPaymentEmpty => 'There are no supplier payments yet.';

  @override
  String get supplierPaymentFactAmount => 'Amount';

  @override
  String get supplierPaymentFactApplied => 'Applied';

  @override
  String get supplierPaymentFactCredit => 'Credit';

  @override
  String get supplierPaymentFactSupplier => 'Supplier';

  @override
  String get supplierPaymentFactMethod => 'Method';

  @override
  String get supplierPaymentFactDate => 'Date';

  @override
  String get supplierPaymentFactFacility => 'Facility';

  @override
  String get supplierPaymentFactSerial => 'Serial';

  @override
  String get supplierPaymentFactReference => 'Ref.';

  @override
  String get supplierPaymentFactNotes => 'Notes';

  @override
  String get supplierPaymentFactCashSession => 'Cash register';

  @override
  String supplierPaymentCashSessionLink(String id) {
    return 'Session $id';
  }

  @override
  String get supplierPaymentLegacyBanner =>
      'Payment recorded in the previous system: no serial, and it can\'t be applied to orders.';

  @override
  String get supplierPaymentCancelledBanner =>
      'Payment cancelled. Its applications were reversed.';

  @override
  String get supplierPaymentSessionClosedNote =>
      'This payment\'s cash session is closed; it can no longer be cancelled.';

  @override
  String get supplierPaymentNotFound => 'We couldn\'t find the payment.';

  @override
  String get supplierPaymentNotFoundBack => 'Back to payments';

  @override
  String get supplierPaymentApplicationsTitle => 'Applications';

  @override
  String get supplierPaymentApplicationsEmpty =>
      'This payment has no applications.';

  @override
  String get supplierPaymentColOrder => 'Order';

  @override
  String get supplierPaymentColApplied => 'Applied';

  @override
  String get supplierPaymentColApplicationDate => 'Date';

  @override
  String get supplierPaymentColApplicationStatus => 'Status';

  @override
  String get supplierPaymentReverseAction => 'Reverse';

  @override
  String get supplierPaymentApplyAction => 'Apply';

  @override
  String get supplierPaymentCancelAction => 'Cancel payment';

  @override
  String get supplierPaymentBack => 'Back';

  @override
  String get supplierPaymentRecordTitle => 'Record payment';

  @override
  String get supplierPaymentFieldSupplier => 'Supplier';

  @override
  String get supplierPaymentFieldMethod => 'Payment method';

  @override
  String get supplierPaymentFieldAmount => 'Amount';

  @override
  String get supplierPaymentFieldDate => 'Date';

  @override
  String get supplierPaymentFieldReference => 'Reference';

  @override
  String get supplierPaymentFieldNotes => 'Notes';

  @override
  String get supplierPaymentFieldFacility => 'Facility';

  @override
  String get supplierPaymentRecordSubmit => 'Record';

  @override
  String get supplierPaymentAmountInvalid =>
      'Enter an amount above zero, with at most two decimals.';

  @override
  String get supplierPaymentBalanceOwed => 'Owed';

  @override
  String get supplierPaymentBalanceCredit => 'Credit';

  @override
  String get supplierPaymentBalanceNet => 'Net';

  @override
  String get supplierPaymentOrdersTitle => 'Apply to orders';

  @override
  String get supplierPaymentOrdersFill => 'Apply in order';

  @override
  String get supplierPaymentColConfirmed => 'Confirmed';

  @override
  String get supplierPaymentColOrderTotal => 'Total';

  @override
  String get supplierPaymentColOrderBalance => 'Balance';

  @override
  String get supplierPaymentColToPay => 'To pay';

  @override
  String supplierPaymentRowAboveBalance(String balance) {
    return 'It can\'t be more than the balance, $balance.';
  }

  @override
  String supplierPaymentFooterNormal(String applied, String left) {
    return 'Applied $applied · Left as credit $left';
  }

  @override
  String get supplierPaymentFooterAboveAmount =>
      'What you\'re applying is more than the payment amount.';

  @override
  String get supplierPaymentFooterAboveCredit =>
      'What you\'re applying is more than the available credit.';

  @override
  String get supplierPaymentFooterTooMany =>
      'You can apply to at most 50 orders per payment.';

  @override
  String get supplierPaymentNoOpenOrders =>
      'This supplier has no orders to pay. The payment will stay as credit in their favor.';

  @override
  String get supplierPaymentCutoffNotSet =>
      'There is no balance cutoff date yet, so no order accepts payments. The payment will stay as credit in the supplier\'s favor.';

  @override
  String supplierPaymentCashValid(String id) {
    return 'It comes out of your cash register (session $id) with the current date and time. For an expense with no purchase order, use an expense voucher.';
  }

  @override
  String get supplierPaymentUnknownResult =>
      'We don\'t know whether the payment was recorded: the connection was lost. Look for it in Supplier payments before trying again.';

  @override
  String get supplierPaymentApplyTitle => 'Apply payment';

  @override
  String supplierPaymentApplyAvailable(String credit) {
    return 'Available credit: $credit';
  }

  @override
  String get supplierPaymentApplyNoOrders =>
      'This supplier has no orders to pay.';

  @override
  String get supplierPaymentApplySubmit => 'Apply';

  @override
  String get supplierPaymentCancelTitle => 'Cancel payment';

  @override
  String supplierPaymentCancelWithApplications(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count applications ($sum) will be reversed. The payment will be cancelled and this can\'t be undone.',
      one:
          '1 application ($sum) will be reversed. The payment will be cancelled and this can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get supplierPaymentCancelNoApplications =>
      'The payment will be cancelled and this can\'t be undone.';

  @override
  String get supplierPaymentCancelReason => 'Reason';

  @override
  String get supplierPaymentCancelConfirm => 'Cancel payment';

  @override
  String supplierPaymentReverseTarget(String amount, String orderId) {
    return '$amount applied to purchase order #$orderId.';
  }

  @override
  String get supplierPaymentApplyCreditTitle => 'Apply credit';

  @override
  String get supplierPaymentApplyCreditChoose => 'Choose the payment';

  @override
  String supplierPaymentApplyCreditOption(String id, String credit) {
    return 'Payment $id · credit $credit';
  }

  @override
  String get supplierPaymentApplyCreditAmount => 'Amount to apply';

  @override
  String supplierPaymentApplyCreditMax(String max) {
    return 'Maximum $max';
  }

  @override
  String get supplierPaymentOrderSectionTitle => 'Payments';

  @override
  String get supplierPaymentOrderTotal => 'Total';

  @override
  String get supplierPaymentOrderPaid => 'Paid';

  @override
  String get supplierPaymentOrderBalance => 'Balance';

  @override
  String get supplierPaymentOrderBeforeCutoff =>
      'This order was confirmed before balances began; it carries no balance in the system.';

  @override
  String get supplierPaymentOrderNoBalance =>
      'This order carries no balance in the system.';

  @override
  String get supplierPaymentOrderNoCutoff =>
      'There is no balance cutoff date yet; this order carries no balance in the system.';

  @override
  String get supplierPaymentOrderRecord => 'Record payment';

  @override
  String get supplierPaymentOrderApplyCredit => 'Apply credit';

  @override
  String get supplierPaymentColPayment => 'Payment';

  @override
  String get supplierPaymentOrderNoApplications =>
      'This order has no payments applied.';

  @override
  String get supplierPaymentSnackRecorded => 'Payment recorded.';

  @override
  String supplierPaymentSnackApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Payment applied to $count orders.',
      one: 'Payment applied to 1 order.',
    );
    return '$_temp0';
  }

  @override
  String get supplierPaymentSnackReversed => 'Application reversed.';

  @override
  String get supplierPaymentSnackCancelled => 'Payment cancelled.';

  @override
  String get supplierViewPayments => 'View payments';

  @override
  String get apiErrorSupplierPaymentAlreadyCancelled =>
      'This payment was already cancelled.';

  @override
  String get apiErrorSupplierPaymentAmountExceedsBalance =>
      'The amount is more than the purchase order\'s balance. Another payment may have been applied meanwhile.';

  @override
  String get apiErrorSupplierPaymentAmountsExceedCredit =>
      'What you\'re applying is more than the payment\'s available credit.';

  @override
  String get apiErrorSupplierPaymentApplicationAlreadyReversed =>
      'This application was already reversed.';

  @override
  String get apiErrorSupplierPaymentCancelled =>
      'The payment is cancelled and can no longer be applied.';

  @override
  String get apiErrorSupplierPaymentCutoffNotSet =>
      'There is no balance cutoff date yet, so no order accepts payments.';

  @override
  String get apiErrorSupplierPaymentFacilityNotNameable =>
      'You can\'t choose this payment\'s facility.';

  @override
  String get apiErrorSupplierPaymentLegacyNotApplicable =>
      'A payment from the previous system can\'t be applied to orders.';

  @override
  String get apiErrorSupplierPaymentOrderBeforeCutoff =>
      'The order was confirmed before the balance cutoff and accepts no payments.';

  @override
  String get apiErrorSupplierPaymentOrderOtherSupplier =>
      'The purchase order belongs to another supplier.';

  @override
  String get apiErrorSupplierPaymentOrderNotConfirmed =>
      'The purchase order isn\'t confirmed, or is cancelled, so it accepts no payments.';

  @override
  String get supplierPaymentCashNoSession =>
      'To pay in cash you need a cash session opened today.';

  @override
  String get supplierPaymentCashNoSessionLink => 'Go to cash sessions';

  @override
  String supplierPaymentCashStale(String id) {
    return 'Your cash session $id is from an earlier day. Close it to pay in cash.';
  }

  @override
  String get apiErrorEmailNoRecipients =>
      'Choose at least one contact or type an address.';

  @override
  String apiErrorEmailTooManyRecipients(int max) {
    return 'You can send to at most $max recipients.';
  }

  @override
  String get apiErrorEmailContactNotOfParty =>
      'One of the chosen contacts no longer belongs to this customer. Open the dialog again.';

  @override
  String get apiErrorEmailContactNoAddress =>
      'One of the chosen contacts no longer has an email address. Open the dialog again.';

  @override
  String apiResourceReceivable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'receivables',
      one: 'receivable',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderReceivable => 'feminine';

  @override
  String get receivablesMenuTitle => 'Accounts receivable';

  @override
  String get receivablesBackToList => 'Back to Accounts receivable';

  @override
  String get receivableAccountNotFound => 'Customer not found.';

  @override
  String get receivablesScopeAll => 'All facilities';

  @override
  String get receivablesScopeTodayAll =>
      'Balances as of today for all facilities';

  @override
  String receivablesScopeTodayFacility(String name) {
    return 'Balances as of today for facility $name';
  }

  @override
  String receivablesScopeAsOfAll(String date) {
    return 'Balances as of $date for all facilities';
  }

  @override
  String receivablesScopeAsOfFacility(String date, String name) {
    return 'Balances as of $date for facility $name';
  }

  @override
  String get receivablesScopeNoteScoped =>
      'Utilization, available credit and the statement include every facility.';

  @override
  String get receivablesFacilityRefused =>
      'You don\'t have access to that facility. Showing yours.';

  @override
  String get receivablesNoFacility =>
      'Your user has no facility assigned, so receivables can\'t be shown.';

  @override
  String get receivablesEmpty => 'There are no open receivables.';

  @override
  String get receivablesNoOpenOrders =>
      'This customer has no open orders in your scope.';

  @override
  String get receivablesNoPayments => 'No payments to apply.';

  @override
  String get receivablesFilterSort => 'Sort by';

  @override
  String get receivablesSortOwed => 'Highest owed';

  @override
  String get receivablesSortOverdue => 'Highest overdue';

  @override
  String get receivablesSortOldest => 'Oldest order';

  @override
  String get receivablesFilterOverdueOnly => 'Overdue only';

  @override
  String get receivablesFilterCustomer => 'Customer';

  @override
  String get receivablesFilterAgent => 'Agent';

  @override
  String get receivablesFilterFacility => 'Facility';

  @override
  String get receivablesFilterEveryone => 'Everyone';

  @override
  String get receivablesColCustomer => 'Customer';

  @override
  String get receivablesColOwed => 'Owed';

  @override
  String get receivablesColOverdue => 'Overdue';

  @override
  String get receivablesColCurrent => 'Current';

  @override
  String get receivablesColBucket1 => '1–30';

  @override
  String get receivablesColBucket2 => '31–60';

  @override
  String get receivablesColBucket3 => '61–90';

  @override
  String get receivablesColBucket4 => '90+';

  @override
  String get receivablesTileBucket1 => 'Overdue 1–30 days';

  @override
  String get receivablesTileBucket2 => 'Overdue 31–60 days';

  @override
  String get receivablesTileBucket3 => 'Overdue 61–90 days';

  @override
  String get receivablesTileBucket4 => 'Overdue 90+ days';

  @override
  String kpiGroupPosition(int current, int total) {
    return '$current / $total';
  }

  @override
  String kpiGroupPositionLabel(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get receivablesColNet => 'Net';

  @override
  String get receivablesColUtilization => 'Used';

  @override
  String get receivablesColAgent => 'Agent';

  @override
  String get receivablesNoLimit => 'No limit';

  @override
  String get receivablesOverLimit => 'Over the limit';

  @override
  String receivablesAvailableTooltip(String amount) {
    return 'Available $amount';
  }

  @override
  String get receivableCredit => 'Credit';

  @override
  String get receivableCreditLimit => 'Limit';

  @override
  String get receivableCreditDays => 'Credit days';

  @override
  String get receivableAvailable => 'Available';

  @override
  String get receivableOldest => 'Oldest';

  @override
  String get receivableMoreDetails => 'More details';

  @override
  String get receivableLessDetails => 'Fewer details';

  @override
  String get receivableOrdersTitle => 'Open orders';

  @override
  String get receivablePaymentsTitle => 'Payments to apply';

  @override
  String get receivableColFolio => 'Folio';

  @override
  String get receivableColDate => 'Date';

  @override
  String get receivableColDue => 'Due';

  @override
  String get receivableColDays => 'Days';

  @override
  String get receivableColFacility => 'Fac.';

  @override
  String get receivableColSalesperson => 'Salesperson';

  @override
  String get receivableColInvoices => 'Invoices';

  @override
  String get receivableColTotal => 'Total';

  @override
  String get receivableColDeductions => 'Deductions';

  @override
  String get receivableColApplied => 'Applied';

  @override
  String get receivableColBalance => 'Balance';

  @override
  String get receivableColPayment => 'Payment';

  @override
  String get receivableColMethod => 'Method';

  @override
  String get receivableColCurrency => 'Currency';

  @override
  String get receivableColAmount => 'Amount';

  @override
  String get receivableColUnapplied => 'To apply';

  @override
  String receivableDaysCell(int days, String bucket) {
    return '$days ($bucket)';
  }

  @override
  String get receivableApplyPayment => 'Apply payment';

  @override
  String receivableApplyTitle(String folio) {
    return 'Apply payment to $folio';
  }

  @override
  String receivableApplyOrderBalance(String amount) {
    return 'Order balance $amount';
  }

  @override
  String receivableApplyPaymentOption(
    String id,
    String date,
    String method,
    String unapplied,
  ) {
    return '#$id · $date · $method · to apply $unapplied';
  }

  @override
  String get receivableApplyAmount => 'Amount';

  @override
  String receivableApplyMax(String amount) {
    return 'max $amount';
  }

  @override
  String get receivableApplySubmit => 'Apply';

  @override
  String get receivableApplied => 'Payment applied';

  @override
  String get receivableApplyNoPayments =>
      'There\'s no payment in the order\'s currency with anything left to apply.';

  @override
  String get receivableApplyAmountEmpty => 'Enter an amount.';

  @override
  String get receivableApplyAmountNotPositive =>
      'The amount must be more than zero.';

  @override
  String get receivableApplyAmountDecimals => 'Use at most two decimals.';

  @override
  String receivableApplyAmountAboveBalance(String balance) {
    return 'It can\'t exceed the order\'s balance ($balance).';
  }

  @override
  String receivableApplyAmountAboveUnapplied(String unapplied) {
    return 'It can\'t exceed what is left of the payment ($unapplied).';
  }

  @override
  String get receivableStatement => 'Statement';

  @override
  String receivableStatementTitle(String name) {
    return 'Statement · $name';
  }

  @override
  String get receivableEmailAction => 'Send by email';

  @override
  String get statementEmailTitle => 'Send statement';

  @override
  String get statementEmailNoContacts =>
      'This customer has no contacts with an email address.';

  @override
  String get statementEmailContactsUnavailable =>
      'You can\'t see the customer\'s contacts; type the address.';

  @override
  String statementEmailSent(String recipients, String time) {
    return 'Sent to $recipients · $time';
  }

  @override
  String get emailRecipientsContacts => 'Contacts';

  @override
  String get emailRecipientsTyped => 'Other recipients';

  @override
  String get emailRecipientsTypedHint => 'type an address…';

  @override
  String get emailRecipientsAdd => 'Add';

  @override
  String emailRecipientsCount(int count, int max) {
    return '$count of $max recipients';
  }

  @override
  String get emailRecipientsSend => 'Send';

  @override
  String get emailRecipientsNone => 'Choose at least one recipient.';

  @override
  String emailRecipientsTooMany(int max) {
    return 'At most $max recipients.';
  }

  @override
  String get emailRecipientsInvalid => 'Not a valid address.';

  @override
  String get payablesMenuTitle => 'Accounts payable';

  @override
  String get payablesEmpty => 'Nothing is owed to suppliers.';

  @override
  String get payablesCutoffNotSet =>
      'Supplier balances start at go-live. There are none yet.';

  @override
  String payablesCutoffSince(String date) {
    return 'Balances since $date.';
  }

  @override
  String get payablesColSupplier => 'Supplier';

  @override
  String get payablesColOrder => 'Order';

  @override
  String get payablesColReceipts => 'Receipts';

  @override
  String get payablesNoReceipt => 'No receipt';

  @override
  String get payablesFilterSupplier => 'Supplier';

  @override
  String get payablesSortOldest => 'Oldest order';

  @override
  String get payableAccountOrdersTitle => 'Open orders';

  @override
  String get payableAccountPaymentsTitle => 'Payments with credit';

  @override
  String get payableAccountNoPayments => 'No payments with credit.';

  @override
  String get payableAccountNothingOpen => 'This supplier has no open orders.';

  @override
  String get payableAccountNotFound => 'Supplier not found.';

  @override
  String get payableAccountBackToList => 'Back to Accounts payable';

  @override
  String payableApplyOrderBalance(String amount) {
    return 'Order balance $amount';
  }

  @override
  String get payableApplyNoPayments => 'No payment has credit left to apply.';

  @override
  String payableApplyAmountAboveBalance(String balance) {
    return 'It can\'t exceed the order\'s balance ($balance).';
  }

  @override
  String get payableStatementEmailNoContacts =>
      'The supplier has no contacts with an email. Type an address.';

  @override
  String get payableStatementEmailContactsUnavailable =>
      'The supplier\'s contacts aren\'t available. Type an address.';

  @override
  String get crashPanelTitle => 'Something went wrong';

  @override
  String get crashPanelMessage =>
      'This screen hit an unexpected error. Go to home to keep working.';

  @override
  String get crashPanelGoHome => 'Go to home';

  @override
  String get crashPanelReload => 'Reload';

  @override
  String get navAnalyticsGroup => 'Analytics';

  @override
  String get analyticsDashboardTitle => 'Dashboard';

  @override
  String get analyticsReload => 'Refresh the figures';

  @override
  String get analyticsNoFacility =>
      'Your user has no facility assigned, so the dashboard figures can\'t be shown.';

  @override
  String get analyticsPeriodToday => 'Today';

  @override
  String get analyticsPeriodThisWeek => 'This week';

  @override
  String get analyticsPeriodThisMonth => 'This month';

  @override
  String get analyticsPeriodLastMonth => 'Last month';

  @override
  String get analyticsPeriodThisYear => 'This year';

  @override
  String get analyticsPeriodCustom => 'Custom';

  @override
  String get analyticsCompareWith => 'Compare with';

  @override
  String get analyticsComparePrevious => 'Previous period';

  @override
  String get analyticsCompareLastYear => 'Same period last year';

  @override
  String get analyticsBranch => 'Facility';

  @override
  String get analyticsAllBranches => 'All facilities';

  @override
  String analyticsScopeLine(
    String period,
    String comparison,
    String branch,
    String asOf,
  ) {
    return '$period vs $comparison · $branch · As of $asOf';
  }

  @override
  String get analyticsPeriodEndBeforeStart =>
      'The end date is before the start date.';

  @override
  String get analyticsPeriodTooLong =>
      'The period can\'t be longer than five years.';

  @override
  String get analyticsAlertsTitle => 'Alerts';

  @override
  String get analyticsNoAlerts => 'No alerts for this period.';

  @override
  String get analyticsNoData => 'No analytics data for this period.';

  @override
  String analyticsNoDataStockHistory(String date) {
    return 'Stock history starts on $date.';
  }

  @override
  String analyticsSectionFailed(String section) {
    return 'Couldn\'t load $section.';
  }

  @override
  String get analyticsFamilySales => 'Sales';

  @override
  String get analyticsFamilyPayments => 'Collections';

  @override
  String get analyticsFamilyInventory => 'Inventory';

  @override
  String get analyticsFamilyReceivables => 'Receivables';

  @override
  String get analyticsFamilyPayables => 'Payables';

  @override
  String get analyticsFamilyFiscal => 'Fiscal';

  @override
  String get analyticsKpiNetSales => 'Net sales';

  @override
  String get analyticsKpiMarginPct => 'Margin';

  @override
  String get analyticsKpiCostCoverage => 'Cost coverage';

  @override
  String get analyticsKpiOrders => 'Orders';

  @override
  String get analyticsKpiAverageTicket => 'Average ticket';

  @override
  String get analyticsKpiRefunds => 'Refunds';

  @override
  String get analyticsKpiCollected => 'Collected';

  @override
  String get analyticsKpiCollectedToday => 'Collected today';

  @override
  String get analyticsKpiStockValue => 'Stock value';

  @override
  String get analyticsKpiReceivableOverdue => 'Overdue receivables';

  @override
  String get analyticsKpiDso => 'Days sales outstanding';

  @override
  String get analyticsKpiUninvoicedSales => 'Uninvoiced sales';

  @override
  String get analyticsSeriesSalesOverTime => 'Sales over time';

  @override
  String get analyticsSeriesSalesByFacility => 'Sales by facility';

  @override
  String get analyticsSeriesSalesByLabel => 'Sales by label';

  @override
  String get analyticsSeriesSalesByBrand => 'Sales by brand';

  @override
  String get analyticsSeriesTopProducts => 'Top products';

  @override
  String get analyticsSeriesTopCustomers => 'Top customers';

  @override
  String get analyticsSeriesPaymentMix => 'Payment mix';

  @override
  String get analyticsSeriesHeatmap => 'Orders by day and hour';

  @override
  String get analyticsSeriesStockValueByFacility => 'Value by facility';

  @override
  String get analyticsSeriesReceivableOverdueTrend => 'Overdue trend';

  @override
  String get analyticsSeriesTopDebtors => 'Top debtors';

  @override
  String get analyticsSeriesCollectedVsDue => 'Collected vs. overdue';

  @override
  String get analyticsSeriesInvoiceCoverage => 'Invoice coverage';

  @override
  String get analyticsAlertOverdueCreditOrders => 'Overdue credit orders';

  @override
  String get analyticsAlertLinesBelowCost => 'Lines below cost';

  @override
  String get analyticsAlertLinesWithoutCost => 'Lines without cost';

  @override
  String analyticsAlertRefundRate(String branch) {
    return 'Refunds in $branch';
  }

  @override
  String get analyticsAlertStockOuts => 'Out of stock';

  @override
  String get analyticsAlertBelowReorder => 'Below reorder point';

  @override
  String get analyticsAlertDeadStock => 'Dead stock';

  @override
  String get analyticsAlertUncostedStock => 'Stock without cost';

  @override
  String get analyticsAlertPayablesOverdue => 'Payables overdue';

  @override
  String analyticsChangePoints(String value) {
    return '$value pts';
  }

  @override
  String analyticsDays(String value) {
    return '$value days';
  }

  @override
  String get analyticsOthers => 'Others';

  @override
  String analyticsDetailRows(String noun) {
    String _temp0 = intl.Intl.selectLogic(noun, {
      'orders': 'Orders',
      'lines': 'Lines',
      'refunds': 'Refunds',
      'products': 'Products',
      'movements': 'Movements',
      'payments': 'Payments',
      'records': 'Records',
      'other': 'Documents',
    });
    return '$_temp0';
  }

  @override
  String get analyticsDetailAmount => 'Amount';

  @override
  String get analyticsDetailBalance => 'Balance';

  @override
  String get analyticsDetailQuantity => 'Quantity';

  @override
  String get analyticsDetailDiscount => 'Discount';

  @override
  String get analyticsDetailCost => 'Cost';

  @override
  String get analyticsDetailMargin => 'Margin';

  @override
  String get analyticsDetailKindOrders => 'Orders';

  @override
  String get analyticsDetailKindLines => 'Lines';

  @override
  String get analyticsDetailKindRefunds => 'Refunds';

  @override
  String get analyticsDetailKindStock => 'Stock';

  @override
  String analyticsDetailScope(String period, String branch, String vat) {
    return '$period · $branch · $vat';
  }

  @override
  String analyticsDetailAsOfBalance(String date, String branch) {
    return 'As of $date · $branch';
  }

  @override
  String get analyticsVatExcluded => 'Excl. VAT';

  @override
  String get analyticsVatIncluded => 'Incl. VAT';

  @override
  String get analyticsDetailEmpty =>
      'No documents for this period and filters.';

  @override
  String get analyticsDetailEmptyAsOf =>
      'No documents at this date with these filters.';

  @override
  String get analyticsSortBy => 'Sort by';

  @override
  String get analyticsSortDateDesc => 'Date (newest)';

  @override
  String get analyticsSortDateAsc => 'Date (oldest)';

  @override
  String get analyticsSortAmountDesc => 'Amount (highest)';

  @override
  String get analyticsSortAmountAsc => 'Amount (lowest)';

  @override
  String get analyticsSortDocumentDesc => 'Document (desc.)';

  @override
  String get analyticsSortDocumentAsc => 'Document (asc.)';

  @override
  String get analyticsColStockOnHand => 'On hand';

  @override
  String get analyticsColStockReorderPoint => 'Reorder point';

  @override
  String get analyticsColStockSuggested => 'Suggested';

  @override
  String get analyticsColStockLastMovement => 'Last movement';

  @override
  String get analyticsColStockValue => 'Value';

  @override
  String get analyticsColFolio => 'Folio';

  @override
  String get analyticsColDate => 'Date';

  @override
  String get analyticsColCustomer => 'Customer';

  @override
  String get analyticsColSalesperson => 'Salesperson';

  @override
  String get analyticsColProduct => 'Product';

  @override
  String get analyticsColWarehouse => 'Warehouse';

  @override
  String get analyticsDetailNotFound =>
      'This detail was not found. The link is incomplete or not valid.';

  @override
  String get analyticsDetailBackToDashboard => 'Back to the dashboard';

  @override
  String get analyticsExport => 'Export';

  @override
  String analyticsExportTitle(String title) {
    return 'Export “$title”';
  }

  @override
  String get analyticsExportFormat => 'Format';

  @override
  String analyticsExportPdfLimit(String rows, String max) {
    return 'A PDF holds up to $max rows; this list has $rows. Use Excel or CSV.';
  }

  @override
  String analyticsExportPreparing(String format) {
    return 'Preparing $format file…';
  }

  @override
  String get analyticsExportPreparingHint =>
      'You can close this window; we\'ll let you know when it\'s ready.';

  @override
  String analyticsExportReady(String rows) {
    return 'File ready · $rows rows';
  }

  @override
  String analyticsExportAvailableUntil(String date) {
    return 'Available until $date';
  }

  @override
  String get analyticsExportFailed => 'The file couldn\'t be generated.';

  @override
  String get analyticsExportAgain => 'Export again';

  @override
  String analyticsExportNoticeReady(String title) {
    return 'File ready: “$title”';
  }

  @override
  String analyticsExportNoticeFailed(String title) {
    return 'Couldn\'t generate “$title”';
  }

  @override
  String get analyticsExportDownload => 'Download';

  @override
  String get analyticsExportSaved => 'File saved.';

  @override
  String analyticsExportSummary(String count, String noun, String scope) {
    String _temp0 = intl.Intl.selectLogic(noun, {
      'orders': 'orders',
      'lines': 'lines',
      'refunds': 'refunds',
      'products': 'products',
      'movements': 'movements',
      'payments': 'payments',
      'records': 'records',
      'other': 'documents',
    });
    return '$count $_temp0 · $scope';
  }

  @override
  String analyticsExportQuerySummary(String count, String scope) {
    return '$count rows · $scope';
  }

  @override
  String get analyticsExportFormatXlsx => 'Excel (XLSX)';

  @override
  String get analyticsExportFormatPdf => 'PDF';

  @override
  String get analyticsExportFormatCsv => 'CSV';

  @override
  String apiErrorAnalyticsPeriodInvalid(String maxDays) {
    return 'The period isn\'t valid: the end date must be after the start date and span at most $maxDays days.';
  }

  @override
  String apiErrorAnalyticsBeforeHistory(String history, String earliest) {
    return 'There is no $history history before $earliest.';
  }

  @override
  String apiErrorAnalyticsPdfTooLarge(String rows, String maxRows) {
    return 'A PDF holds up to $maxRows rows and this list has $rows. Export to Excel or CSV.';
  }

  @override
  String get apiErrorAnalyticsExportNotReady => 'The file isn\'t ready yet.';

  @override
  String apiErrorAnalyticsExportExpired(String expiryTime) {
    return 'The file expired on $expiryTime. Export again.';
  }

  @override
  String get apiErrorAnalyticsExportSourceInvalid =>
      'The export couldn\'t be prepared.';

  @override
  String apiResourceAnalyticsExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exports',
      one: 'export',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderAnalyticsExport => 'feminine';

  @override
  String get analyticsMeasureGrossSales => 'Gross sales';

  @override
  String get analyticsMeasureDiscounts => 'Discounts';

  @override
  String get analyticsMeasureRefunds => 'Refunds';

  @override
  String get analyticsMeasureCreditNotes => 'Credit notes';

  @override
  String get analyticsMeasureNetSales => 'Net sales';

  @override
  String get analyticsMeasureCostedNetSales => 'Net sales with cost';

  @override
  String get analyticsMeasureCostCoverage => 'Cost coverage';

  @override
  String get analyticsMeasureCostOfSales => 'Cost of sales';

  @override
  String get analyticsMeasureGrossMargin => 'Gross profit';

  @override
  String get analyticsMeasureMarginPct => 'Margin %';

  @override
  String get analyticsMeasureUnitsSold => 'Units sold';

  @override
  String get analyticsMeasureUnitsRefunded => 'Units refunded';

  @override
  String get analyticsMeasureUnits => 'Net units';

  @override
  String get analyticsMeasureOrders => 'Orders';

  @override
  String get analyticsMeasureAverageTicket => 'Average ticket';

  @override
  String get analyticsMeasureCollected => 'Collected';

  @override
  String get analyticsMeasureRefundsPaidOut => 'Refunds paid out';

  @override
  String get analyticsMeasureStoreCreditIssued => 'Store credit issued';

  @override
  String get analyticsMeasurePayments => 'Payments';

  @override
  String get analyticsMeasureOnHand => 'On hand';

  @override
  String get analyticsMeasureReserved => 'Reserved';

  @override
  String get analyticsMeasureAvailable => 'Available';

  @override
  String get analyticsMeasureInTransit => 'In transit';

  @override
  String get analyticsMeasureStockValue => 'Stock value';

  @override
  String get analyticsMeasureStockCostCoverage => 'Stock cost coverage';

  @override
  String get analyticsMeasureUncostedQuantity => 'Uncosted quantity';

  @override
  String get analyticsMeasureUnitsIn => 'Units in';

  @override
  String get analyticsMeasureUnitsOut => 'Units out';

  @override
  String get analyticsMeasureUnitsInValue => 'Units in value';

  @override
  String get analyticsMeasureUnitsOutValue => 'Units out value';

  @override
  String get analyticsMeasureMovementDocuments => 'Movement documents';

  @override
  String get analyticsMeasureSalesVelocity => 'Sales velocity';

  @override
  String get analyticsMeasureDaysOfCover => 'Days of cover';

  @override
  String get analyticsMeasureStockOutPairs => 'Stock-out pairs';

  @override
  String get analyticsMeasureBelowReorderPairs => 'Pairs below reorder point';

  @override
  String get analyticsMeasureSuggestedQuantity => 'Suggested quantity';

  @override
  String get analyticsMeasureDeadStockQuantity => 'Dead stock quantity';

  @override
  String get analyticsMeasureDeadStockValue => 'Dead stock value';

  @override
  String get analyticsMeasureSlowStockQuantity => 'Slow stock quantity';

  @override
  String get analyticsMeasureSlowStockValue => 'Slow stock value';

  @override
  String get analyticsMeasureTurnover => 'Turnover';

  @override
  String get analyticsMeasureDaysOfInventory => 'Days of inventory';

  @override
  String get analyticsMeasureReceivable => 'Receivable';

  @override
  String get analyticsMeasureReceivableCurrent => 'Current receivable';

  @override
  String get analyticsMeasureReceivableOverdue => 'Overdue receivable';

  @override
  String get analyticsMeasureOpenOrders => 'Open orders';

  @override
  String get analyticsMeasureCreditSales => 'Credit sales';

  @override
  String get analyticsMeasureCollectedOnCredit => 'Collected on credit';

  @override
  String get analyticsMeasureDueInPeriod => 'Due in period';

  @override
  String get analyticsMeasureDueCollected => 'Due collected';

  @override
  String get analyticsMeasureDso => 'Days sales outstanding (DSO)';

  @override
  String get analyticsMeasureCei => 'Collection effectiveness (CEI)';

  @override
  String get analyticsMeasureCreditLimit => 'Credit limit';

  @override
  String get analyticsMeasureCreditUtilization => 'Credit utilization';

  @override
  String get analyticsMeasurePayable => 'Payable';

  @override
  String get analyticsMeasurePayableCurrent => 'Current payable';

  @override
  String get analyticsMeasurePayableOverdue => 'Overdue payable';

  @override
  String get analyticsMeasureOpenPurchaseOrders => 'Open purchase orders';

  @override
  String get analyticsMeasureCommission => 'Commission';

  @override
  String get analyticsMeasureCommissionBase => 'Commission base';

  @override
  String get analyticsMeasureCommissionLines => 'Commission lines';

  @override
  String get analyticsMeasureInvoiced => 'Invoiced';

  @override
  String get analyticsMeasureInvoices => 'Invoices';

  @override
  String get analyticsMeasureStandaloneInvoiced => 'Standalone invoiced';

  @override
  String get analyticsMeasurePaymentReceipts => 'Payment receipts';

  @override
  String get analyticsMeasureOutputVat => 'Output VAT';

  @override
  String get analyticsMeasureInvoicedSales => 'Invoiced sales';

  @override
  String get analyticsMeasureUninvoicedSales => 'Uninvoiced sales';

  @override
  String get analyticsMeasureInvoiceCoverage => 'Invoice coverage';

  @override
  String get analyticsMeasureInvoicingLag => 'Invoicing lag';

  @override
  String get analyticsMeasureFiscalDocuments => 'Fiscal documents';

  @override
  String get analyticsMeasureCredited => 'Credited';

  @override
  String get analyticsMeasurePurchases => 'Purchases';

  @override
  String get analyticsMeasurePurchaseQuantity => 'Purchased quantity';

  @override
  String get analyticsMeasureReceivedQuantity => 'Received quantity';

  @override
  String get analyticsMeasurePurchaseOrders => 'Purchase orders';

  @override
  String get analyticsMeasureAveragePurchasePrice => 'Average purchase price';

  @override
  String get analyticsMeasureAverageSalePrice => 'Average sale price';

  @override
  String get analyticsMeasurePurchaseSaleSpread => 'Purchase-sale spread';

  @override
  String get analyticsMeasurePurchaseSaleSpreadPct => 'Purchase-sale spread %';

  @override
  String get analyticsDimensionDate => 'Date';

  @override
  String get analyticsDimensionWeekday => 'Weekday';

  @override
  String get analyticsDimensionHour => 'Hour';

  @override
  String get analyticsDimensionFacility => 'Facility';

  @override
  String get analyticsDimensionPointOfSale => 'Point of sale';

  @override
  String get analyticsDimensionSalesperson => 'Salesperson';

  @override
  String get analyticsDimensionCashSession => 'Cash session';

  @override
  String get analyticsDimensionCustomer => 'Customer';

  @override
  String get analyticsDimensionCustomerType => 'Customer type';

  @override
  String get analyticsDimensionProduct => 'Product';

  @override
  String get analyticsDimensionBrand => 'Brand';

  @override
  String get analyticsDimensionModel => 'Model';

  @override
  String get analyticsDimensionLabel => 'Label';

  @override
  String get analyticsDimensionPaymentTerms => 'Payment terms';

  @override
  String get analyticsDimensionPaymentMethod => 'Payment method';

  @override
  String get analyticsDimensionWarehouse => 'Warehouse';

  @override
  String get analyticsDimensionMovementType => 'Movement type';

  @override
  String get analyticsDimensionSupplier => 'Supplier';

  @override
  String get analyticsDimensionAgingBucket => 'Aging bucket';

  @override
  String get analyticsDimensionDueBucket => 'Due bucket';

  @override
  String get analyticsDimensionSalesAgent => 'Sales agent';

  @override
  String get analyticsDimensionCommissionParticipation =>
      'Commission participation';

  @override
  String get analyticsDimensionCommissionStatus => 'Commission status';

  @override
  String get analyticsDimensionIssuer => 'Issuer';

  @override
  String get analyticsDimensionDocumentStatus => 'Document status';

  @override
  String get analyticsDimensionDocumentType => 'Document type';

  @override
  String get analyticsGrainDay => 'Day';

  @override
  String get analyticsGrainWeek => 'Week';

  @override
  String get analyticsGrainMonth => 'Month';

  @override
  String get analyticsGrainQuarter => 'Quarter';

  @override
  String get analyticsGrainYear => 'Year';

  @override
  String get analyticsReportsTitle => 'Reports';

  @override
  String get analyticsOpenInExplore => 'Open in Explore';

  @override
  String get analyticsExploreTitle => 'Explore';

  @override
  String get analyticsPeriodLabel => 'Period';

  @override
  String get analyticsExploreComparison => 'Compare with';

  @override
  String get analyticsExploreNoComparison => 'No comparison';

  @override
  String get analyticsExploreMeasures => 'Measures';

  @override
  String get analyticsExploreSearchMeasures => 'Search measures';

  @override
  String get analyticsExploreMaxMeasures => 'Up to 12 measures';

  @override
  String get analyticsExploreGroupBy => 'Group by';

  @override
  String get analyticsExploreMaxDimensions => 'Up to 3 dimensions';

  @override
  String analyticsExploreDimensionDisabled(String measure, String dimension) {
    return '\"$measure\" can\'t be grouped by \"$dimension\"';
  }

  @override
  String get analyticsExploreGrain => 'Date grouping';

  @override
  String get analyticsExploreFilters => 'Filters';

  @override
  String get analyticsExploreAddFilter => 'Add';

  @override
  String get analyticsExploreSortBy => 'Sort by';

  @override
  String get analyticsExploreSortDefault => 'Default';

  @override
  String analyticsExploreSortAscending(String name) {
    return '$name (ascending)';
  }

  @override
  String analyticsExploreSortDescending(String name) {
    return '$name (descending)';
  }

  @override
  String get analyticsExploreShow => 'Show';

  @override
  String get analyticsExploreTop => 'Top';

  @override
  String get analyticsExploreTopHint => 'All rows';

  @override
  String get analyticsExploreOthers => 'Group the rest into \"Others\"';

  @override
  String get analyticsExploreAmounts => 'Amounts';

  @override
  String get analyticsExploreStockOptions => 'Inventory options';

  @override
  String get analyticsExploreStockVelocityDays => 'Days for sales velocity';

  @override
  String get analyticsExploreStockDeadDays => 'Days without movement';

  @override
  String get analyticsExploreStockSlowCoverDays => 'Slow-moving cover days';

  @override
  String get analyticsExploreStockLeadDays => 'Lead time days';

  @override
  String get analyticsExploreStockCoverDays => 'Cover days';

  @override
  String get analyticsExploreStockDefault => 'Default';

  @override
  String analyticsExploreBoundsHint(int min, int max) {
    return 'Between $min and $max; empty uses the default';
  }

  @override
  String analyticsExploreBoundsError(int min, int max) {
    return 'Enter a number between $min and $max.';
  }

  @override
  String get analyticsFamilyCost => 'Cost and margin';

  @override
  String get analyticsFamilyCommissions => 'Commissions';

  @override
  String get analyticsFamilyPurchases => 'Purchases';

  @override
  String get analyticsExploreSummary => 'Definition';

  @override
  String analyticsExploreDefinitionTop(int count) {
    return 'First $count';
  }

  @override
  String analyticsExploreDefinitionTopOthers(int count) {
    return 'First $count + Others';
  }

  @override
  String analyticsExploreSummaryBy(String measures, String dimensions) {
    return '$measures by $dimensions';
  }

  @override
  String get analyticsExploreApply => 'Apply';

  @override
  String get analyticsExploreClear => 'Clear';

  @override
  String get analyticsExploreViewChartTable => 'Chart and table';

  @override
  String get analyticsExploreViewTable => 'Table only';

  @override
  String get analyticsExploreViewHeatmap => 'Heatmap';

  @override
  String get analyticsExploreNoChart => 'No chart fits this combination.';

  @override
  String get analyticsExploreHeatmapOneMeasure =>
      'The heatmap needs a single measure.';

  @override
  String get analyticsExploreBarCurrent => 'Current period';

  @override
  String get analyticsExploreBarPrevious => 'Previous period';

  @override
  String get analyticsExploreBarLastYear => 'Same period last year';

  @override
  String analyticsExploreBarsLargest(int shown, int total) {
    return 'Showing the $shown largest bars of $total. The table has every row.';
  }

  @override
  String analyticsExploreBarsFirst(int shown, int total) {
    return 'Showing the first $shown rows of $total, in the table\'s order.';
  }

  @override
  String get analyticsWeekdayMonday => 'Monday';

  @override
  String get analyticsWeekdayTuesday => 'Tuesday';

  @override
  String get analyticsWeekdayWednesday => 'Wednesday';

  @override
  String get analyticsWeekdayThursday => 'Thursday';

  @override
  String get analyticsWeekdayFriday => 'Friday';

  @override
  String get analyticsWeekdaySaturday => 'Saturday';

  @override
  String get analyticsWeekdaySunday => 'Sunday';

  @override
  String analyticsExploreScopeComputed(String date) {
    return 'Computed $date';
  }

  @override
  String get analyticsExploreTotal => 'Total';

  @override
  String get analyticsExploreNoValue => 'No value';

  @override
  String analyticsExploreColumnPart(String measure, String part) {
    return '$measure · $part';
  }

  @override
  String get analyticsExploreColumnShare => '% of total';

  @override
  String get analyticsExploreColumnComparison => 'comparison';

  @override
  String get analyticsExploreColumnChange => 'change';

  @override
  String analyticsExploreNoteDropped(String items) {
    return 'Removed from the definition what you can\'t see or no longer exists: $items.';
  }

  @override
  String get analyticsExploreNoteClamped =>
      'The period was adjusted to the allowed range.';

  @override
  String get analyticsExploreNoteOverlap =>
      'One document counts in several rows, so the rows can add up to more than the total.';

  @override
  String analyticsDetailCostCoverage(String coverage) {
    return 'Cost and margin cover $coverage of the amount: the rest has no recorded cost.';
  }

  @override
  String analyticsExploreNoteCoverage(String coverage) {
    return 'Cost coverage: $coverage.';
  }

  @override
  String get analyticsExploreNoteCoverageLink => 'View lines without cost';

  @override
  String get analyticsExploreNoteGrain =>
      'Commissions are calculated by month; the monthly answer is shown.';

  @override
  String analyticsExploreDroppedMeasures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measures',
      one: '1 measure',
    );
    return '$_temp0';
  }

  @override
  String analyticsExploreDroppedDimensions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groupings',
      one: '1 grouping',
    );
    return '$_temp0';
  }

  @override
  String analyticsExploreDroppedFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '1 filter',
    );
    return '$_temp0';
  }

  @override
  String analyticsExploreScopeVatOf(String vat, String measures) {
    return '$vat ($measures)';
  }

  @override
  String analyticsExploreScopeComparison(String period) {
    return 'vs $period';
  }

  @override
  String get analyticsExploreEmptyDefinition => 'Choose at least one measure';

  @override
  String analyticsExploreNeedsChoice(String choice) {
    return 'This report needs $choice';
  }

  @override
  String get analyticsExploreNeedCustomer => 'a customer';

  @override
  String get analyticsExploreNeedSalesperson => 'a salesperson';

  @override
  String get analyticsExploreEmptyResult => 'No data in the period';

  @override
  String get analyticsExploreNoMeasures => 'You have no measures available';

  @override
  String get analyticsExploreRetry => 'Retry';

  @override
  String get analyticsExploreExport => 'Export…';

  @override
  String get analyticsReportsGroupSales => 'Sales';

  @override
  String get analyticsReportsGroupProducts => 'Sales by product';

  @override
  String get analyticsReportsGroupProfit => 'Profit and best sellers';

  @override
  String get analyticsReportsSearchHint => 'Search reports';

  @override
  String analyticsReportsNoMatch(String query) {
    return 'No report matches \"$query\"';
  }

  @override
  String get analyticsReportsNone => 'You have no reports available';

  @override
  String get analyticsReportSalesByDay => 'Sales summary by day';

  @override
  String get analyticsReportSalesByMonth => 'Sales summary by month';

  @override
  String get analyticsReportSalesByCustomer => 'Sales by customer';

  @override
  String get analyticsReportSalesBySalesperson => 'Sales by salesperson';

  @override
  String get analyticsReportSalesRefundsBySalesperson =>
      'Sales and refunds by salesperson';

  @override
  String get analyticsReportOrdersOfCustomerOrSalesperson =>
      'Orders of a customer or salesperson';

  @override
  String get analyticsReportLinesSold => 'Lines sold';

  @override
  String get analyticsReportSalesByProduct => 'Sales by product';

  @override
  String get analyticsReportSalesByBrand => 'Sales by brand';

  @override
  String get analyticsReportSalesByModel => 'Sales by model';

  @override
  String get analyticsReportSalesByLabel => 'Sales by label';

  @override
  String get analyticsReportProductsBySalesperson => 'Products by salesperson';

  @override
  String get analyticsReportLabelsBySalesperson => 'Labels by salesperson';

  @override
  String get analyticsReportBrandsBySalesperson => 'Brands by salesperson';

  @override
  String get analyticsReportModelsBySalesperson => 'Models by salesperson';

  @override
  String get analyticsReportUnitsSoldRefundedNet =>
      'Units sold, refunded and net';

  @override
  String get analyticsReportProfitByCustomer => 'Profit by customer';

  @override
  String get analyticsReportProfitBySalesperson => 'Profit by salesperson';

  @override
  String get analyticsReportProfitByProduct => 'Profit by product';

  @override
  String get analyticsReportLowestProfitCustomers =>
      'Customers with the lowest profit';

  @override
  String get analyticsReportLowestProfitProducts =>
      'Products with the lowest profit';

  @override
  String get analyticsReportBestSellersOfCustomer =>
      'Best sellers of a customer';

  @override
  String get analyticsReportBestSellersOfSalesperson =>
      'Best sellers of a salesperson';

  @override
  String get analyticsReportsChoiceTitle =>
      'Orders of a customer or salesperson';

  @override
  String get analyticsReportsChoiceCustomer => 'Customer';

  @override
  String get analyticsReportsChoiceSalesperson => 'Salesperson';

  @override
  String get analyticsReportsChoiceConfirm => 'View orders';

  @override
  String apiErrorAnalyticsTooManyDimensions(String max, String given) {
    return 'You can group by at most $max dimensions.';
  }

  @override
  String apiErrorAnalyticsDimensionNotApplicable(
    String measure,
    String dimension,
  ) {
    return '\"$measure\" can\'t be grouped or filtered by \"$dimension\".';
  }

  @override
  String apiErrorAnalyticsSortInvalid(String sort) {
    return 'Can\'t sort by \"$sort\".';
  }

  @override
  String get apiErrorAnalyticsPeriodNotMonthEnd =>
      'This measure needs a period from the 1st to a month end or today.';

  @override
  String get apiErrorAnalyticsStockOptionsInvalid =>
      'The inventory options aren\'t valid.';

  @override
  String get inventoryStockColumnCoverage => 'Cover';

  @override
  String get inventoryStockWarehouseAll => 'All warehouses';

  @override
  String get inventoryStockFilterAsOf => 'As of';

  @override
  String get inventoryStockFilterProduct => 'Product';

  @override
  String get inventoryStockViewAll => 'All';

  @override
  String get inventoryStockViewReorder => 'To restock';

  @override
  String get inventoryStockViewStockOut => 'Out of stock';

  @override
  String get inventoryStockViewDead => 'No movement';

  @override
  String get inventoryStockViewSlow => 'Slow';

  @override
  String get inventoryStockViewUncosted => 'No cost';

  @override
  String inventoryStockViewWithCount(String label, String count) {
    return '$label $count';
  }

  @override
  String get inventoryStockKpiValue => 'Value at cost';

  @override
  String get inventoryStockKpiUncosted => 'No cost';

  @override
  String inventoryStockKpiUncostedCount(String n) {
    return '$n products';
  }

  @override
  String get inventoryStockKpiTurnover => 'Turnover (annual)';

  @override
  String inventoryStockScope(String date) {
    return 'As of $date · values at current cost';
  }

  @override
  String inventoryStockTotalRow(String n) {
    return 'Total · $n products';
  }

  @override
  String inventoryStockToReorder(String n) {
    return '$n to order';
  }

  @override
  String inventoryStockCoverDays(String n) {
    return '$n days';
  }

  @override
  String get inventoryStockCoverStockOut => 'Out of stock';

  @override
  String inventoryStockCoverSlow(String n) {
    return '$n days · slow';
  }

  @override
  String get inventoryStockNoCost => 'No cost';

  @override
  String get inventoryStockViewEmpty => 'There are no products in this view.';

  @override
  String get inventoryStockParameters =>
      'Parameters (velocity, cover, delivery)…';

  @override
  String get inventoryKardexSummaryUnitCost => 'Current unit cost';

  @override
  String get inventoryKardexColumnBalanceValue => 'Balance value';

  @override
  String get analyticsReportsGroupInventory => 'Inventory';

  @override
  String get analyticsReportStockValued => 'Valued stock';

  @override
  String get analyticsReportStockReorder => 'To restock';

  @override
  String get analyticsReportStockOut => 'Out of stock';

  @override
  String get analyticsReportStockDead => 'No movement';

  @override
  String get analyticsReportStockSlow => 'Slow movers';

  @override
  String get analyticsReportInventoryTurnover => 'Inventory turnover';

  @override
  String get analyticsReportMovementsSummary => 'Movements summary';

  @override
  String inventoryKardexDocumentRef(String type, String number) {
    return '$type $number';
  }

  @override
  String get analyticsDetailKindMovements => 'Movements';

  @override
  String get receivablesCollectionPeriod => 'Collection period';

  @override
  String receivablesCollectionLastMonth(String mes) {
    return 'Last month ($mes)';
  }

  @override
  String receivablesCollectionThisMonth(String fecha) {
    return 'This month (to $fecha)';
  }

  @override
  String receivablesCollectionLastN(int n) {
    return 'Last $n months';
  }

  @override
  String receivablesKpiDso(String periodo) {
    return 'DSO · $periodo';
  }

  @override
  String receivablesKpiCei(String periodo) {
    return 'CEI · $periodo';
  }

  @override
  String get receivablesKpiDue => 'Due in the period';

  @override
  String get receivablesKpiDueCollected => 'Collected of what was due';

  @override
  String get receivablesKpiCreditSales => 'Credit sales';

  @override
  String receivablesKpiDays(int n) {
    return '$n days';
  }

  @override
  String receivablesKpiDaysChange(String n) {
    return '$n days vs previous period';
  }

  @override
  String receivablesKpiPointsChange(String n) {
    return '$n pts vs previous period';
  }

  @override
  String get receivablesKpiDsoNull => 'No credit sales in the period';

  @override
  String get receivablesKpiRetry => 'Could not load. Tap to retry.';

  @override
  String receivablesKpiDsoTooltip(String desde, String hasta) {
    return '$desde – $hasta. Average days a credit sale takes to be collected.';
  }

  @override
  String receivablesKpiCeiTooltip(String desde, String hasta) {
    return '$desde – $hasta. Share collected of what could be collected in the period: the opening balance plus credit sales, less what is not due yet.';
  }

  @override
  String get receivablesBalance => 'Balance';

  @override
  String get receivablesRange30 => '1–30 days';

  @override
  String get receivablesRange60 => '31–60 days';

  @override
  String get receivablesRange90 => '61–90 days';

  @override
  String get receivablesRangeOver90 => 'Over 90 days';

  @override
  String get receivablesDue7 => 'Due in 1–7 days';

  @override
  String get receivablesDue30 => 'Due in 8–30 days';

  @override
  String get receivablesDue60 => 'Due in 31–60 days';

  @override
  String get receivablesDueOver60 => 'Due in over 60 days';

  @override
  String get analyticsNoAgent => 'No agent';

  @override
  String receivablesDetailTitle(String fecha) {
    return 'Open receivables at $fecha';
  }

  @override
  String get receivablesDetailColDueDate => 'Due date';

  @override
  String get receivablesDetailColDaysOverdue => 'Days overdue';

  @override
  String get receivablesDetailColRange => 'Range';

  @override
  String get customer360Title => 'Customer 360';

  @override
  String get customer360ViewAnalytics => 'View analysis';

  @override
  String customer360AmountChange(String amount) {
    return '$amount vs previous period';
  }

  @override
  String get customer360OpenAccount => 'View customer\'s receivables';

  @override
  String customer360Subline(String codigo, int n) {
    return '$codigo · Credit $n days';
  }

  @override
  String customer360ScopeLine(String desde, String hasta) {
    return '$desde – $hasta';
  }

  @override
  String get customer360KpiCollected => 'Payments received';

  @override
  String get customer360KpiMargin => 'Margin';

  @override
  String customer360MarginCoverage(String coverage) {
    return 'On $coverage of sales';
  }

  @override
  String get customer360MarginCoverageTooltip =>
      'Only counts sales with a recorded cost.';

  @override
  String get customer360KpiLastPurchase => 'Last purchase';

  @override
  String get customer360KpiOrdersPerMonth => 'Orders per month';

  @override
  String get customer360NoPurchases => 'No purchases';

  @override
  String get customer360TopEmpty => 'No purchases in the period';

  @override
  String get customer360Aging => 'Balance aging (today)';

  @override
  String get customer360TopProducts => 'Most purchased products';

  @override
  String get customer360Credit => 'Credit';

  @override
  String get customer360BalanceToday => 'Balance as of today';

  @override
  String get customer360CompanyWide => 'Limit and use across the whole company';

  @override
  String get customer360NotFound => 'Customer not found';

  @override
  String get customer360PeriodLast12 => 'Last 12 months';

  @override
  String get analyticsReportsGroupCobranza => 'Customers and collections';

  @override
  String get analyticsReportReceivablesAging => 'Receivables by aging';

  @override
  String get analyticsReportCollectionPerformance => 'Collection performance';

  @override
  String get analyticsReportReceivablesMonthEnd => 'Receivables at month end';

  @override
  String get analyticsReportCreditCollectionByMonth =>
      'Credit sales and collections by month';

  @override
  String analyticsHistoryMissing(String dates) {
    return 'No balances were recorded at the close of $dates. What depends on them is empty because data is missing, not because nothing is owed.';
  }

  @override
  String get analyticsExploreReceivables2025Note =>
      '2025 closings may understate the balance';

  @override
  String get paymentsSummaryBy => 'Summary by';

  @override
  String get paymentsSummaryByMethod => 'Payment method';

  @override
  String get paymentsSummaryByFacility => 'Facility';

  @override
  String get paymentsKpiRefundsPaidOut => 'Refunds paid out';

  @override
  String paymentsSummaryRowCount(String count) {
    return '$count payments';
  }

  @override
  String get paymentsSummaryOthers => 'Others';

  @override
  String get paymentsSummaryNoValue => 'No value';

  @override
  String get paymentsSummaryNeedsPeriod => 'Choose a period to see the summary';

  @override
  String get paymentsSummaryCaption =>
      'Counts the money received, as the cash cut does.';

  @override
  String paymentsSummaryNotApplied(String filters) {
    return 'Not applied: $filters.';
  }

  @override
  String get paymentsSummaryFilterVerified => 'Verification';

  @override
  String get paymentsSummaryFilterSearch => 'search';

  @override
  String get paymentsSummaryBranchOnly => 'Your facility only.';

  @override
  String get paymentsSummaryFailed => 'Could not load the summary.';

  @override
  String get analyticsDetailKindPayments => 'Payments';

  @override
  String get analyticsDetailKindPaymentsCollected => 'Payments collected';

  @override
  String get analyticsDetailKindRefundsPaidOut => 'Refunds paid out';

  @override
  String get analyticsDetailKindStoreCredit => 'Store credit issued';

  @override
  String get analyticsDownloadsMenu => 'CSV downloads';

  @override
  String get analyticsDownloadsSubtitle =>
      'Complete data for accounting or BI.';

  @override
  String get analyticsDownloadsPeriod => 'Period';

  @override
  String get analyticsDownloadsSales => 'Sales';

  @override
  String get analyticsDownloadsPayments => 'Payments';

  @override
  String get analyticsDownloadsPurchases => 'Purchases';

  @override
  String get analyticsDownloadsSalesHint =>
      'Sales lines: order, date, facility, customer, salesperson, product, quantity and amount.';

  @override
  String get analyticsDownloadsPaymentsHint =>
      'Customer payments: number, date, facility, customer, salesperson, payment method and amount.';

  @override
  String get analyticsDownloadsPurchasesHint =>
      'Purchase order lines: date, facility, warehouse, product, quantity and amount.';

  @override
  String get analyticsDownloadsButton => 'Download CSV';

  @override
  String get analyticsDownloadsPreparing =>
      'Being prepared; it will appear under Recent exports.';

  @override
  String analyticsDownloadsNote(String rows) {
    return 'Up to $rows rows downloads at once. Larger: prepared in the background (24 hours, only for you).';
  }

  @override
  String get analyticsDownloadsRecent => 'Recent exports';

  @override
  String get analyticsDownloadsColFile => 'File';

  @override
  String get analyticsDownloadsColRows => 'Rows';

  @override
  String get analyticsDownloadsColStatus => 'Status';

  @override
  String get analyticsDownloadsColUntil => 'Available until';

  @override
  String get analyticsExportStatusPreparing => 'Preparing';

  @override
  String get analyticsExportStatusReady => 'Ready';

  @override
  String get analyticsExportStatusExpired => 'Expired';

  @override
  String get analyticsExportStatusFailed => 'Failed';

  @override
  String get analyticsDownloadsRepeat => 'Repeat';

  @override
  String get analyticsDownloadsRecentCaption =>
      'Kept for 24 hours, only for you. Showing this session\'s exports.';

  @override
  String get analyticsDownloadsRecentEmpty => 'No exports in this session yet.';

  @override
  String get analyticsDownloadsNoFiles => 'You don\'t have access to any file.';

  @override
  String get analyticsReportsGroupPayments => 'Payments received';

  @override
  String get analyticsReportsGroupDownloads => 'Downloads';

  @override
  String get analyticsReportPaymentsReceived => 'Payments received';

  @override
  String get analyticsReportPaymentsSummary =>
      'Summary by payment method and facility';

  @override
  String get analyticsReportCsvDownloads =>
      'Sales, payments and purchases as CSV';

  @override
  String get commissionProvisional => 'Provisional';

  @override
  String get commissionGroupBy => 'Group by';

  @override
  String get commissionColumnBase => 'Base';

  @override
  String get commissionColumnItems => 'Lines';

  @override
  String get commissionBranchOnly => 'Only agents of your facility.';

  @override
  String get commissionSeriesTitle => 'Last 6 months';

  @override
  String get commissionSeriesLegend => 'Light = provisional.';

  @override
  String get commissionSeriesNoLines => 'No lines';

  @override
  String get commissionSeriesOpenExplore => 'Open in Explore';

  @override
  String commissionExportScope(String start, String end) {
    return '$start to $end';
  }

  @override
  String get navMyCommissions => 'My commissions';

  @override
  String get myCommissionsTitle => 'My commissions';

  @override
  String get analyticsDetailKindCommissionLines => 'Commission lines';

  @override
  String get analyticsDetailCommissionAgent => 'Agent';

  @override
  String get analyticsDownloadsCommissions => 'Commissions';

  @override
  String get analyticsDownloadsCommissionsHint =>
      'Commission lines of the period: order, product, label, participation, base and commission.';

  @override
  String get analyticsReportsGroupCommissions => 'Commissions';

  @override
  String get analyticsReportCommissionsByAgent => 'Month commissions by agent';

  @override
  String get analyticsReportCommissionsByLabel => 'Commissions by label';

  @override
  String get analyticsReportCommissionsByParticipation =>
      'Commissions by participation';

  @override
  String get analyticsReportCommissionsLastSix =>
      'Commissions of the last 6 months';

  @override
  String get inventoryKardexSummaryOpeningValue => 'Opening value';

  @override
  String get inventoryKardexSummaryClosingValue => 'Closing value';

  @override
  String get inventoryKardexColumnMovementValue => 'Movement value';

  @override
  String get customer360AgingPast => 'Balance aging';

  @override
  String customer360BalanceAt(String date) {
    return 'Balance at $date';
  }

  @override
  String get customer360KpiDaysBetweenOrders => 'Days between orders';

  @override
  String get customer360OwedCompany => 'Balance across the company';

  @override
  String receivablesOwedCompanyTooltip(String amount) {
    return 'Balance across the company $amount';
  }

  @override
  String get receivablesFilterAsOf => 'Balance as of';

  @override
  String get fiscalSuppliersTitle => 'Fiscal and suppliers';

  @override
  String get fiscalInvoicingTitle => 'Invoicing';

  @override
  String get fiscalPurchasesTitle => 'Purchases by supplier';

  @override
  String fiscalScopeLine(String start, String end) {
    return '$start to $end';
  }

  @override
  String get fiscalBranchOnly => 'Your facility only';

  @override
  String get fiscalFilterBranch => 'Facility';

  @override
  String get fiscalFilterIssuer => 'Issuer';

  @override
  String get fiscalFilterAllIssuers => 'All issuers';

  @override
  String get fiscalKpiLag => 'Average lag';

  @override
  String fiscalDays(String value) {
    return '$value days';
  }

  @override
  String get fiscalIssuerCaption =>
      'Uninvoiced sales, coverage and lag cover every issuer; they are not split by issuer.';

  @override
  String get fiscalTypeColumn => 'Type';

  @override
  String get fiscalStatusStamped => 'Stamped';

  @override
  String get fiscalStatusCancelled => 'Cancelled';

  @override
  String get fiscalStatusPending => 'Pending';

  @override
  String get fiscalTotalColumn => 'Total';

  @override
  String get fiscalTypeInvoice => 'Invoice';

  @override
  String get fiscalTypeCreditNote => 'Credit note';

  @override
  String get fiscalTypePaymentReceipt => 'Payment receipt';

  @override
  String get fiscalGroupMonth => 'Month';

  @override
  String get fiscalColPurchases => 'Purchases';

  @override
  String get fiscalColOrders => 'Orders';

  @override
  String get fiscalColOrdered => 'Ordered';

  @override
  String get fiscalColReceived => 'Received';

  @override
  String get fiscalColAvgPurchase => 'Avg. purchase price';

  @override
  String get fiscalColAvgSale => 'Avg. sale price';

  @override
  String get fiscalColSpread => 'Difference';

  @override
  String get fiscalPurchasesTotal => 'Total';

  @override
  String get fiscalPurchasesNote =>
      'Prices before tax. Zero-price lines do not count in the average price.';

  @override
  String get fiscalPurchasesEmpty => 'No purchases in the period';

  @override
  String get fiscalFilterProduct => 'Product';

  @override
  String get fiscalFilterSupplier => 'Supplier';

  @override
  String get fiscalErrorInvoicing => 'Could not load invoicing.';

  @override
  String get fiscalErrorPurchases => 'Could not load purchases.';

  @override
  String get analyticsDownloadsInvoices => 'Invoices';

  @override
  String get analyticsDownloadsInvoicesHint =>
      'Fiscal documents: folio, date, issuer, type, status, UUID, customer, subtotal, VAT and total.';

  @override
  String get analyticsDetailKindInvoices => 'Fiscal documents';

  @override
  String get analyticsDetailKindUninvoicedLines => 'Uninvoiced sales';

  @override
  String get analyticsDetailKindPurchases => 'Purchase lines';

  @override
  String get analyticsColVat => 'VAT';

  @override
  String get analyticsColSold => 'Sold';

  @override
  String get analyticsColInvoicedQuantity => 'Invoiced';

  @override
  String get analyticsColDaysToInvoice => 'Days';

  @override
  String get analyticsColUnitPrice => 'Unit price';

  @override
  String get analyticsColPreviousPrice => 'Previous price';

  @override
  String get analyticsColPriceChange => 'Change';

  @override
  String get fiscalRowStamped => 'Stamped';

  @override
  String get fiscalRowCancelled => 'Cancelled';

  @override
  String get fiscalRowPending => 'Pending';

  @override
  String get fiscalOpenExplore => 'Open in Explore';

  @override
  String get analyticsReportsGroupFiscal => 'Fiscal and suppliers';

  @override
  String get analyticsReportProductsBySupplier => 'Products by supplier';

  @override
  String get analyticsExploreNeedSupplier => 'a supplier';

  @override
  String get fiscalViewProducts => 'View products';

  @override
  String get analyticsReportFiscalMonth => 'Invoicing for the month';

  @override
  String get analyticsReportFiscalDocuments => 'Fiscal documents';

  @override
  String get analyticsReportUninvoicedSales => 'Uninvoiced sales';

  @override
  String get analyticsReportPurchasesBySupplier => 'Purchases by supplier';

  @override
  String get analyticsReportPurchasePriceHistory => 'Purchase price history';

  @override
  String get savedViewsTitle => 'Saved views';

  @override
  String get schedulesTitle => 'Scheduled sends';

  @override
  String get savedViewSaveButton => 'Save view';

  @override
  String get savedViewEditTitle => 'Edit view';

  @override
  String get savedViewCopyTitle => 'Save a copy';

  @override
  String savedViewCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get savedViewNameTaken => 'You already have a view with that name';

  @override
  String get savedViewPeriodLabel => 'Period';

  @override
  String get savedViewDaysLabel => 'Days';

  @override
  String savedViewDaysInvalid(String max) {
    return 'Enter 1 to $max days.';
  }

  @override
  String get savedViewRangeLabel => 'Dates';

  @override
  String get savedViewRangeRequired => 'Choose the dates.';

  @override
  String get savedViewShareLabel => 'Share with';

  @override
  String get savedViewShareHint => 'Search for a user';

  @override
  String get savedViewSaved => 'View saved';

  @override
  String get savedViewUpdated => 'View updated';

  @override
  String get savedViewDeleted => 'View deleted';

  @override
  String get savedViewSeeAction => 'See';

  @override
  String get savedViewPeriodYesterday => 'Yesterday';

  @override
  String get savedViewPeriodThisQuarter => 'This quarter';

  @override
  String get savedViewPeriodLastWeek => 'Last week';

  @override
  String get savedViewPeriodLastQuarter => 'Last quarter';

  @override
  String get savedViewPeriodLastYear => 'Last year';

  @override
  String get savedViewPeriodLastNDays => 'Last N days';

  @override
  String savedViewPeriodLastNDaysValue(String days) {
    return 'Last $days days';
  }

  @override
  String get savedViewPeriodFixed => 'Fixed dates';

  @override
  String savedViewPeriodFixedValue(String start, String end) {
    return '$start to $end';
  }

  @override
  String get savedViewKindReport => 'Report';

  @override
  String get savedViewKindDashboard => 'Dashboard';

  @override
  String get savedViewKindDetail => 'Detail';

  @override
  String get savedViewKindCustomer => 'Customer';

  @override
  String get savedViewsColumnPeriod => 'Period';

  @override
  String get savedViewsColumnOwner => 'Owner';

  @override
  String get savedViewsOwnerMe => 'Me';

  @override
  String get savedViewsSharedChip => 'Shared';

  @override
  String get savedViewsOwnerFacet => 'Owner';

  @override
  String get savedViewsOwnerAll => 'All';

  @override
  String get savedViewsOwnerMine => 'Mine';

  @override
  String get savedViewsOwnerShared => 'Shared with me';

  @override
  String get savedViewsEmpty =>
      'You have no saved views yet. Use Save view in Explore, the Dashboard, the detail or Customer 360.';

  @override
  String get savedViewsFilteredEmpty => 'No view matches the filter.';

  @override
  String get savedViewActionSchedule => 'Schedule a send';

  @override
  String get savedViewActionCopy => 'Save a copy';

  @override
  String get savedViewDeleteTitle => 'Delete view';

  @override
  String savedViewDeleteBody(String name) {
    return 'Delete “$name”? Its scheduled sends will be deleted too.';
  }

  @override
  String savedViewDeleteBodyCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count scheduled sends',
      one: 'Its scheduled send',
    );
    return 'Delete “$name”? $_temp0 will be deleted too.';
  }

  @override
  String savedViewOpening(String name) {
    return 'Opening “$name”…';
  }

  @override
  String get savedViewOpeningGeneric => 'Opening view…';

  @override
  String get savedViewBackToList => 'Back to Saved views';

  @override
  String get savedViewGone => 'The view no longer exists';

  @override
  String get schedulesColumnView => 'View';

  @override
  String get schedulesColumnWhen => 'When';

  @override
  String get schedulesColumnFormat => 'Format';

  @override
  String get schedulesColumnRecipients => 'Recipients';

  @override
  String get schedulesColumnNextRun => 'Next send';

  @override
  String get savedViewShareLater =>
      'To share it, save it first, then edit it in Saved views.';

  @override
  String get savedViewUsersHint =>
      'Only users with access to this view\'s data are listed.';

  @override
  String get savedViewUserSearchFailed => 'Users could not be searched.';

  @override
  String get savedViewProblemPeriod =>
      'This view no longer opens: its period is not valid.';

  @override
  String get savedViewProblemDefinition =>
      'This view no longer opens: it uses data that changed or no longer exists.';

  @override
  String get schedulesColumnLastSend => 'Last send';

  @override
  String schedulesRecipientsOwner(String owner) {
    return 'No recipients: only the owner ($owner) receives it.';
  }

  @override
  String get schedulesColumnActive => 'Active';

  @override
  String schedulesWhenDaily(String time) {
    return 'Daily · $time';
  }

  @override
  String schedulesWhenWeekly(String days, String time) {
    return '$days · $time';
  }

  @override
  String schedulesWhenMonthly(String day, String time) {
    return 'Monthly · day $day · $time';
  }

  @override
  String schedulesListAnd(String front, String last) {
    return '$front and $last';
  }

  @override
  String get schedulesWeekdayMon => 'Mon';

  @override
  String get schedulesWeekdayTue => 'Tue';

  @override
  String get schedulesWeekdayWed => 'Wed';

  @override
  String get schedulesWeekdayThu => 'Thu';

  @override
  String get schedulesWeekdayFri => 'Fri';

  @override
  String get schedulesWeekdaySat => 'Sat';

  @override
  String get schedulesWeekdaySun => 'Sun';

  @override
  String get scheduleStateOn => 'Active';

  @override
  String get scheduleStateOff => 'Paused';

  @override
  String get schedulesActiveFacet => 'Active';

  @override
  String get schedulesActiveAll => 'All';

  @override
  String get schedulesActiveOn => 'Active';

  @override
  String get schedulesActiveOff => 'Paused';

  @override
  String get schedulesEmpty =>
      'There are no scheduled sends yet. Schedule one from Saved views.';

  @override
  String get schedulesFilteredEmpty => 'No send matches the filter.';

  @override
  String get scheduleCreateTitle => 'Schedule a send';

  @override
  String get scheduleEditTitle => 'Edit send';

  @override
  String get scheduleCadenceLabel => 'Frequency';

  @override
  String get scheduleCadenceDaily => 'Daily';

  @override
  String get scheduleCadenceWeekly => 'Weekly';

  @override
  String get scheduleCadenceMonthly => 'Monthly';

  @override
  String get scheduleWeekdaysLabel => 'Days';

  @override
  String get scheduleWeekdayRequired => 'Choose at least one day.';

  @override
  String get scheduleMonthDayLabel => 'Day of the month';

  @override
  String get scheduleMonthDayInvalid => 'Choose a day from 1 to 31.';

  @override
  String get scheduleMonthDayCaption =>
      'If the month is shorter, it is sent on the last day';

  @override
  String get scheduleTimeLabel => 'Time';

  @override
  String get scheduleFormatLabel => 'Format';

  @override
  String get scheduleSubjectLabel => 'Subject';

  @override
  String get scheduleSubjectRequired => 'Enter a subject.';

  @override
  String get scheduleRecipientsLabel => 'Recipients';

  @override
  String get scheduleRecipientsNone =>
      'Without recipients, only you receive it.';

  @override
  String get scheduleEnabledLabel => 'Active';

  @override
  String get scheduleCreated => 'Send scheduled';

  @override
  String get scheduleUpdated => 'Send updated';

  @override
  String get scheduleDeleted => 'Send deleted';

  @override
  String get scheduleGone => 'The scheduled send no longer exists';

  @override
  String get scheduleDeleteTitle => 'Delete send';

  @override
  String scheduleDeleteBody(String view) {
    return 'Delete the send of “$view”? Its history is deleted too.';
  }

  @override
  String get scheduleHistoryColumnDate => 'Date';

  @override
  String get scheduleHistoryColumnOutcome => 'Outcome';

  @override
  String get scheduleHistoryColumnSentTo => 'Sent to';

  @override
  String get scheduleHistoryColumnDropped => 'Skipped';

  @override
  String get scheduleHistoryColumnSize => 'Size';

  @override
  String get scheduleHistoryColumnRows => 'Rows';

  @override
  String get scheduleHistoryColumnReason => 'Reason';

  @override
  String get scheduleOutcomeSent => 'Sent';

  @override
  String get scheduleOutcomeFailed => 'Failed';

  @override
  String get scheduleOutcomeSkipped => 'Skipped';

  @override
  String get scheduleOutcomeRunning => 'Running';

  @override
  String get scheduleHistoryEmpty => 'This send has not run yet';

  @override
  String get scheduleReasonNoRecipients => 'There were no recipients.';

  @override
  String get scheduleReasonTooManyRecipients => 'Too many recipients.';

  @override
  String get scheduleReasonUnknown => 'The send failed.';

  @override
  String fileSizeKb(String value) {
    return '$value KB';
  }

  @override
  String fileSizeMb(String value) {
    return '$value MB';
  }

  @override
  String apiErrorAnalyticsViewInvalid(String field) {
    return 'The view is no longer valid: $field.';
  }

  @override
  String get analyticsViewFieldGeneric => 'its definition';

  @override
  String get analyticsViewFieldMeasures => 'measures';

  @override
  String get analyticsViewFieldDimensions => 'dimensions';

  @override
  String get analyticsViewFieldFilters => 'filters';

  @override
  String get analyticsViewFieldComparison => 'comparison';

  @override
  String get analyticsViewFieldCustomer => 'customer';

  @override
  String get analyticsViewFieldKind => 'kind';

  @override
  String apiErrorAnalyticsRecipientIneligible(String user, String family) {
    return '$user has no access to $family.';
  }

  @override
  String get apiErrorAnalyticsAttachmentTooLarge =>
      'The file is over the limit for sending by email.';

  @override
  String apiResourceAnalyticsView(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'views',
      one: 'view',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderAnalyticsView => 'feminine';

  @override
  String apiResourceAnalyticsSchedule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scheduled sends',
      one: 'scheduled send',
    );
    return '$_temp0';
  }

  @override
  String get apiResourceGenderAnalyticsSchedule => 'masculine';

  @override
  String get savedViewSaveFailed => 'The view could not be saved.';

  @override
  String get savedViewDeleteFailed => 'The view could not be deleted.';

  @override
  String get scheduleSaveFailed => 'The send could not be saved.';

  @override
  String get scheduleDeleteFailed => 'The send could not be deleted.';

  @override
  String get savedViewOpenFailed => 'The view could not be opened.';
}
