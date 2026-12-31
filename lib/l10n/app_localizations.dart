import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Generic required-field validation message
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// Generic ValidationError message shown when no field-level errors are provided
  ///
  /// In en, this message translates to:
  /// **'Please correct the highlighted fields.'**
  String get errorValidationGeneric;

  /// Generic AuthError message
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password.'**
  String get errorAuthGeneric;

  /// Generic NotFoundError message
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorNotFoundGeneric;

  /// Generic ServerError message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again later.'**
  String get errorServerGeneric;

  /// Generic NetworkError message
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errorNetworkGeneric;

  /// UnreadableResponseError message: the server answered, but this version of the app could not read it (mbe-ui#537)
  ///
  /// In en, this message translates to:
  /// **'The app could not read the server\'s answer. You may need to update the app.'**
  String get errorUnreadableResponse;

  /// Generic CreditHoldError message shown when the server sent no detail
  ///
  /// In en, this message translates to:
  /// **'This customer cannot be placed on credit right now.'**
  String get errorCreditHoldGeneric;

  /// No description provided for @viewActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewActionTooltip;

  /// No description provided for @editActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editActionTooltip;

  /// No description provided for @deleteActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteActionTooltip;

  /// No description provided for @moreActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActionsTooltip;

  /// No description provided for @searchButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButtonTooltip;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordLink;

  /// XBE default-branding login screen headline (spec 019 FR-014)
  ///
  /// In en, this message translates to:
  /// **'All your operations, in one place.'**
  String get loginTagline;

  /// XBE default-branding login screen subhead (spec 019 FR-014)
  ///
  /// In en, this message translates to:
  /// **'Catalogs, price lists, and sales for all your facilities, synced in real time.'**
  String get loginSubhead;

  /// No description provided for @changePasswordMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordMenuTitle;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Mictlanix Business Essentials'**
  String get appTitle;

  /// No description provided for @homeMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeMenuTitle;

  /// No description provided for @homeWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcomeMessage;

  /// XBE default-branding dashboard greeting (spec 019 FR-015)
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @usersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersMenuTitle;

  /// No description provided for @userMenuLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get userMenuLogout;

  /// Version of the running app, on the sign-in screen and in the user menu
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @userMenuFacilityFallback.
  ///
  /// In en, this message translates to:
  /// **'Facility {id}'**
  String userMenuFacilityFallback(int id);

  /// No description provided for @userMenuPosFallback.
  ///
  /// In en, this message translates to:
  /// **'POS {id}'**
  String userMenuPosFallback(int id);

  /// No description provided for @userMenuDrawerFallback.
  ///
  /// In en, this message translates to:
  /// **'Drawer {id}'**
  String userMenuDrawerFallback(int id);

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordButton;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get passwordChangedSuccess;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @recoverPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover Password'**
  String get recoverPasswordTitle;

  /// No description provided for @recoveryHelpText.
  ///
  /// In en, this message translates to:
  /// **'Ask your administrator to generate a recovery token for your account, then enter it below along with your new password.'**
  String get recoveryHelpText;

  /// No description provided for @recoveryTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery token'**
  String get recoveryTokenLabel;

  /// No description provided for @setNewPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPasswordButton;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully. You can now sign in.'**
  String get passwordResetSuccess;

  /// User menu entry opening the user settings screen (spec 027 FR-016)
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsMenuTitle;

  /// User settings screen AppBar title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// User settings: appearance control label
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceLabel;

  /// No description provided for @settingsAppearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsAppearanceLight;

  /// No description provided for @settingsAppearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsAppearanceDark;

  /// No description provided for @settingsAppearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsAppearanceSystem;

  /// User settings: text-size control label (spec 027 FR-019)
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSizeLabel;

  /// No description provided for @settingsTextSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsTextSizeSmall;

  /// No description provided for @settingsTextSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsTextSizeNormal;

  /// No description provided for @settingsTextSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsTextSizeLarge;

  /// No description provided for @settingsTextSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get settingsTextSizeExtraLarge;

  /// User settings: language control label (spec 027 FR-018)
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get settingsLanguageSpanish;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get settingsLanguageSystem;

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTitle;

  /// No description provided for @newUserTooltip.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get newUserTooltip;

  /// No description provided for @usersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by username or email'**
  String get usersSearchLabel;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @columnUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get columnUsername;

  /// No description provided for @columnEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get columnEmail;

  /// No description provided for @columnAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get columnAdmin;

  /// No description provided for @columnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get columnStatus;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// Label for the status filter that maps to mbe-api's uniform ?status= query param
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusFilterLabel;

  /// Status filter option that applies no ?status= filter, showing every lifecycle state
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statusFilterAll;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @newProductTooltip.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProductTooltip;

  /// No description provided for @uploadPhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get uploadPhotoButton;

  /// No description provided for @replacePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get replacePhotoButton;

  /// No description provided for @removePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoButton;

  /// No description provided for @productsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code, name, brand, or model'**
  String get productsSearchLabel;

  /// No description provided for @productsStockableFilter.
  ///
  /// In en, this message translates to:
  /// **'Stockable'**
  String get productsStockableFilter;

  /// No description provided for @productsSalableFilter.
  ///
  /// In en, this message translates to:
  /// **'Salable'**
  String get productsSalableFilter;

  /// No description provided for @productsPurchasableFilter.
  ///
  /// In en, this message translates to:
  /// **'Purchasable'**
  String get productsPurchasableFilter;

  /// No description provided for @productsPerishableFilter.
  ///
  /// In en, this message translates to:
  /// **'Perishable'**
  String get productsPerishableFilter;

  /// No description provided for @productsSeriableFilter.
  ///
  /// In en, this message translates to:
  /// **'Seriable'**
  String get productsSeriableFilter;

  /// No description provided for @productsInvoiceableFilter.
  ///
  /// In en, this message translates to:
  /// **'Invoiceable'**
  String get productsInvoiceableFilter;

  /// No description provided for @productsAttributesFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Product attributes'**
  String get productsAttributesFilterLabel;

  /// No description provided for @productsSupplierFilter.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get productsSupplierFilter;

  /// Field label inside the filter drawer's Supplier section — the section already carries the noun as its heading, so the field says what to do (spec 033 US6)
  ///
  /// In en, this message translates to:
  /// **'Search suppliers…'**
  String get productsSupplierSearchHint;

  /// No description provided for @productsLabelFilter.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get productsLabelFilter;

  /// Button on ProductSearchField that opens the Advanced search screen (spec 038 FR-001)
  ///
  /// In en, this message translates to:
  /// **'Advanced search'**
  String get advancedSearchButton;

  /// App bar title of the Advanced search screen (spec 038)
  ///
  /// In en, this message translates to:
  /// **'Advanced search'**
  String get advancedSearchTitle;

  /// Confirm button on the Advanced search screen (spec 038 FR-018), showing the number of selected products
  ///
  /// In en, this message translates to:
  /// **'Add ({count})'**
  String advancedSearchAddButton(int count);

  /// Running count of selected products on the Advanced search screen (spec 038 FR-017)
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String advancedSearchSelectionCount(int count);

  /// Clears every selected product on the Advanced search screen without leaving it (spec 038 FR-017)
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get advancedSearchClearSelection;

  /// Shown beside the disabled confirm action when the Advanced search screen has no sale to return to (spec 038 research R8)
  ///
  /// In en, this message translates to:
  /// **'Open this from a sale to add products'**
  String get advancedSearchNoSaleHint;

  /// Heading above the list of products that could not be priced/added from an Advanced search selection (spec 038 FR-021)
  ///
  /// In en, this message translates to:
  /// **'These products could not be added:'**
  String get advancedSearchSkipped;

  /// Progress text while the Advanced search screen's selection is being priced and added (spec 038 FR-022, SC-005)
  ///
  /// In en, this message translates to:
  /// **'Adding {done} of {total}…'**
  String advancedSearchAdding(int done, int total);

  /// Tooltip on a disabled label filter chip that would return no products if selected
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get labelUnavailableTooltip;

  /// A label filter chip's text when the matching product count is known
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String labelWithCount(String name, int count);

  /// Label/title of the catalog filter panel and its trigger button
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButton;

  /// Tooltip on the filter panel trigger icon button
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTooltip;

  /// Filter panel action that resets every facet filter
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllFilters;

  /// Filter panel primary action that dismisses the panel
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilters;

  /// Shared list `failed` state's retry action (017-ui-consistency-filters US5)
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// Shared list `filteredEmpty` state's clear-filters action (017-ui-consistency-filters US5)
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFiltersButton;

  /// Shared list `filteredEmpty` state's title, shown when a filtered/searched list has zero results
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get filteredEmptyTitle;

  /// Shared list `filteredEmpty` state's subtitle
  ///
  /// In en, this message translates to:
  /// **'Try adjusting or clearing your filters.'**
  String get filteredEmptyMessage;

  /// Shared list `failed` state's title, shown above the mapped ErrorBanner
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list'**
  String get loadErrorTitle;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found.'**
  String get noProductsFound;

  /// No description provided for @columnPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get columnPhoto;

  /// No description provided for @columnCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get columnCode;

  /// No description provided for @copyCodeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCodeTooltip;

  /// No description provided for @codeCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Code copied to clipboard'**
  String get codeCopiedMessage;

  /// No description provided for @columnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnName;

  /// No description provided for @columnBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get columnBrand;

  /// No description provided for @columnUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get columnUnit;

  /// No description provided for @newProductTitle.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProductTitle;

  /// No description provided for @editProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTitle;

  /// No description provided for @viewProductTitle.
  ///
  /// In en, this message translates to:
  /// **'View Product'**
  String get viewProductTitle;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @skuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get skuLabel;

  /// No description provided for @unitOfMeasurementLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit of Measurement'**
  String get unitOfMeasurementLabel;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @satKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'SAT Product/Service Key'**
  String get satKeyLabel;

  /// No description provided for @brandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brandLabel;

  /// No description provided for @modelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelLabel;

  /// No description provided for @barCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barCodeLabel;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Bin Location'**
  String get locationLabel;

  /// No description provided for @taxRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate'**
  String get taxRateLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @commentLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commentLabel;

  /// No description provided for @stockableLabel.
  ///
  /// In en, this message translates to:
  /// **'Stockable'**
  String get stockableLabel;

  /// No description provided for @perishableLabel.
  ///
  /// In en, this message translates to:
  /// **'Perishable'**
  String get perishableLabel;

  /// No description provided for @seriableLabel.
  ///
  /// In en, this message translates to:
  /// **'Seriable'**
  String get seriableLabel;

  /// No description provided for @purchasableLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchasable'**
  String get purchasableLabel;

  /// No description provided for @salableLabel.
  ///
  /// In en, this message translates to:
  /// **'Salable'**
  String get salableLabel;

  /// No description provided for @invoiceableLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoiceable'**
  String get invoiceableLabel;

  /// No description provided for @labelsLabel.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labelsLabel;

  /// No description provided for @deleteProductButton.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProductButton;

  /// No description provided for @deleteProductConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product permanently?'**
  String get deleteProductConfirmTitle;

  /// No description provided for @deleteProductConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete \"{code}\"? This cannot be undone — the product and its history will be removed entirely, not just hidden.'**
  String deleteProductConfirmMessage(String code);

  /// No description provided for @mergeProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge Products'**
  String get mergeProductsTitle;

  /// No description provided for @mergeProductsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Merge products'**
  String get mergeProductsTooltip;

  /// No description provided for @mergeProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get mergeProductLabel;

  /// No description provided for @duplicatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicatedLabel;

  /// No description provided for @mergeButton.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeButton;

  /// No description provided for @mergeBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mergeBackTooltip;

  /// No description provided for @mergeBothRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a product and a duplicate to continue.'**
  String get mergeBothRequiredMessage;

  /// No description provided for @mergeSameProductMessage.
  ///
  /// In en, this message translates to:
  /// **'You can\'t merge a product with itself.'**
  String get mergeSameProductMessage;

  /// No description provided for @mergeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge products permanently?'**
  String get mergeConfirmTitle;

  /// No description provided for @mergeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{canonicalName}\" ({canonicalCode}) is kept.\n\"{duplicateName}\" ({duplicateCode}) is deleted and its history moves to the kept product. This cannot be undone.'**
  String mergeConfirmMessage(
    String canonicalName,
    String canonicalCode,
    String duplicateName,
    String duplicateCode,
  );

  /// No description provided for @mergeConfirmTotalLine.
  ///
  /// In en, this message translates to:
  /// **'Records that will move: {total}.'**
  String mergeConfirmTotalLine(int total);

  /// No description provided for @mergeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Products merged successfully.'**
  String get mergeSuccess;

  /// No description provided for @mergeKeptLabel.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get mergeKeptLabel;

  /// No description provided for @mergeDeletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get mergeDeletedLabel;

  /// No description provided for @mergeSwapTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap which product is kept and which is deleted'**
  String get mergeSwapTooltip;

  /// No description provided for @mergeComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Data comparison'**
  String get mergeComparisonTitle;

  /// No description provided for @mergeComparisonFieldHeader.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get mergeComparisonFieldHeader;

  /// No description provided for @mergeDiffBadge.
  ///
  /// In en, this message translates to:
  /// **'Differs'**
  String get mergeDiffBadge;

  /// No description provided for @mergeAcknowledgeLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand \"{duplicateName}\" will be permanently deleted.'**
  String mergeAcknowledgeLabel(String duplicateName);

  /// No description provided for @mergeFieldId.
  ///
  /// In en, this message translates to:
  /// **'Internal ID'**
  String get mergeFieldId;

  /// No description provided for @mergeFieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get mergeFieldCode;

  /// No description provided for @mergeFieldSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get mergeFieldSku;

  /// No description provided for @mergeFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get mergeFieldModel;

  /// No description provided for @mergeFieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get mergeFieldBrand;

  /// No description provided for @mergeFieldUom.
  ///
  /// In en, this message translates to:
  /// **'Unit of measurement'**
  String get mergeFieldUom;

  /// No description provided for @mergeFieldTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax rate'**
  String get mergeFieldTaxRate;

  /// No description provided for @mergeFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get mergeFieldStatus;

  /// No description provided for @mergeRelatedRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Records attached to the product being deleted'**
  String get mergeRelatedRecordsTitle;

  /// No description provided for @mergeRelatedDestroyedNote.
  ///
  /// In en, this message translates to:
  /// **'deleted, not moved'**
  String get mergeRelatedDestroyedNote;

  /// No description provided for @mergeRelatedTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get mergeRelatedTotalLabel;

  /// No description provided for @mergeCategorySalesOrderDetail.
  ///
  /// In en, this message translates to:
  /// **'Sales order lines'**
  String get mergeCategorySalesOrderDetail;

  /// No description provided for @mergeCategoryPurchaseOrderDetail.
  ///
  /// In en, this message translates to:
  /// **'Purchase order lines'**
  String get mergeCategoryPurchaseOrderDetail;

  /// No description provided for @mergeCategoryInventoryReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'Inventory receipt lines'**
  String get mergeCategoryInventoryReceiptDetail;

  /// No description provided for @mergeCategoryInventoryIssueDetail.
  ///
  /// In en, this message translates to:
  /// **'Inventory issue lines'**
  String get mergeCategoryInventoryIssueDetail;

  /// No description provided for @mergeCategoryInventoryTransferDetail.
  ///
  /// In en, this message translates to:
  /// **'Inventory transfer lines'**
  String get mergeCategoryInventoryTransferDetail;

  /// No description provided for @mergeCategoryLotSerialTracking.
  ///
  /// In en, this message translates to:
  /// **'Lot and serial tracking'**
  String get mergeCategoryLotSerialTracking;

  /// No description provided for @mergeCategoryProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Price lists'**
  String get mergeCategoryProductPrice;

  /// No description provided for @mergeCategoryProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get mergeCategoryProductLabel;

  /// No description provided for @mergeCategoryFiscalDocumentDetail.
  ///
  /// In en, this message translates to:
  /// **'Fiscal document lines'**
  String get mergeCategoryFiscalDocumentDetail;

  /// No description provided for @mergeCategoryCommissionProduct.
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get mergeCategoryCommissionProduct;

  /// No description provided for @mergeCategoryCustomerDiscount.
  ///
  /// In en, this message translates to:
  /// **'Customer discounts'**
  String get mergeCategoryCustomerDiscount;

  /// No description provided for @editUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUserTitle;

  /// No description provided for @viewUserTitle.
  ///
  /// In en, this message translates to:
  /// **'View User'**
  String get viewUserTitle;

  /// No description provided for @newUserTitle.
  ///
  /// In en, this message translates to:
  /// **'New User'**
  String get newUserTitle;

  /// No description provided for @recoverPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get recoverPasswordTooltip;

  /// No description provided for @deleteUserTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete user'**
  String get deleteUserTooltip;

  /// No description provided for @deleteUserConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete user?'**
  String get deleteUserConfirmTitle;

  /// No description provided for @deleteUserConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{userId}\"? This action cannot be undone.'**
  String deleteUserConfirmMessage(String userId);

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @editRecordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to the editable form'**
  String get editRecordTooltip;

  /// No description provided for @viewPricingButton.
  ///
  /// In en, this message translates to:
  /// **'View pricing'**
  String get viewPricingButton;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @employeeIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employeeIdLabel;

  /// No description provided for @administratorLabel.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administratorLabel;

  /// No description provided for @permissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsLabel;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @recoveryTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery Token'**
  String get recoveryTokenTitle;

  /// No description provided for @recoveryExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires: {expiresAt}'**
  String recoveryExpiresAt(String expiresAt);

  /// Username length validation (4–20 chars)
  ///
  /// In en, this message translates to:
  /// **'4–20 characters'**
  String get userIdLengthError;

  /// No description provided for @privilegesModuleColumn.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get privilegesModuleColumn;

  /// Create column header in permissions grid
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get privilegesCreateColumn;

  /// Read column header in permissions grid
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get privilegesReadColumn;

  /// Update column header in permissions grid
  ///
  /// In en, this message translates to:
  /// **'U'**
  String get privilegesUpdateColumn;

  /// Delete column header in permissions grid
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get privilegesDeleteColumn;

  /// Tooltip for Create column in permissions grid
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get privilegesCreateTooltip;

  /// Tooltip for Read column in permissions grid
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get privilegesReadTooltip;

  /// Tooltip for Update column in permissions grid
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get privilegesUpdateTooltip;

  /// Tooltip for Delete column in permissions grid
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get privilegesDeleteTooltip;

  /// No description provided for @productCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get productCodeRequiredError;

  /// No description provided for @productCodeWhitespaceError.
  ///
  /// In en, this message translates to:
  /// **'Code must not contain whitespace.'**
  String get productCodeWhitespaceError;

  /// No description provided for @productCodeTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Code must be at most 25 characters.'**
  String get productCodeTooLongError;

  /// No description provided for @productNameLengthError.
  ///
  /// In en, this message translates to:
  /// **'Name must be between 4 and 250 characters.'**
  String get productNameLengthError;

  /// No description provided for @productUnitRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Unit of measurement is required.'**
  String get productUnitRequiredError;

  /// No description provided for @productBarCodeInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Barcode must be empty or exactly 13 digits.'**
  String get productBarCodeInvalidError;

  /// No description provided for @productPhotoInvalidTypeError.
  ///
  /// In en, this message translates to:
  /// **'Photo must be a JPEG or PNG file.'**
  String get productPhotoInvalidTypeError;

  /// No description provided for @productPhotoTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Photo must be 2 MB or smaller.'**
  String get productPhotoTooLargeError;

  /// No description provided for @productPhotoUploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'The product was saved, but the photo failed to upload. Try again.'**
  String get productPhotoUploadFailedError;

  /// No description provided for @productLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load product.'**
  String get productLoadFailedError;

  /// No description provided for @productCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create product.'**
  String get productCreateFailedError;

  /// No description provided for @productUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update product.'**
  String get productUpdateFailedError;

  /// No description provided for @productDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete product.'**
  String get productDeleteFailedError;

  /// No description provided for @productCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create products.'**
  String get productCreatePermissionDeniedError;

  /// No description provided for @productUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit products.'**
  String get productUpdatePermissionDeniedError;

  /// No description provided for @productDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete products.'**
  String get productDeletePermissionDeniedError;

  /// No description provided for @userEmailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get userEmailRequiredError;

  /// No description provided for @userUsernameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Username is required.'**
  String get userUsernameRequiredError;

  /// No description provided for @userEmployeeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Employee is required.'**
  String get userEmployeeRequiredError;

  /// No description provided for @userLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load user.'**
  String get userLoadFailedError;

  /// No description provided for @userSaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save user.'**
  String get userSaveFailedError;

  /// No description provided for @userDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete user.'**
  String get userDeleteFailedError;

  /// No description provided for @userRecoveryFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate recovery token.'**
  String get userRecoveryFailedError;

  /// No description provided for @priceListsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Price Lists'**
  String get priceListsMenuTitle;

  /// No description provided for @pricingMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricingMenuTitle;

  /// No description provided for @pricingGridHint.
  ///
  /// In en, this message translates to:
  /// **'Click any price to edit · Enter saves and drops down · Tab moves right · Escape cancels'**
  String get pricingGridHint;

  /// No description provided for @pricingGridReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Read-only — your profile has no update right on Pricing.'**
  String get pricingGridReadOnlyHint;

  /// No description provided for @pricingGridColumnsFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Price lists shown'**
  String get pricingGridColumnsFilterLabel;

  /// No description provided for @pricingGridWorklistAll.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get pricingGridWorklistAll;

  /// Pricing grid worklist chip: products with no price on this list (spec 033 US2)
  ///
  /// In en, this message translates to:
  /// **'Missing {priceListName} ({count})'**
  String pricingGridWorklistMissing(String priceListName, int count);

  /// No description provided for @pricingGridColumnActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Column actions'**
  String get pricingGridColumnActionsTooltip;

  /// No description provided for @pricingGridFillDown.
  ///
  /// In en, this message translates to:
  /// **'Fill down from first row'**
  String get pricingGridFillDown;

  /// Pricing grid column action: copy the deployment's cost list into this column (spec 033 FR-013)
  ///
  /// In en, this message translates to:
  /// **'Copy from {costListName}'**
  String pricingGridCopyFromCost(String costListName);

  /// No description provided for @pricingGridAdjustLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjust every shown row by'**
  String get pricingGridAdjustLabel;

  /// No description provided for @pricingGridAdjustApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get pricingGridAdjustApply;

  /// Pricing grid: how many rows a column action changed (spec 033 FR-014)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No prices changed} =1{1 price changed} other{{count} prices changed}}'**
  String pricingGridRowsChanged(int count);

  /// No description provided for @pricingGridColumnActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply the action. No prices changed.'**
  String get pricingGridColumnActionFailed;

  /// No description provided for @pricingGridCellSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get pricingGridCellSaving;

  /// Pricing grid cell tooltip after a stored change (spec 033 FR-022)
  ///
  /// In en, this message translates to:
  /// **'Saved · was {previous}'**
  String pricingGridCellSaved(String previous);

  /// Pricing grid cell tooltip for a cell that had no price before this session (spec 033 FR-022)
  ///
  /// In en, this message translates to:
  /// **'Saved · newly priced'**
  String get pricingGridCellSavedNew;

  /// Pricing grid change-summary bar count (spec 033 FR-023)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 price changed} other{{count} prices changed}}'**
  String pricingGridSummary(int count);

  /// Pricing grid change-summary bar rejected count (spec 033 FR-023)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rejected} other{{count} rejected}}'**
  String pricingGridSummaryRejected(int count);

  /// No description provided for @pricingGridUndoLast.
  ///
  /// In en, this message translates to:
  /// **'Undo last'**
  String get pricingGridUndoLast;

  /// No description provided for @pricingGridRevertAll.
  ///
  /// In en, this message translates to:
  /// **'Revert all'**
  String get pricingGridRevertAll;

  /// Pricing grid summary bar: clears the refused edits without touching the accepted ones (spec 033 FR-023a)
  ///
  /// In en, this message translates to:
  /// **'Dismiss rejected'**
  String get pricingGridDismissRejected;

  /// No description provided for @pricingGridDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard outstanding changes?'**
  String get pricingGridDiscardTitle;

  /// No description provided for @pricingGridDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The undo history and any rejected text will be lost. Prices already saved are unaffected.'**
  String get pricingGridDiscardBody;

  /// No description provided for @pricingGridDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave anyway'**
  String get pricingGridDiscardConfirm;

  /// No description provided for @pricingGridDiscardCancel.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get pricingGridDiscardCancel;

  /// No description provided for @exchangeRatesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rates'**
  String get exchangeRatesMenuTitle;

  /// No description provided for @priceListsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get priceListsSearchLabel;

  /// No description provided for @newPriceListTooltip.
  ///
  /// In en, this message translates to:
  /// **'New price list'**
  String get newPriceListTooltip;

  /// No description provided for @noPriceListsFound.
  ///
  /// In en, this message translates to:
  /// **'No price lists found.'**
  String get noPriceListsFound;

  /// No description provided for @priceListNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get priceListNameLabel;

  /// No description provided for @newPriceListTitle.
  ///
  /// In en, this message translates to:
  /// **'New price list'**
  String get newPriceListTitle;

  /// No description provided for @editPriceListTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit price list'**
  String get editPriceListTitle;

  /// No description provided for @viewPriceListTitle.
  ///
  /// In en, this message translates to:
  /// **'View price list'**
  String get viewPriceListTitle;

  /// No description provided for @deletePriceListButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePriceListButton;

  /// No description provided for @deletePriceListConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete price list?'**
  String get deletePriceListConfirmTitle;

  /// No description provided for @priceListDeleteLead.
  ///
  /// In en, this message translates to:
  /// **'{name} #{id} will be permanently deleted. This cannot be undone.'**
  String priceListDeleteLead(String name, int id);

  /// No description provided for @priceListDeleteRelatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Records attached to this price list'**
  String get priceListDeleteRelatedTitle;

  /// No description provided for @priceListDeleteTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get priceListDeleteTotalLabel;

  /// No description provided for @priceListDeleteTotalCaption.
  ///
  /// In en, this message translates to:
  /// **'Records this deletion touches — not all of them are deleted.'**
  String get priceListDeleteTotalCaption;

  /// No description provided for @priceListDeleteFateDestroyed.
  ///
  /// In en, this message translates to:
  /// **'deleted permanently'**
  String get priceListDeleteFateDestroyed;

  /// No description provided for @priceListDeleteFateMoved.
  ///
  /// In en, this message translates to:
  /// **'moved to the replacement'**
  String get priceListDeleteFateMoved;

  /// No description provided for @priceListDeleteFateBlocking.
  ///
  /// In en, this message translates to:
  /// **'blocks deletion — clear these first'**
  String get priceListDeleteFateBlocking;

  /// No description provided for @priceListDeleteCategoryProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Product prices'**
  String get priceListDeleteCategoryProductPrice;

  /// No description provided for @priceListDeleteCategoryCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get priceListDeleteCategoryCustomer;

  /// No description provided for @priceListDeleteViewCustomers.
  ///
  /// In en, this message translates to:
  /// **'View customers'**
  String get priceListDeleteViewCustomers;

  /// No description provided for @priceListDeleteCleanNote.
  ///
  /// In en, this message translates to:
  /// **'No prices and no customers depend on this list.'**
  String get priceListDeleteCleanNote;

  /// No description provided for @priceListDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get priceListDeleteConfirm;

  /// No description provided for @priceListDeleteConfirmPrices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete list and 1 price} other{Delete list and {formatted} prices}}'**
  String priceListDeleteConfirmPrices(int count, String formatted);

  /// No description provided for @priceListDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Price list deleted.'**
  String get priceListDeletedMessage;

  /// No description provided for @priceListDeleteReplacementLabel.
  ///
  /// In en, this message translates to:
  /// **'Replacement price list'**
  String get priceListDeleteReplacementLabel;

  /// No description provided for @priceListDeleteReplacementLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Replacement price list (optional)'**
  String get priceListDeleteReplacementLabelOptional;

  /// No description provided for @priceListDeleteReplacementRequiredHelper.
  ///
  /// In en, this message translates to:
  /// **'Required — every customer on this list moves here.'**
  String get priceListDeleteReplacementRequiredHelper;

  /// No description provided for @priceListDeleteReplacementOptionalHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional — used only if customers turn out to be assigned.'**
  String get priceListDeleteReplacementOptionalHelper;

  /// No description provided for @priceListDeleteReplacementChosenHelper.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{All 1 customer moves to {name}.} other{All {formatted} customers move to {name}.}}'**
  String priceListDeleteReplacementChosenHelper(
    int count,
    String formatted,
    String name,
  );

  /// No description provided for @priceListDeleteConfirmCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete list and move 1 customer} other{Delete list and move {formatted} customers}}'**
  String priceListDeleteConfirmCustomers(int count, String formatted);

  /// No description provided for @priceListDeletedWithMoveMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Price list deleted. 1 customer moved to {name}.} other{Price list deleted. {formatted} customers moved to {name}.}}'**
  String priceListDeletedWithMoveMessage(
    int count,
    String formatted,
    String name,
  );

  /// No description provided for @priceListDeleteAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand this cannot be undone and that this list\'s prices are deleted with it.'**
  String get priceListDeleteAcknowledge;

  /// No description provided for @priceListDeleteBlockedBanner.
  ///
  /// In en, this message translates to:
  /// **'This list is still in use by records the deletion cannot touch. Clear them first, then delete the list.'**
  String get priceListDeleteBlockedBanner;

  /// No description provided for @priceListDeletePreviewFailedNote.
  ///
  /// In en, this message translates to:
  /// **'Could not load what depends on this list. You can still delete it — if customers are assigned, the deletion will be refused.'**
  String get priceListDeletePreviewFailedNote;

  /// No description provided for @priceListDeleteClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get priceListDeleteClose;

  /// No description provided for @priceListNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get priceListNameRequiredError;

  /// No description provided for @priceListLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load price list.'**
  String get priceListLoadFailedError;

  /// No description provided for @priceListCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create price list.'**
  String get priceListCreateFailedError;

  /// No description provided for @priceListUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update price list.'**
  String get priceListUpdateFailedError;

  /// No description provided for @priceListDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete price list.'**
  String get priceListDeleteFailedError;

  /// No description provided for @priceListCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create price lists.'**
  String get priceListCreatePermissionDeniedError;

  /// No description provided for @priceListUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit price lists.'**
  String get priceListUpdatePermissionDeniedError;

  /// No description provided for @priceListDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete price lists.'**
  String get priceListDeletePermissionDeniedError;

  /// No description provided for @pricingProductPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get pricingProductPickerLabel;

  /// No description provided for @pricingSelectProductPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a product to see and edit its prices.'**
  String get pricingSelectProductPrompt;

  /// No description provided for @pricingNoPriceListsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No price lists exist yet. Create one first.'**
  String get pricingNoPriceListsEmptyState;

  /// No description provided for @pricingPriceNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get pricingPriceNotSet;

  /// No description provided for @pricingSaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save price.'**
  String get pricingSaveFailedError;

  /// No description provided for @pricingUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit prices.'**
  String get pricingUpdatePermissionDeniedError;

  /// No description provided for @pricingInvalidAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get pricingInvalidAmountError;

  /// No description provided for @columnPriceList.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get columnPriceList;

  /// No description provided for @columnPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get columnPrice;

  /// No description provided for @editPriceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit price'**
  String get editPriceTooltip;

  /// No description provided for @savePriceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get savePriceTooltip;

  /// No description provided for @cancelPriceEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelPriceEditTooltip;

  /// No description provided for @newExchangeRateTooltip.
  ///
  /// In en, this message translates to:
  /// **'New exchange rate'**
  String get newExchangeRateTooltip;

  /// No description provided for @noExchangeRatesFound.
  ///
  /// In en, this message translates to:
  /// **'No exchange rates found.'**
  String get noExchangeRatesFound;

  /// No description provided for @columnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// No description provided for @columnBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get columnBaseCurrency;

  /// No description provided for @columnTargetCurrency.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get columnTargetCurrency;

  /// No description provided for @columnRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get columnRate;

  /// No description provided for @exchangeRateDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exchangeRateDateLabel;

  /// No description provided for @exchangeRateBaseCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get exchangeRateBaseCurrencyLabel;

  /// No description provided for @exchangeRateTargetCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Target currency'**
  String get exchangeRateTargetCurrencyLabel;

  /// No description provided for @exchangeRateRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get exchangeRateRateLabel;

  /// No description provided for @newExchangeRateTitle.
  ///
  /// In en, this message translates to:
  /// **'New exchange rate'**
  String get newExchangeRateTitle;

  /// No description provided for @editExchangeRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit exchange rate'**
  String get editExchangeRateTitle;

  /// No description provided for @viewExchangeRateTitle.
  ///
  /// In en, this message translates to:
  /// **'View exchange rate'**
  String get viewExchangeRateTitle;

  /// No description provided for @deleteExchangeRateButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteExchangeRateButton;

  /// No description provided for @deleteExchangeRateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete exchange rate?'**
  String get deleteExchangeRateConfirmTitle;

  /// No description provided for @deleteExchangeRateConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this exchange rate. This cannot be undone.'**
  String get deleteExchangeRateConfirmMessage;

  /// No description provided for @exchangeRateDateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Date is required.'**
  String get exchangeRateDateRequiredError;

  /// No description provided for @exchangeRateRateInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive rate.'**
  String get exchangeRateRateInvalidError;

  /// No description provided for @exchangeRateCurrencyRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a currency.'**
  String get exchangeRateCurrencyRequiredError;

  /// No description provided for @exchangeRateLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load exchange rate.'**
  String get exchangeRateLoadFailedError;

  /// No description provided for @exchangeRateCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create exchange rate.'**
  String get exchangeRateCreateFailedError;

  /// No description provided for @exchangeRateUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update exchange rate.'**
  String get exchangeRateUpdateFailedError;

  /// No description provided for @exchangeRateDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete exchange rate.'**
  String get exchangeRateDeleteFailedError;

  /// No description provided for @exchangeRateCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create exchange rates.'**
  String get exchangeRateCreatePermissionDeniedError;

  /// No description provided for @exchangeRateUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit exchange rates.'**
  String get exchangeRateUpdatePermissionDeniedError;

  /// No description provided for @exchangeRateDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete exchange rates.'**
  String get exchangeRateDeletePermissionDeniedError;

  /// No description provided for @dateRangeFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRangeFilterLabel;

  /// No description provided for @currencyFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency pair'**
  String get currencyFilterLabel;

  /// Tooltip of the ✕ on a filter that is in force but whose picker the user cannot use (#462).
  ///
  /// In en, this message translates to:
  /// **'Remove this filter'**
  String get removeFilterTooltip;

  /// No description provided for @clearDateRangeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear date range'**
  String get clearDateRangeTooltip;

  /// No description provided for @currencyMxnLabel.
  ///
  /// In en, this message translates to:
  /// **'MXN — Mexican Peso'**
  String get currencyMxnLabel;

  /// No description provided for @currencyUsdLabel.
  ///
  /// In en, this message translates to:
  /// **'USD — US Dollar'**
  String get currencyUsdLabel;

  /// No description provided for @currencyEurLabel.
  ///
  /// In en, this message translates to:
  /// **'EUR — Euro'**
  String get currencyEurLabel;

  /// No description provided for @suppliersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliersMenuTitle;

  /// No description provided for @labelsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labelsMenuTitle;

  /// No description provided for @employeesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesMenuTitle;

  /// No description provided for @customersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersMenuTitle;

  /// No description provided for @taxpayerRecipientsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Taxpayer Recipients'**
  String get taxpayerRecipientsMenuTitle;

  /// No description provided for @expensesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesMenuTitle;

  /// No description provided for @vehiclesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehiclesMenuTitle;

  /// No description provided for @vehicleOperatorsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Operators'**
  String get vehicleOperatorsMenuTitle;

  /// No description provided for @zoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get zoneLabel;

  /// No description provided for @creditLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get creditLimitLabel;

  /// No description provided for @creditDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit days'**
  String get creditDaysLabel;

  /// No description provided for @creditLimitInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get creditLimitInvalidError;

  /// No description provided for @creditDaysInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative whole number.'**
  String get creditDaysInvalidError;

  /// No description provided for @suppliersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get suppliersSearchLabel;

  /// No description provided for @newSupplierTooltip.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get newSupplierTooltip;

  /// No description provided for @noSuppliersFound.
  ///
  /// In en, this message translates to:
  /// **'No suppliers found.'**
  String get noSuppliersFound;

  /// No description provided for @newSupplierTitle.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get newSupplierTitle;

  /// No description provided for @editSupplierTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplierTitle;

  /// No description provided for @viewSupplierTitle.
  ///
  /// In en, this message translates to:
  /// **'View supplier'**
  String get viewSupplierTitle;

  /// No description provided for @deleteSupplierButton.
  ///
  /// In en, this message translates to:
  /// **'Delete supplier'**
  String get deleteSupplierButton;

  /// No description provided for @deleteSupplierConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete supplier?'**
  String get deleteSupplierConfirmTitle;

  /// No description provided for @deleteSupplierConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteSupplierConfirmMessage(String name);

  /// No description provided for @supplierLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load supplier.'**
  String get supplierLoadFailedError;

  /// No description provided for @supplierCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create supplier.'**
  String get supplierCreateFailedError;

  /// No description provided for @supplierUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update supplier.'**
  String get supplierUpdateFailedError;

  /// No description provided for @supplierDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete supplier.'**
  String get supplierDeleteFailedError;

  /// Banner shown when saving a supplier is refused with a 409 conflict.
  ///
  /// In en, this message translates to:
  /// **'Another supplier already uses that code, or one of the linked records no longer exists. Check the code and the links, then save again.'**
  String get supplierSaveConflictError;

  /// Banner shown when deleting a supplier is refused with a 409 conflict.
  ///
  /// In en, this message translates to:
  /// **'This supplier can\'t be deleted while it has addresses, contacts, bank accounts or agreements. Unlink them and remove the agreements first.'**
  String get supplierDeleteConflictError;

  /// No description provided for @supplierCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create suppliers.'**
  String get supplierCreatePermissionDeniedError;

  /// No description provided for @supplierUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit suppliers.'**
  String get supplierUpdatePermissionDeniedError;

  /// No description provided for @supplierDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete suppliers.'**
  String get supplierDeletePermissionDeniedError;

  /// No description provided for @supplierCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get supplierCodeRequiredError;

  /// No description provided for @supplierNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get supplierNameRequiredError;

  /// No description provided for @labelsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get labelsSearchLabel;

  /// No description provided for @newLabelTooltip.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get newLabelTooltip;

  /// No description provided for @noLabelsFound.
  ///
  /// In en, this message translates to:
  /// **'No labels found.'**
  String get noLabelsFound;

  /// No description provided for @newLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get newLabelTitle;

  /// No description provided for @editLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit label'**
  String get editLabelTitle;

  /// No description provided for @viewLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'View label'**
  String get viewLabelTitle;

  /// No description provided for @deleteLabelButton.
  ///
  /// In en, this message translates to:
  /// **'Delete label'**
  String get deleteLabelButton;

  /// No description provided for @deleteLabelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete label?'**
  String get deleteLabelConfirmTitle;

  /// No description provided for @deleteLabelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteLabelConfirmMessage(String name);

  /// No description provided for @labelLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load label.'**
  String get labelLoadFailedError;

  /// No description provided for @labelCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create label.'**
  String get labelCreateFailedError;

  /// No description provided for @labelUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update label.'**
  String get labelUpdateFailedError;

  /// No description provided for @labelDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete label.'**
  String get labelDeleteFailedError;

  /// No description provided for @labelCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create labels.'**
  String get labelCreatePermissionDeniedError;

  /// No description provided for @labelUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit labels.'**
  String get labelUpdatePermissionDeniedError;

  /// No description provided for @labelDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete labels.'**
  String get labelDeletePermissionDeniedError;

  /// No description provided for @labelNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get labelNameRequiredError;

  /// No description provided for @expensesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get expensesSearchLabel;

  /// No description provided for @newExpenseTooltip.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpenseTooltip;

  /// No description provided for @noExpensesFound.
  ///
  /// In en, this message translates to:
  /// **'No expenses found.'**
  String get noExpensesFound;

  /// No description provided for @newExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpenseTitle;

  /// No description provided for @editExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpenseTitle;

  /// No description provided for @viewExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'View expense'**
  String get viewExpenseTitle;

  /// No description provided for @deleteExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get deleteExpenseButton;

  /// No description provided for @deleteExpenseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseConfirmTitle;

  /// No description provided for @deleteExpenseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteExpenseConfirmMessage(String name);

  /// No description provided for @expenseLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load expense.'**
  String get expenseLoadFailedError;

  /// No description provided for @expenseCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create expense.'**
  String get expenseCreateFailedError;

  /// No description provided for @expenseUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update expense.'**
  String get expenseUpdateFailedError;

  /// No description provided for @expenseDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete expense.'**
  String get expenseDeleteFailedError;

  /// No description provided for @expenseCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create expenses.'**
  String get expenseCreatePermissionDeniedError;

  /// No description provided for @expenseUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit expenses.'**
  String get expenseUpdatePermissionDeniedError;

  /// No description provided for @expenseDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete expenses.'**
  String get expenseDeletePermissionDeniedError;

  /// No description provided for @expenseNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get expenseNameRequiredError;

  /// No description provided for @licensePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'License plate'**
  String get licensePlateLabel;

  /// No description provided for @tonsCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Tons capacity'**
  String get tonsCapacityLabel;

  /// No description provided for @vehiclesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by plate, name, or nickname'**
  String get vehiclesSearchLabel;

  /// No description provided for @newVehicleTooltip.
  ///
  /// In en, this message translates to:
  /// **'New vehicle'**
  String get newVehicleTooltip;

  /// No description provided for @noVehiclesFound.
  ///
  /// In en, this message translates to:
  /// **'No vehicles found.'**
  String get noVehiclesFound;

  /// No description provided for @newVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'New vehicle'**
  String get newVehicleTitle;

  /// No description provided for @editVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicleTitle;

  /// No description provided for @viewVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'View vehicle'**
  String get viewVehicleTitle;

  /// No description provided for @deleteVehicleButton.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle'**
  String get deleteVehicleButton;

  /// No description provided for @deleteVehicleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle?'**
  String get deleteVehicleConfirmTitle;

  /// No description provided for @deleteVehicleConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteVehicleConfirmMessage(String name);

  /// No description provided for @vehicleLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load vehicle.'**
  String get vehicleLoadFailedError;

  /// No description provided for @vehicleCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create vehicle.'**
  String get vehicleCreateFailedError;

  /// No description provided for @vehicleUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update vehicle.'**
  String get vehicleUpdateFailedError;

  /// No description provided for @vehicleDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete vehicle.'**
  String get vehicleDeleteFailedError;

  /// No description provided for @vehicleCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create vehicles.'**
  String get vehicleCreatePermissionDeniedError;

  /// No description provided for @vehicleUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit vehicles.'**
  String get vehicleUpdatePermissionDeniedError;

  /// No description provided for @vehicleDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete vehicles.'**
  String get vehicleDeletePermissionDeniedError;

  /// No description provided for @vehicleLicensePlateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'License plate is required.'**
  String get vehicleLicensePlateRequiredError;

  /// No description provided for @vehicleNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get vehicleNameRequiredError;

  /// No description provided for @vehicleNicknameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Nickname is required.'**
  String get vehicleNicknameRequiredError;

  /// No description provided for @vehicleTonsCapacityInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative whole number.'**
  String get vehicleTonsCapacityInvalidError;

  /// No description provided for @driverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverLabel;

  /// No description provided for @licensePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'License photo'**
  String get licensePhotoLabel;

  /// No description provided for @licensePhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get licensePhotoUnavailable;

  /// No description provided for @licensePhotoInvalidTypeError.
  ///
  /// In en, this message translates to:
  /// **'Photo must be a JPEG or PNG file.'**
  String get licensePhotoInvalidTypeError;

  /// No description provided for @licensePhotoTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'Photo must be 2 MB or smaller.'**
  String get licensePhotoTooLargeError;

  /// No description provided for @licensePhotoSaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'The operator was saved, but the license photo could not be saved. Press Save to try again.'**
  String get licensePhotoSaveFailedError;

  /// No description provided for @licenseTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'License type'**
  String get licenseTypeLabel;

  /// No description provided for @driverLicenseNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'License number'**
  String get driverLicenseNumberLabel;

  /// No description provided for @issueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get issueDateLabel;

  /// No description provided for @expirationDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiration date'**
  String get expirationDateLabel;

  /// No description provided for @issuingLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Issuing location'**
  String get issuingLocationLabel;

  /// No description provided for @daysUntilExpiryColumn.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get daysUntilExpiryColumn;

  /// No description provided for @expiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} days'**
  String expiresInDays(int days);

  /// No description provided for @expiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get expiresToday;

  /// No description provided for @expiredDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Expired {days} days ago'**
  String expiredDaysAgo(int days);

  /// No description provided for @vehicleOperatorsDriverFilter.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get vehicleOperatorsDriverFilter;

  /// No description provided for @vehicleOperatorsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by driver or license number'**
  String get vehicleOperatorsSearchLabel;

  /// No description provided for @newVehicleOperatorTooltip.
  ///
  /// In en, this message translates to:
  /// **'New vehicle operator'**
  String get newVehicleOperatorTooltip;

  /// No description provided for @noVehicleOperatorsFound.
  ///
  /// In en, this message translates to:
  /// **'No vehicle operators found.'**
  String get noVehicleOperatorsFound;

  /// No description provided for @newVehicleOperatorTitle.
  ///
  /// In en, this message translates to:
  /// **'New vehicle operator'**
  String get newVehicleOperatorTitle;

  /// No description provided for @editVehicleOperatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle operator'**
  String get editVehicleOperatorTitle;

  /// No description provided for @viewVehicleOperatorTitle.
  ///
  /// In en, this message translates to:
  /// **'View vehicle operator'**
  String get viewVehicleOperatorTitle;

  /// No description provided for @deleteVehicleOperatorButton.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle operator'**
  String get deleteVehicleOperatorButton;

  /// No description provided for @deleteVehicleOperatorConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete vehicle operator?'**
  String get deleteVehicleOperatorConfirmTitle;

  /// No description provided for @deleteVehicleOperatorConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteVehicleOperatorConfirmMessage(String name);

  /// No description provided for @vehicleOperatorLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load vehicle operator.'**
  String get vehicleOperatorLoadFailedError;

  /// No description provided for @vehicleOperatorCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create vehicle operator.'**
  String get vehicleOperatorCreateFailedError;

  /// No description provided for @vehicleOperatorUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update vehicle operator.'**
  String get vehicleOperatorUpdateFailedError;

  /// No description provided for @vehicleOperatorDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete vehicle operator.'**
  String get vehicleOperatorDeleteFailedError;

  /// No description provided for @vehicleOperatorCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create vehicle operators.'**
  String get vehicleOperatorCreatePermissionDeniedError;

  /// No description provided for @vehicleOperatorUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit vehicle operators.'**
  String get vehicleOperatorUpdatePermissionDeniedError;

  /// No description provided for @vehicleOperatorDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete vehicle operators.'**
  String get vehicleOperatorDeletePermissionDeniedError;

  /// No description provided for @vehicleOperatorDriverRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Driver is required.'**
  String get vehicleOperatorDriverRequiredError;

  /// No description provided for @vehicleOperatorLicenseTypeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'License type is required.'**
  String get vehicleOperatorLicenseTypeRequiredError;

  /// No description provided for @vehicleOperatorDriverLicenseNumberRequiredError.
  ///
  /// In en, this message translates to:
  /// **'License number is required.'**
  String get vehicleOperatorDriverLicenseNumberRequiredError;

  /// No description provided for @vehicleOperatorIssueDateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Issue date is required.'**
  String get vehicleOperatorIssueDateRequiredError;

  /// No description provided for @vehicleOperatorExpirationDateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Expiration date is required.'**
  String get vehicleOperatorExpirationDateRequiredError;

  /// No description provided for @vehicleOperatorExpirationBeforeIssueError.
  ///
  /// In en, this message translates to:
  /// **'Expiration date must not be before the issue date.'**
  String get vehicleOperatorExpirationBeforeIssueError;

  /// No description provided for @vehicleOperatorIssuingLocationRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Issuing location is required.'**
  String get vehicleOperatorIssuingLocationRequiredError;

  /// No description provided for @genderFemaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemaleLabel;

  /// No description provided for @genderMaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMaleLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameLabel;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @birthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthdayLabel;

  /// No description provided for @taxpayerIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Taxpayer ID (RFC)'**
  String get taxpayerIdLabel;

  /// No description provided for @salesPersonLabel.
  ///
  /// In en, this message translates to:
  /// **'Sales person'**
  String get salesPersonLabel;

  /// No description provided for @personalIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal ID'**
  String get personalIdLabel;

  /// No description provided for @startJobDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startJobDateLabel;

  /// No description provided for @enrollNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Enrollment number'**
  String get enrollNumberLabel;

  /// No description provided for @columnFullName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnFullName;

  /// No description provided for @employeesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name or nickname'**
  String get employeesSearchLabel;

  /// No description provided for @newEmployeeTooltip.
  ///
  /// In en, this message translates to:
  /// **'New employee'**
  String get newEmployeeTooltip;

  /// No description provided for @noEmployeesFound.
  ///
  /// In en, this message translates to:
  /// **'No employees found.'**
  String get noEmployeesFound;

  /// No description provided for @employeesSalesPersonFilter.
  ///
  /// In en, this message translates to:
  /// **'Sales person'**
  String get employeesSalesPersonFilter;

  /// No description provided for @newEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'New employee'**
  String get newEmployeeTitle;

  /// No description provided for @editEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get editEmployeeTitle;

  /// No description provided for @viewEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'View employee'**
  String get viewEmployeeTitle;

  /// No description provided for @deleteEmployeeButton.
  ///
  /// In en, this message translates to:
  /// **'Delete employee'**
  String get deleteEmployeeButton;

  /// No description provided for @deleteEmployeeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete employee?'**
  String get deleteEmployeeConfirmTitle;

  /// No description provided for @deleteEmployeeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteEmployeeConfirmMessage(String name);

  /// No description provided for @employeeLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load employee.'**
  String get employeeLoadFailedError;

  /// No description provided for @employeeCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create employee.'**
  String get employeeCreateFailedError;

  /// No description provided for @employeeUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update employee.'**
  String get employeeUpdateFailedError;

  /// No description provided for @employeeDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete employee.'**
  String get employeeDeleteFailedError;

  /// No description provided for @employeeCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create employees.'**
  String get employeeCreatePermissionDeniedError;

  /// No description provided for @employeeUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit employees.'**
  String get employeeUpdatePermissionDeniedError;

  /// No description provided for @employeeDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete employees.'**
  String get employeeDeletePermissionDeniedError;

  /// No description provided for @employeeFirstNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'First name is required.'**
  String get employeeFirstNameRequiredError;

  /// No description provided for @employeeLastNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Last name is required.'**
  String get employeeLastNameRequiredError;

  /// No description provided for @employeeNicknameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Nickname is required.'**
  String get employeeNicknameRequiredError;

  /// No description provided for @employeeGenderRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Gender is required.'**
  String get employeeGenderRequiredError;

  /// No description provided for @employeeBirthdayRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Birthday is required.'**
  String get employeeBirthdayRequiredError;

  /// No description provided for @employeeStartJobDateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Start date is required.'**
  String get employeeStartJobDateRequiredError;

  /// No description provided for @employeeEnrollNumberInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative whole number.'**
  String get employeeEnrollNumberInvalidError;

  /// No description provided for @priceListFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get priceListFieldLabel;

  /// No description provided for @noneAssignedLabel.
  ///
  /// In en, this message translates to:
  /// **'None assigned'**
  String get noneAssignedLabel;

  /// No description provided for @columnSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get columnSalesperson;

  /// No description provided for @customersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get customersSearchLabel;

  /// No description provided for @newCustomerTooltip.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomerTooltip;

  /// No description provided for @noCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers found.'**
  String get noCustomersFound;

  /// No description provided for @customersPriceListFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get customersPriceListFilterLabel;

  /// No description provided for @customersSalespersonFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get customersSalespersonFilterLabel;

  /// No description provided for @newCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomerTitle;

  /// No description provided for @editCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomerTitle;

  /// No description provided for @viewCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'View customer'**
  String get viewCustomerTitle;

  /// No description provided for @deleteCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomerButton;

  /// No description provided for @deleteCustomerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get deleteCustomerConfirmTitle;

  /// No description provided for @deleteCustomerConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteCustomerConfirmMessage(String name);

  /// No description provided for @customerLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customer.'**
  String get customerLoadFailedError;

  /// No description provided for @customerCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create customer.'**
  String get customerCreateFailedError;

  /// No description provided for @customerUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update customer.'**
  String get customerUpdateFailedError;

  /// No description provided for @customerDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete customer.'**
  String get customerDeleteFailedError;

  /// No description provided for @customerCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create customers.'**
  String get customerCreatePermissionDeniedError;

  /// No description provided for @customerUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit customers.'**
  String get customerUpdatePermissionDeniedError;

  /// No description provided for @customerDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete customers.'**
  String get customerDeletePermissionDeniedError;

  /// No description provided for @customerNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get customerNameRequiredError;

  /// No description provided for @customerPriceListRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Price list is required.'**
  String get customerPriceListRequiredError;

  /// No description provided for @taxpayerRecipientIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax ID (RFC)'**
  String get taxpayerRecipientIdLabel;

  /// No description provided for @postalCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCodeFieldLabel;

  /// No description provided for @regimeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax regime'**
  String get regimeFieldLabel;

  /// No description provided for @unresolvedFallbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unresolvedFallbackLabel;

  /// No description provided for @taxpayerRecipientsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get taxpayerRecipientsSearchLabel;

  /// No description provided for @newTaxpayerRecipientTooltip.
  ///
  /// In en, this message translates to:
  /// **'New taxpayer recipient'**
  String get newTaxpayerRecipientTooltip;

  /// No description provided for @noTaxpayerRecipientsFound.
  ///
  /// In en, this message translates to:
  /// **'No taxpayer recipients found.'**
  String get noTaxpayerRecipientsFound;

  /// No description provided for @newTaxpayerRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'New taxpayer recipient'**
  String get newTaxpayerRecipientTitle;

  /// No description provided for @editTaxpayerRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit taxpayer recipient'**
  String get editTaxpayerRecipientTitle;

  /// No description provided for @viewTaxpayerRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'View taxpayer recipient'**
  String get viewTaxpayerRecipientTitle;

  /// No description provided for @deleteTaxpayerRecipientButton.
  ///
  /// In en, this message translates to:
  /// **'Delete taxpayer recipient'**
  String get deleteTaxpayerRecipientButton;

  /// No description provided for @deleteTaxpayerRecipientConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete taxpayer recipient?'**
  String get deleteTaxpayerRecipientConfirmTitle;

  /// No description provided for @deleteTaxpayerRecipientConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteTaxpayerRecipientConfirmMessage(String name);

  /// No description provided for @taxpayerRecipientLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load taxpayer recipient.'**
  String get taxpayerRecipientLoadFailedError;

  /// No description provided for @taxpayerRecipientCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create taxpayer recipient.'**
  String get taxpayerRecipientCreateFailedError;

  /// No description provided for @taxpayerRecipientUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update taxpayer recipient.'**
  String get taxpayerRecipientUpdateFailedError;

  /// No description provided for @taxpayerRecipientDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete taxpayer recipient.'**
  String get taxpayerRecipientDeleteFailedError;

  /// No description provided for @taxpayerRecipientCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create taxpayer recipients.'**
  String get taxpayerRecipientCreatePermissionDeniedError;

  /// No description provided for @taxpayerRecipientUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit taxpayer recipients.'**
  String get taxpayerRecipientUpdatePermissionDeniedError;

  /// No description provided for @taxpayerRecipientDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete taxpayer recipients.'**
  String get taxpayerRecipientDeletePermissionDeniedError;

  /// No description provided for @taxpayerRecipientIdRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Tax ID is required.'**
  String get taxpayerRecipientIdRequiredError;

  /// No description provided for @taxpayerRecipientNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get taxpayerRecipientNameRequiredError;

  /// No description provided for @taxpayerRecipientEmailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get taxpayerRecipientEmailRequiredError;

  /// No description provided for @facilityTypeStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get facilityTypeStore;

  /// No description provided for @facilityTypeProductionSite.
  ///
  /// In en, this message translates to:
  /// **'Production Site'**
  String get facilityTypeProductionSite;

  /// Stands in for a related record's name the user cannot read: its kind and number, e.g. Warehouse #12 (#429). Use entityRef() in lib/core/formatting/entity_ref.dart.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, warehouse{Warehouse} facility{Facility} supplier{Supplier} customer{Customer} employee{Employee} product{Product} label{Label} expense{Expense} paymentMethod{Payment method} vehicle{Vehicle} vehicleOperator{Operator} contact{Contact} address{Address} other{Record}} #{id}'**
  String entityRefLabel(String kind, String id);

  /// No description provided for @columnFacility.
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get columnFacility;

  /// No description provided for @columnWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get columnWarehouse;

  /// No description provided for @columnComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get columnComment;

  /// No description provided for @columnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get columnType;

  /// No description provided for @columnTaxpayer.
  ///
  /// In en, this message translates to:
  /// **'Taxpayer'**
  String get columnTaxpayer;

  /// No description provided for @columnAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get columnAddress;

  /// No description provided for @columnLocation.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get columnLocation;

  /// No description provided for @facilityFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get facilityFieldLabel;

  /// No description provided for @warehouseFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouseFieldLabel;

  /// No description provided for @unknownFacilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown facility'**
  String get unknownFacilityLabel;

  /// No description provided for @unknownWarehouseLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown warehouse'**
  String get unknownWarehouseLabel;

  /// No description provided for @warehousesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get warehousesMenuTitle;

  /// No description provided for @warehousesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get warehousesSearchLabel;

  /// No description provided for @newWarehouseTooltip.
  ///
  /// In en, this message translates to:
  /// **'New warehouse'**
  String get newWarehouseTooltip;

  /// No description provided for @noWarehousesFound.
  ///
  /// In en, this message translates to:
  /// **'No warehouses found.'**
  String get noWarehousesFound;

  /// No description provided for @viewWarehouseTitle.
  ///
  /// In en, this message translates to:
  /// **'View Warehouse'**
  String get viewWarehouseTitle;

  /// No description provided for @editWarehouseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Warehouse'**
  String get editWarehouseTitle;

  /// No description provided for @newWarehouseTitle.
  ///
  /// In en, this message translates to:
  /// **'New Warehouse'**
  String get newWarehouseTitle;

  /// No description provided for @deleteWarehouseButton.
  ///
  /// In en, this message translates to:
  /// **'Delete warehouse'**
  String get deleteWarehouseButton;

  /// No description provided for @deleteWarehouseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete warehouse?'**
  String get deleteWarehouseConfirmTitle;

  /// No description provided for @deleteWarehouseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteWarehouseConfirmMessage(String name);

  /// No description provided for @warehouseLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load warehouse.'**
  String get warehouseLoadFailedError;

  /// No description provided for @warehouseCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create warehouse.'**
  String get warehouseCreateFailedError;

  /// No description provided for @warehouseUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update warehouse.'**
  String get warehouseUpdateFailedError;

  /// No description provided for @warehouseDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete warehouse.'**
  String get warehouseDeleteFailedError;

  /// No description provided for @warehouseCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create warehouses.'**
  String get warehouseCreatePermissionDeniedError;

  /// No description provided for @warehouseUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit warehouses.'**
  String get warehouseUpdatePermissionDeniedError;

  /// No description provided for @warehouseDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete warehouses.'**
  String get warehouseDeletePermissionDeniedError;

  /// No description provided for @warehouseFacilityRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Facility is required.'**
  String get warehouseFacilityRequiredError;

  /// No description provided for @warehouseCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get warehouseCodeRequiredError;

  /// No description provided for @warehouseNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get warehouseNameRequiredError;

  /// No description provided for @cashDrawersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Drawers'**
  String get cashDrawersMenuTitle;

  /// No description provided for @cashDrawersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get cashDrawersSearchLabel;

  /// No description provided for @newCashDrawerTooltip.
  ///
  /// In en, this message translates to:
  /// **'New cash drawer'**
  String get newCashDrawerTooltip;

  /// No description provided for @noCashDrawersFound.
  ///
  /// In en, this message translates to:
  /// **'No cash drawers found.'**
  String get noCashDrawersFound;

  /// No description provided for @viewCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'View Cash Drawer'**
  String get viewCashDrawerTitle;

  /// No description provided for @editCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Cash Drawer'**
  String get editCashDrawerTitle;

  /// No description provided for @newCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'New Cash Drawer'**
  String get newCashDrawerTitle;

  /// No description provided for @deleteCashDrawerButton.
  ///
  /// In en, this message translates to:
  /// **'Delete cash drawer'**
  String get deleteCashDrawerButton;

  /// No description provided for @deleteCashDrawerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete cash drawer?'**
  String get deleteCashDrawerConfirmTitle;

  /// No description provided for @deleteCashDrawerConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteCashDrawerConfirmMessage(String name);

  /// No description provided for @cashDrawerLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load cash drawer.'**
  String get cashDrawerLoadFailedError;

  /// No description provided for @cashDrawerCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create cash drawer.'**
  String get cashDrawerCreateFailedError;

  /// No description provided for @cashDrawerUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update cash drawer.'**
  String get cashDrawerUpdateFailedError;

  /// No description provided for @cashDrawerDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete cash drawer.'**
  String get cashDrawerDeleteFailedError;

  /// No description provided for @cashDrawerCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create cash drawers.'**
  String get cashDrawerCreatePermissionDeniedError;

  /// No description provided for @cashDrawerUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit cash drawers.'**
  String get cashDrawerUpdatePermissionDeniedError;

  /// No description provided for @cashDrawerDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete cash drawers.'**
  String get cashDrawerDeletePermissionDeniedError;

  /// No description provided for @cashDrawerFacilityRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Facility is required.'**
  String get cashDrawerFacilityRequiredError;

  /// No description provided for @cashDrawerCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get cashDrawerCodeRequiredError;

  /// No description provided for @cashDrawerNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get cashDrawerNameRequiredError;

  /// No description provided for @pointsOfSaleMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Points of Sale'**
  String get pointsOfSaleMenuTitle;

  /// No description provided for @pointsOfSaleSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get pointsOfSaleSearchLabel;

  /// No description provided for @newPointSaleTooltip.
  ///
  /// In en, this message translates to:
  /// **'New point of sale'**
  String get newPointSaleTooltip;

  /// No description provided for @noPointsOfSaleFound.
  ///
  /// In en, this message translates to:
  /// **'No points of sale found.'**
  String get noPointsOfSaleFound;

  /// No description provided for @viewPointSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'View Point of Sale'**
  String get viewPointSaleTitle;

  /// No description provided for @editPointSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Point of Sale'**
  String get editPointSaleTitle;

  /// No description provided for @newPointSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'New Point of Sale'**
  String get newPointSaleTitle;

  /// No description provided for @deletePointSaleButton.
  ///
  /// In en, this message translates to:
  /// **'Delete point of sale'**
  String get deletePointSaleButton;

  /// No description provided for @deletePointSaleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete point of sale?'**
  String get deletePointSaleConfirmTitle;

  /// No description provided for @deletePointSaleConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deletePointSaleConfirmMessage(String name);

  /// No description provided for @pointSaleLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load point of sale.'**
  String get pointSaleLoadFailedError;

  /// No description provided for @pointSaleCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create point of sale.'**
  String get pointSaleCreateFailedError;

  /// No description provided for @pointSaleUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update point of sale.'**
  String get pointSaleUpdateFailedError;

  /// No description provided for @pointSaleDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete point of sale.'**
  String get pointSaleDeleteFailedError;

  /// No description provided for @pointSaleCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create points of sale.'**
  String get pointSaleCreatePermissionDeniedError;

  /// No description provided for @pointSaleUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit points of sale.'**
  String get pointSaleUpdatePermissionDeniedError;

  /// No description provided for @pointSaleDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete points of sale.'**
  String get pointSaleDeletePermissionDeniedError;

  /// No description provided for @pointSaleFacilityRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Facility is required.'**
  String get pointSaleFacilityRequiredError;

  /// No description provided for @pointSaleCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get pointSaleCodeRequiredError;

  /// No description provided for @pointSaleNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get pointSaleNameRequiredError;

  /// No description provided for @pointSaleWarehouseRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Warehouse is required.'**
  String get pointSaleWarehouseRequiredError;

  /// No description provided for @facilitiesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get facilitiesMenuTitle;

  /// No description provided for @facilitiesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get facilitiesSearchLabel;

  /// No description provided for @newFacilityTooltip.
  ///
  /// In en, this message translates to:
  /// **'New facility'**
  String get newFacilityTooltip;

  /// No description provided for @noFacilitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No facilities found.'**
  String get noFacilitiesFound;

  /// No description provided for @viewFacilityTitle.
  ///
  /// In en, this message translates to:
  /// **'View Facility'**
  String get viewFacilityTitle;

  /// No description provided for @editFacilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Facility'**
  String get editFacilityTitle;

  /// No description provided for @newFacilityTitle.
  ///
  /// In en, this message translates to:
  /// **'New Facility'**
  String get newFacilityTitle;

  /// No description provided for @facilityReceiptMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Receipt message'**
  String get facilityReceiptMessageLabel;

  /// No description provided for @facilityDefaultBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Default batch'**
  String get facilityDefaultBatchLabel;

  /// No description provided for @facilityLogoLabel.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get facilityLogoLabel;

  /// No description provided for @facilityLogoUploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get facilityLogoUploadButton;

  /// No description provided for @facilityLogoReplaceButton.
  ///
  /// In en, this message translates to:
  /// **'Replace logo'**
  String get facilityLogoReplaceButton;

  /// No description provided for @facilityLogoRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get facilityLogoRemoveButton;

  /// No description provided for @facilityLogoInvalidTypeError.
  ///
  /// In en, this message translates to:
  /// **'The logo must be a JPEG or PNG file.'**
  String get facilityLogoInvalidTypeError;

  /// No description provided for @facilityLogoTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'The logo must be 2 MB or smaller.'**
  String get facilityLogoTooLargeError;

  /// No description provided for @facilityLogoUploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'The facility was saved, but the logo could not be uploaded. Try again.'**
  String get facilityLogoUploadFailedError;

  /// No description provided for @facilityLogoRemoveFailedError.
  ///
  /// In en, this message translates to:
  /// **'The facility was saved, but the logo could not be removed. Try again.'**
  String get facilityLogoRemoveFailedError;

  /// No description provided for @deleteFacilityButton.
  ///
  /// In en, this message translates to:
  /// **'Delete facility'**
  String get deleteFacilityButton;

  /// No description provided for @deleteFacilityConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete facility?'**
  String get deleteFacilityConfirmTitle;

  /// No description provided for @deleteFacilityConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteFacilityConfirmMessage(String name);

  /// No description provided for @facilityLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load facility.'**
  String get facilityLoadFailedError;

  /// No description provided for @facilityCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create facility.'**
  String get facilityCreateFailedError;

  /// No description provided for @facilityUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update facility.'**
  String get facilityUpdateFailedError;

  /// No description provided for @facilityDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete facility.'**
  String get facilityDeleteFailedError;

  /// No description provided for @facilityCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create facilities.'**
  String get facilityCreatePermissionDeniedError;

  /// No description provided for @facilityUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit facilities.'**
  String get facilityUpdatePermissionDeniedError;

  /// No description provided for @facilityDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete facilities.'**
  String get facilityDeletePermissionDeniedError;

  /// No description provided for @facilityCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get facilityCodeRequiredError;

  /// No description provided for @facilityNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get facilityNameRequiredError;

  /// No description provided for @facilityLocationRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Postal code is required.'**
  String get facilityLocationRequiredError;

  /// No description provided for @facilityAddressRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Address is required.'**
  String get facilityAddressRequiredError;

  /// No description provided for @facilityTaxpayerRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Taxpayer is required.'**
  String get facilityTaxpayerRequiredError;

  /// No description provided for @facilityTaxpayerInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid RFC (up to 13 characters).'**
  String get facilityTaxpayerInvalidError;

  /// No description provided for @facilitiesExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get facilitiesExpandAll;

  /// No description provided for @facilitiesCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get facilitiesCollapseAll;

  /// No description provided for @noWarehousesInFacility.
  ///
  /// In en, this message translates to:
  /// **'No warehouses registered.'**
  String get noWarehousesInFacility;

  /// No description provided for @noPointsOfSaleInFacility.
  ///
  /// In en, this message translates to:
  /// **'No points of sale.'**
  String get noPointsOfSaleInFacility;

  /// No description provided for @noCashDrawersInFacility.
  ///
  /// In en, this message translates to:
  /// **'No cash drawers registered.'**
  String get noCashDrawersInFacility;

  /// No description provided for @pointSaleForeignFacilityBadge.
  ///
  /// In en, this message translates to:
  /// **'Other facility'**
  String get pointSaleForeignFacilityBadge;

  /// No description provided for @newWarehouseInFacility.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get newWarehouseInFacility;

  /// No description provided for @newPointSaleInFacility.
  ///
  /// In en, this message translates to:
  /// **'Point of sale'**
  String get newPointSaleInFacility;

  /// No description provided for @newCashDrawerInFacility.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer'**
  String get newCashDrawerInFacility;

  /// No description provided for @facilityChildrenLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this facility\'s items.'**
  String get facilityChildrenLoadFailed;

  /// No description provided for @facilitiesPaginationSummary.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end} of {total} facilities'**
  String facilitiesPaginationSummary(int start, int end, int total);

  /// No description provided for @previousPageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPageTooltip;

  /// No description provided for @nextPageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPageTooltip;

  /// No description provided for @newAddressTooltip.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get newAddressTooltip;

  /// No description provided for @newAddressDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New Address'**
  String get newAddressDialogTitle;

  /// No description provided for @createAddressButton.
  ///
  /// In en, this message translates to:
  /// **'Create address'**
  String get createAddressButton;

  /// No description provided for @addressStreetLabel.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get addressStreetLabel;

  /// No description provided for @addressExteriorNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Exterior number'**
  String get addressExteriorNumberLabel;

  /// No description provided for @addressInteriorNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Interior number'**
  String get addressInteriorNumberLabel;

  /// No description provided for @addressPostalCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get addressPostalCodeLabel;

  /// No description provided for @addressNeighborhoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Neighborhood'**
  String get addressNeighborhoodLabel;

  /// No description provided for @addressLocalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get addressLocalityLabel;

  /// No description provided for @addressBoroughLabel.
  ///
  /// In en, this message translates to:
  /// **'Borough'**
  String get addressBoroughLabel;

  /// No description provided for @addressStateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get addressStateLabel;

  /// No description provided for @addressCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get addressCityLabel;

  /// No description provided for @addressCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get addressCountryLabel;

  /// No description provided for @addressNicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get addressNicknameLabel;

  /// No description provided for @addressCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create address.'**
  String get addressCreateFailedError;

  /// No description provided for @addressStreetRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Street is required.'**
  String get addressStreetRequiredError;

  /// No description provided for @addressExteriorNumberRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Exterior number is required.'**
  String get addressExteriorNumberRequiredError;

  /// No description provided for @addressPostalCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Postal code is required.'**
  String get addressPostalCodeRequiredError;

  /// No description provided for @addressNeighborhoodRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Neighborhood is required.'**
  String get addressNeighborhoodRequiredError;

  /// No description provided for @addressBoroughRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Borough is required.'**
  String get addressBoroughRequiredError;

  /// No description provided for @addressStateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'State is required.'**
  String get addressStateRequiredError;

  /// No description provided for @addressCountryRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Country is required.'**
  String get addressCountryRequiredError;

  /// No description provided for @paymentMethodOptionsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method Options'**
  String get paymentMethodOptionsMenuTitle;

  /// No description provided for @columnPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get columnPaymentMethod;

  /// No description provided for @columnNumberOfPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get columnNumberOfPayments;

  /// No description provided for @paymentMethodFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodFieldLabel;

  /// No description provided for @numberOfPaymentsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of payments'**
  String get numberOfPaymentsFieldLabel;

  /// No description provided for @displayOnTicketFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Show on ticket'**
  String get displayOnTicketFieldLabel;

  /// No description provided for @commissionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionFieldLabel;

  /// No description provided for @newPaymentMethodOptionTooltip.
  ///
  /// In en, this message translates to:
  /// **'New payment method option'**
  String get newPaymentMethodOptionTooltip;

  /// No description provided for @paymentMethodOptionsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get paymentMethodOptionsSearchLabel;

  /// No description provided for @noPaymentMethodOptionsFound.
  ///
  /// In en, this message translates to:
  /// **'No payment method options found.'**
  String get noPaymentMethodOptionsFound;

  /// No description provided for @viewPaymentMethodOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'View Payment Method Option'**
  String get viewPaymentMethodOptionTitle;

  /// No description provided for @editPaymentMethodOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Payment Method Option'**
  String get editPaymentMethodOptionTitle;

  /// No description provided for @newPaymentMethodOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'New Payment Method Option'**
  String get newPaymentMethodOptionTitle;

  /// No description provided for @deletePaymentMethodOptionButton.
  ///
  /// In en, this message translates to:
  /// **'Delete payment method option'**
  String get deletePaymentMethodOptionButton;

  /// No description provided for @deletePaymentMethodOptionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete payment method option?'**
  String get deletePaymentMethodOptionConfirmTitle;

  /// No description provided for @deletePaymentMethodOptionConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deletePaymentMethodOptionConfirmMessage(String name);

  /// No description provided for @paymentMethodOptionLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load payment method option.'**
  String get paymentMethodOptionLoadFailedError;

  /// No description provided for @paymentMethodOptionCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create payment method option.'**
  String get paymentMethodOptionCreateFailedError;

  /// No description provided for @paymentMethodOptionUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update payment method option.'**
  String get paymentMethodOptionUpdateFailedError;

  /// No description provided for @paymentMethodOptionDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete payment method option.'**
  String get paymentMethodOptionDeleteFailedError;

  /// No description provided for @paymentMethodOptionCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create payment method options.'**
  String get paymentMethodOptionCreatePermissionDeniedError;

  /// No description provided for @paymentMethodOptionUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to update payment method options.'**
  String get paymentMethodOptionUpdatePermissionDeniedError;

  /// No description provided for @paymentMethodOptionDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete payment method options.'**
  String get paymentMethodOptionDeletePermissionDeniedError;

  /// No description provided for @paymentMethodOptionFacilityRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Facility is required.'**
  String get paymentMethodOptionFacilityRequiredError;

  /// No description provided for @paymentMethodOptionNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get paymentMethodOptionNameRequiredError;

  /// No description provided for @paymentMethodOptionPaymentMethodRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Payment method is required.'**
  String get paymentMethodOptionPaymentMethodRequiredError;

  /// No description provided for @paymentMethodOptionNumberOfPaymentsInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Number of payments must be at least 1.'**
  String get paymentMethodOptionNumberOfPaymentsInvalidError;

  /// No description provided for @paymentMethodOptionCommissionInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Commission must be a non-negative number.'**
  String get paymentMethodOptionCommissionInvalidError;

  /// No description provided for @paymentMethodNa.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get paymentMethodNa;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get paymentMethodCheck;

  /// No description provided for @paymentMethodEft.
  ///
  /// In en, this message translates to:
  /// **'Electronic funds transfer'**
  String get paymentMethodEft;

  /// No description provided for @paymentMethodCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get paymentMethodCreditCard;

  /// No description provided for @paymentMethodElectronicPurse.
  ///
  /// In en, this message translates to:
  /// **'Electronic purse'**
  String get paymentMethodElectronicPurse;

  /// No description provided for @paymentMethodElectronicMoney.
  ///
  /// In en, this message translates to:
  /// **'Electronic money'**
  String get paymentMethodElectronicMoney;

  /// No description provided for @paymentMethodFoodVouchers.
  ///
  /// In en, this message translates to:
  /// **'Food vouchers'**
  String get paymentMethodFoodVouchers;

  /// No description provided for @paymentMethodGiving.
  ///
  /// In en, this message translates to:
  /// **'Payment in kind'**
  String get paymentMethodGiving;

  /// No description provided for @paymentMethodCreditorSatisfaction.
  ///
  /// In en, this message translates to:
  /// **'To the satisfaction of the creditor'**
  String get paymentMethodCreditorSatisfaction;

  /// No description provided for @paymentMethodDebitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit card'**
  String get paymentMethodDebitCard;

  /// No description provided for @paymentMethodServiceCard.
  ///
  /// In en, this message translates to:
  /// **'Service card'**
  String get paymentMethodServiceCard;

  /// No description provided for @paymentMethodAdvancePayments.
  ///
  /// In en, this message translates to:
  /// **'Advance payments'**
  String get paymentMethodAdvancePayments;

  /// No description provided for @paymentMethodToBeDefined.
  ///
  /// In en, this message translates to:
  /// **'To be defined'**
  String get paymentMethodToBeDefined;

  /// No description provided for @paymentMethodGovernmentFunding.
  ///
  /// In en, this message translates to:
  /// **'Government funding'**
  String get paymentMethodGovernmentFunding;

  /// No description provided for @taxpayerIssuersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Taxpayer Issuers'**
  String get taxpayerIssuersMenuTitle;

  /// No description provided for @columnRfc.
  ///
  /// In en, this message translates to:
  /// **'RFC'**
  String get columnRfc;

  /// No description provided for @columnPostalCodeShort.
  ///
  /// In en, this message translates to:
  /// **'C.P.'**
  String get columnPostalCodeShort;

  /// No description provided for @columnRegime.
  ///
  /// In en, this message translates to:
  /// **'Fiscal Regime'**
  String get columnRegime;

  /// No description provided for @rfcFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'RFC'**
  String get rfcFieldLabel;

  /// No description provided for @providerFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Certification provider'**
  String get providerFieldLabel;

  /// No description provided for @newTaxpayerIssuerTooltip.
  ///
  /// In en, this message translates to:
  /// **'New taxpayer issuer'**
  String get newTaxpayerIssuerTooltip;

  /// No description provided for @taxpayerIssuersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by RFC or name'**
  String get taxpayerIssuersSearchLabel;

  /// No description provided for @noTaxpayerIssuersFound.
  ///
  /// In en, this message translates to:
  /// **'No taxpayer issuers found.'**
  String get noTaxpayerIssuersFound;

  /// No description provided for @viewTaxpayerIssuerTitle.
  ///
  /// In en, this message translates to:
  /// **'View Taxpayer Issuer'**
  String get viewTaxpayerIssuerTitle;

  /// No description provided for @editTaxpayerIssuerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Taxpayer Issuer'**
  String get editTaxpayerIssuerTitle;

  /// No description provided for @newTaxpayerIssuerTitle.
  ///
  /// In en, this message translates to:
  /// **'New Taxpayer Issuer'**
  String get newTaxpayerIssuerTitle;

  /// No description provided for @deleteTaxpayerIssuerButton.
  ///
  /// In en, this message translates to:
  /// **'Delete taxpayer issuer'**
  String get deleteTaxpayerIssuerButton;

  /// No description provided for @deleteTaxpayerIssuerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete taxpayer issuer?'**
  String get deleteTaxpayerIssuerConfirmTitle;

  /// No description provided for @deleteTaxpayerIssuerConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete \"{name}\". This cannot be undone.'**
  String deleteTaxpayerIssuerConfirmMessage(String name);

  /// No description provided for @taxpayerIssuerLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load taxpayer issuer.'**
  String get taxpayerIssuerLoadFailedError;

  /// No description provided for @taxpayerIssuerCreateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to create taxpayer issuer.'**
  String get taxpayerIssuerCreateFailedError;

  /// No description provided for @taxpayerIssuerUpdateFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update taxpayer issuer.'**
  String get taxpayerIssuerUpdateFailedError;

  /// No description provided for @taxpayerIssuerDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete taxpayer issuer.'**
  String get taxpayerIssuerDeleteFailedError;

  /// No description provided for @taxpayerIssuerCreatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to create taxpayer issuers.'**
  String get taxpayerIssuerCreatePermissionDeniedError;

  /// No description provided for @taxpayerIssuerUpdatePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to update taxpayer issuers.'**
  String get taxpayerIssuerUpdatePermissionDeniedError;

  /// No description provided for @taxpayerIssuerDeletePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to delete taxpayer issuers.'**
  String get taxpayerIssuerDeletePermissionDeniedError;

  /// No description provided for @taxpayerIssuerRfcRequiredError.
  ///
  /// In en, this message translates to:
  /// **'RFC is required.'**
  String get taxpayerIssuerRfcRequiredError;

  /// No description provided for @taxpayerIssuerNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get taxpayerIssuerNameRequiredError;

  /// No description provided for @taxpayerIssuerRegimeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Fiscal regime is required.'**
  String get taxpayerIssuerRegimeRequiredError;

  /// No description provided for @fiscalCertificationProviderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get fiscalCertificationProviderNone;

  /// No description provided for @fiscalCertificationProviderDiverza.
  ///
  /// In en, this message translates to:
  /// **'Diverza'**
  String get fiscalCertificationProviderDiverza;

  /// No description provided for @fiscalCertificationProviderFiscoClic.
  ///
  /// In en, this message translates to:
  /// **'FiscoClic'**
  String get fiscalCertificationProviderFiscoClic;

  /// No description provided for @fiscalCertificationProviderServisim.
  ///
  /// In en, this message translates to:
  /// **'Servisim'**
  String get fiscalCertificationProviderServisim;

  /// No description provided for @fiscalCertificationProviderProFact.
  ///
  /// In en, this message translates to:
  /// **'ProFact'**
  String get fiscalCertificationProviderProFact;

  /// No description provided for @certificatesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get certificatesSectionTitle;

  /// No description provided for @columnCertificateNumber.
  ///
  /// In en, this message translates to:
  /// **'Certificate Number'**
  String get columnCertificateNumber;

  /// No description provided for @columnValidFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid From'**
  String get columnValidFrom;

  /// No description provided for @columnValidTo.
  ///
  /// In en, this message translates to:
  /// **'Valid To'**
  String get columnValidTo;

  /// No description provided for @addCertificateButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addCertificateButton;

  /// No description provided for @noCertificatesFound.
  ///
  /// In en, this message translates to:
  /// **'No certificates registered.'**
  String get noCertificatesFound;

  /// No description provided for @newCertificateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Certificate'**
  String get newCertificateDialogTitle;

  /// No description provided for @certificateFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Certificate file (.cer)'**
  String get certificateFileLabel;

  /// No description provided for @keyFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Key file (.key)'**
  String get keyFileLabel;

  /// No description provided for @keyPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Key password'**
  String get keyPasswordLabel;

  /// No description provided for @chooseFileButton.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFileButton;

  /// No description provided for @uploadCertificateButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get uploadCertificateButton;

  /// No description provided for @certificateFileRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a certificate (.cer) file.'**
  String get certificateFileRequiredError;

  /// No description provided for @keyFileRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a key (.key) file.'**
  String get keyFileRequiredError;

  /// No description provided for @keyPasswordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Key password is required.'**
  String get keyPasswordRequiredError;

  /// No description provided for @certificateUploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to register certificate.'**
  String get certificateUploadFailedError;

  /// No description provided for @cashSessionsMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Sessions'**
  String get cashSessionsMenuTitle;

  /// No description provided for @posMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get posMenuTitle;

  /// No description provided for @salesOrdersMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get salesOrdersMenuTitle;

  /// No description provided for @salesQuotesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Quotes'**
  String get salesQuotesMenuTitle;

  /// No description provided for @salesOrdersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get salesOrdersScreenTitle;

  /// No description provided for @salesOrderNewAction.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get salesOrderNewAction;

  /// No description provided for @salesOrdersColumnReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get salesOrdersColumnReference;

  /// No description provided for @salesOrdersColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get salesOrdersColumnDate;

  /// No description provided for @salesOrdersColumnCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesOrdersColumnCustomer;

  /// No description provided for @salesOrdersColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesOrdersColumnStatus;

  /// No description provided for @salesOrdersColumnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get salesOrdersColumnTotal;

  /// No description provided for @salesOrdersColumnBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get salesOrdersColumnBalance;

  /// No description provided for @salesOrdersSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search orders'**
  String get salesOrdersSearchLabel;

  /// No description provided for @salesOrderReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get salesOrderReferenceLabel;

  /// No description provided for @salesOrderStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesOrderStatusLabel;

  /// No description provided for @salesOrderDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get salesOrderDateLabel;

  /// No description provided for @salesOrderDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get salesOrderDueDateLabel;

  /// No description provided for @salesOrderExchangeRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get salesOrderExchangeRateLabel;

  /// No description provided for @salesOrderPaymentTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get salesOrderPaymentTermsLabel;

  /// No description provided for @salesOrderPromiseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Promise date'**
  String get salesOrderPromiseDateLabel;

  /// No description provided for @salesOrderCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get salesOrderCurrencyLabel;

  /// No description provided for @salesOrderPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get salesOrderPriorityLabel;

  /// No description provided for @salesOrderSalespersonLabel.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get salesOrderSalespersonLabel;

  /// No description provided for @salesOrderRecipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get salesOrderRecipientLabel;

  /// No description provided for @salesOrderCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get salesOrderCommentLabel;

  /// No description provided for @salesOrderMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get salesOrderMoreDetails;

  /// No description provided for @salesOrderFewerDetails.
  ///
  /// In en, this message translates to:
  /// **'Fewer details'**
  String get salesOrderFewerDetails;

  /// No description provided for @salesQuoteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm quote'**
  String get salesQuoteConfirmAction;

  /// No description provided for @salesQuoteStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get salesQuoteStatusDraft;

  /// No description provided for @salesQuoteStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get salesQuoteStatusCompleted;

  /// No description provided for @salesQuoteStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get salesQuoteStatusCancelled;

  /// No description provided for @salesQuoteReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get salesQuoteReferenceLabel;

  /// No description provided for @salesQuoteStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesQuoteStatusLabel;

  /// No description provided for @salesQuoteDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get salesQuoteDateLabel;

  /// No description provided for @salesQuoteMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get salesQuoteMoreDetails;

  /// No description provided for @salesQuoteFewerDetails.
  ///
  /// In en, this message translates to:
  /// **'Fewer details'**
  String get salesQuoteFewerDetails;

  /// No description provided for @salesQuoteExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get salesQuoteExpiryLabel;

  /// No description provided for @salesQuoteCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get salesQuoteCurrencyLabel;

  /// No description provided for @salesQuoteCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get salesQuoteCommentLabel;

  /// No description provided for @salesQuoteConvertAction.
  ///
  /// In en, this message translates to:
  /// **'Convert to order'**
  String get salesQuoteConvertAction;

  /// No description provided for @salesQuoteDuplicateAction.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get salesQuoteDuplicateAction;

  /// No description provided for @salesQuoteNewAction.
  ///
  /// In en, this message translates to:
  /// **'New quote'**
  String get salesQuoteNewAction;

  /// No description provided for @salesQuotesColumnReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get salesQuotesColumnReference;

  /// No description provided for @salesQuotesColumnCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesQuotesColumnCustomer;

  /// No description provided for @salesQuotesColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get salesQuotesColumnDate;

  /// No description provided for @salesQuotesColumnExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get salesQuotesColumnExpiry;

  /// No description provided for @salesQuotesColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesQuotesColumnStatus;

  /// No description provided for @salesQuotesColumnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get salesQuotesColumnTotal;

  /// No description provided for @salesQuotesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search quotes'**
  String get salesQuotesSearchLabel;

  /// No description provided for @salesQuotesStatusFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get salesQuotesStatusFilterLabel;

  /// No description provided for @salesQuotesCustomerFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesQuotesCustomerFilterLabel;

  /// No description provided for @salesQuoteExpiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get salesQuoteExpiredBadge;

  /// No description provided for @salesQuoteCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel quote'**
  String get salesQuoteCancelAction;

  /// No description provided for @salesQuoteCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this quote?'**
  String get salesQuoteCancelDialogTitle;

  /// No description provided for @salesQuoteCancelDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The quote will be marked cancelled.'**
  String get salesQuoteCancelDialogMessage;

  /// No description provided for @salesQuoteCancelDialogKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get salesQuoteCancelDialogKeepEditing;

  /// No description provided for @salesQuoteCancelDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel quote'**
  String get salesQuoteCancelDialogConfirm;

  /// No description provided for @salesOrderPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get salesOrderPriorityLow;

  /// No description provided for @salesOrderPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get salesOrderPriorityNormal;

  /// No description provided for @salesOrderPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get salesOrderPriorityHigh;

  /// No description provided for @salesOrderPriorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get salesOrderPriorityCritical;

  /// No description provided for @salesOrderNoRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'No point of sale configured'**
  String get salesOrderNoRegisterTitle;

  /// No description provided for @salesOrderNoRegisterMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has no point of sale assigned, so you cannot create new orders. Ask your administrator to configure one on your user.'**
  String get salesOrderNoRegisterMessage;

  /// No description provided for @salesOrderNoFacilityTitle.
  ///
  /// In en, this message translates to:
  /// **'No facility configured'**
  String get salesOrderNoFacilityTitle;

  /// No description provided for @salesOrderNoFacilityMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has no facility assigned, so orders cannot be listed. Ask your administrator to configure one on your user.'**
  String get salesOrderNoFacilityMessage;

  /// No description provided for @salesOrderConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get salesOrderConfirmAction;

  /// No description provided for @salesOrderNoLinesYet.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product before confirming the order.'**
  String get salesOrderNoLinesYet;

  /// No description provided for @salesOrderChooseCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer to start the order.'**
  String get salesOrderChooseCustomerFirst;

  /// Back-office order workspace step label — the capture step
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get salesOrderStepVenta;

  /// Back-office order workspace step label — the delivery step
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get salesOrderStepEntrega;

  /// Back-office order workspace step progress announcement
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String salesOrderStepProgress(int current, int total);

  /// Venta step's forward action label (spec 039 FR-022) — replaces CaptureStep's default POS label for this host
  ///
  /// In en, this message translates to:
  /// **'Continue to delivery'**
  String get salesOrderContinueToDeliveryAction;

  /// Entrega step's close action label (spec 039 contracts/order-workspace.md §7) — replaces DeliveryStep's default POS label ("Finish sale") for this host
  ///
  /// In en, this message translates to:
  /// **'Complete order'**
  String get salesOrderCompleteDeliveryAction;

  /// Headline of the declined state shown when the back-office workspace is asked to open an order raised at the register (spec 039 FR-053, research R5)
  ///
  /// In en, this message translates to:
  /// **'This order cannot be edited here'**
  String get salesOrderForeignOrderTitle;

  /// Body of the declined foreign-order state — says where the order belongs rather than only refusing (spec 039 FR-053)
  ///
  /// In en, this message translates to:
  /// **'It was raised at the point of sale. Open it from Ventas instead.'**
  String get salesOrderForeignOrderMessage;

  /// No description provided for @salesOrdersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No orders yet in this period.'**
  String get salesOrdersEmptyMessage;

  /// No description provided for @salesOrderCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get salesOrderCancelAction;

  /// No description provided for @salesOrderCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get salesOrderCancelDialogTitle;

  /// No description provided for @salesOrderCancelDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The order will be marked cancelled.'**
  String get salesOrderCancelDialogMessage;

  /// No description provided for @salesOrderCancelDialogKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get salesOrderCancelDialogKeepEditing;

  /// No description provided for @salesOrderCancelDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get salesOrderCancelDialogConfirm;

  /// No description provided for @salesOrderSalespersonEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get salesOrderSalespersonEveryone;

  /// No description provided for @salesOrderCrossFacilityNotice.
  ///
  /// In en, this message translates to:
  /// **'The order will be created in your own facility, regardless of the facility you are viewing.'**
  String get salesOrderCrossFacilityNotice;

  /// No description provided for @cashSessionStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get cashSessionStatusOpen;

  /// No description provided for @cashSessionStatusStale.
  ///
  /// In en, this message translates to:
  /// **'Stale'**
  String get cashSessionStatusStale;

  /// No description provided for @cashSessionStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get cashSessionStatusClosed;

  /// No description provided for @cashSessionDrawerFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer'**
  String get cashSessionDrawerFieldLabel;

  /// No description provided for @cashSessionCashierFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashSessionCashierFieldLabel;

  /// No description provided for @cashSessionStartFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cashSessionStartFieldLabel;

  /// No description provided for @cashSessionEndFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get cashSessionEndFieldLabel;

  /// No description provided for @cashSessionOpenButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get cashSessionOpenButtonLabel;

  /// No description provided for @cashSessionOpeningAmountFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening amount'**
  String get cashSessionOpeningAmountFieldLabel;

  /// No description provided for @cashSessionNoOpenSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'You have no open cash session.'**
  String get cashSessionNoOpenSessionMessage;

  /// No description provided for @cashSessionDrawerBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'A cash drawer must be assigned to your user before you can open a session. Contact your administrator.'**
  String get cashSessionDrawerBlockedMessage;

  /// No description provided for @cashSessionDrawerBusyError.
  ///
  /// In en, this message translates to:
  /// **'That cash drawer already has an open session. Choose a different drawer.'**
  String get cashSessionDrawerBusyError;

  /// No description provided for @cashSessionCashierBusyError.
  ///
  /// In en, this message translates to:
  /// **'You already have an open session. Close it before opening another.'**
  String get cashSessionCashierBusyError;

  /// No description provided for @cashSessionCloseButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Close drawer'**
  String get cashSessionCloseButtonLabel;

  /// Title of the open/close-shift sheet (spec 027 US5)
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get cashSessionShiftSheetTitle;

  /// Tooltip on the toolbar action opening the shift sheet while its state is loading or errored (spec 027 US5)
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get cashSessionShiftButtonTooltip;

  /// No description provided for @cashSessionPaymentsByMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payments taken this shift'**
  String get cashSessionPaymentsByMethodLabel;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'No payments this shift.'**
  String get cashSessionNoPaymentsMessage;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get cashSessionSummaryTitle;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Cash count'**
  String get cashSessionCountTitle;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Enter how many pieces of each denomination there are.'**
  String get cashSessionCountHint;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get cashSessionBillsHeader;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get cashSessionCoinsHeader;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Denomination'**
  String get cashSessionDenominationHeader;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get cashSessionQuantityHeader;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cashSessionSubtotalHeader;

  /// #415: cash session detail redesign
  ///
  /// In en, this message translates to:
  /// **'Quantity of {denomination}'**
  String cashSessionQuantityFieldLabel(String denomination);

  /// No description provided for @cashSessionStaleWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This session was opened on an earlier day and must be closed before you can continue selling.'**
  String get cashSessionStaleWarningMessage;

  /// No description provided for @cashSessionOpenFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open the cash session.'**
  String get cashSessionOpenFailedError;

  /// No description provided for @cashSessionOpenPermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to open a cash session.'**
  String get cashSessionOpenPermissionDeniedError;

  /// No description provided for @cashSessionCountedTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted total'**
  String get cashSessionCountedTotalLabel;

  /// No description provided for @cashSessionExpectedCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get cashSessionExpectedCashLabel;

  /// No description provided for @cashSessionDifferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get cashSessionDifferenceLabel;

  /// No description provided for @cashSessionDifferenceOver.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get cashSessionDifferenceOver;

  /// No description provided for @cashSessionDifferenceShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get cashSessionDifferenceShort;

  /// No description provided for @cashSessionDifferenceZero.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get cashSessionDifferenceZero;

  /// No description provided for @cashSessionAdvisoryNote.
  ///
  /// In en, this message translates to:
  /// **'Advisory only: the opening amount plus this shift\'s cash sales net of change given, minus expenses and cash refunds.'**
  String get cashSessionAdvisoryNote;

  /// No description provided for @cashSessionEmptyCountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm empty drawer'**
  String get cashSessionEmptyCountConfirmTitle;

  /// No description provided for @cashSessionEmptyCountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Every denomination is at zero. Confirm the drawer was counted and found empty before closing.'**
  String get cashSessionEmptyCountConfirmMessage;

  /// No description provided for @cashSessionConfirmEmptyCountButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm empty'**
  String get cashSessionConfirmEmptyCountButton;

  /// No description provided for @cashSessionAlreadyClosedError.
  ///
  /// In en, this message translates to:
  /// **'This session is already closed.'**
  String get cashSessionAlreadyClosedError;

  /// No description provided for @cashSessionSupervisorRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A user with closing rights must close this session.'**
  String get cashSessionSupervisorRequiredMessage;

  /// No description provided for @cashSessionClosedByFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed by'**
  String get cashSessionClosedByFieldLabel;

  /// No description provided for @cashSessionQuantityInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid, non-negative whole number for each denomination.'**
  String get cashSessionQuantityInvalidError;

  /// No description provided for @cashSessionSessionNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'This session no longer exists.'**
  String get cashSessionSessionNotFoundError;

  /// No description provided for @cashSessionCloseFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to close the cash session.'**
  String get cashSessionCloseFailedError;

  /// No description provided for @cashSessionClosePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to close a cash session.'**
  String get cashSessionClosePermissionDeniedError;

  /// No description provided for @cashSessionCloseSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Drawer closed'**
  String get cashSessionCloseSuccessTitle;

  /// No description provided for @cashSessionCloseSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Counted {counted}, expected {expected}, difference {difference}.'**
  String cashSessionCloseSuccessMessage(
    String counted,
    String expected,
    String difference,
  );

  /// No description provided for @cashSessionViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash session'**
  String get cashSessionViewTitle;

  /// No description provided for @cashSessionLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the cash session.'**
  String get cashSessionLoadFailedError;

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @cashSessionsListEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No cash sessions found.'**
  String get cashSessionsListEmptyMessage;

  /// No description provided for @cashSessionsFilterDrawerLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer'**
  String get cashSessionsFilterDrawerLabel;

  /// No description provided for @cashSessionsFilterCashierLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashSessionsFilterCashierLabel;

  /// No description provided for @cashSessionsFilterStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get cashSessionsFilterStatusLabel;

  /// No description provided for @cashSessionColumnDrawer.
  ///
  /// In en, this message translates to:
  /// **'Drawer'**
  String get cashSessionColumnDrawer;

  /// No description provided for @cashSessionColumnCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashSessionColumnCashier;

  /// No description provided for @cashSessionColumnStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cashSessionColumnStart;

  /// No description provided for @cashSessionColumnEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get cashSessionColumnEnd;

  /// No description provided for @cashSessionColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get cashSessionColumnStatus;

  /// No description provided for @cashSessionOtherSessionsWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'You may have other open sessions that need attention. Check the history below.'**
  String get cashSessionOtherSessionsWarningMessage;

  /// No description provided for @posGateNoSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'No cash session is open'**
  String get posGateNoSessionTitle;

  /// No description provided for @posGateNoSessionBody.
  ///
  /// In en, this message translates to:
  /// **'You must open a cash session before starting a sale.'**
  String get posGateNoSessionBody;

  /// No description provided for @posGateOpenSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Go to cash sessions'**
  String get posGateOpenSessionAction;

  /// No description provided for @posStaleSessionBanner.
  ///
  /// In en, this message translates to:
  /// **'The cash session is stale.'**
  String get posStaleSessionBanner;

  /// No description provided for @posStepVenta.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get posStepVenta;

  /// No description provided for @posStepCobro.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get posStepCobro;

  /// No description provided for @posStepEntrega.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get posStepEntrega;

  /// No description provided for @posSaleCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sale completed'**
  String get posSaleCompletedTitle;

  /// No description provided for @posSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Reference #{reference}'**
  String posSaleReference(String reference);

  /// No description provided for @posNewSaleAction.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get posNewSaleAction;

  /// No description provided for @posCustomerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get posCustomerLabel;

  /// No description provided for @posPaymentTermsImmediate.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get posPaymentTermsImmediate;

  /// No description provided for @posPaymentTermsCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get posPaymentTermsCredit;

  /// No description provided for @posFulfillmentCounter.
  ///
  /// In en, this message translates to:
  /// **'In store'**
  String get posFulfillmentCounter;

  /// No description provided for @posFulfillmentDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get posFulfillmentDelivery;

  /// No description provided for @posFulfillmentMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get posFulfillmentMixed;

  /// No description provided for @posProductSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search or scan a product'**
  String get posProductSearchLabel;

  /// No description provided for @posProductSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get posProductSearchNoResults;

  /// No description provided for @posRemoveLineTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get posRemoveLineTooltip;

  /// No description provided for @posLineQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty.'**
  String get posLineQuantityLabel;

  /// No description provided for @posLineQuantityWithUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty. ({unit})'**
  String posLineQuantityWithUnitLabel(String unit);

  /// No description provided for @posLinePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get posLinePriceLabel;

  /// No description provided for @posLineDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Disc. %'**
  String get posLineDiscountLabel;

  /// No description provided for @posLineTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax %'**
  String get posLineTaxLabel;

  /// No description provided for @posLineWarehouseLabel.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get posLineWarehouseLabel;

  /// No description provided for @posLineNoStock.
  ///
  /// In en, this message translates to:
  /// **'No stock in this warehouse'**
  String get posLineNoStock;

  /// No description provided for @posLineShortfall.
  ///
  /// In en, this message translates to:
  /// **'Only {available} available'**
  String posLineShortfall(String available);

  /// No description provided for @posLineAdjustToAvailable.
  ///
  /// In en, this message translates to:
  /// **'Adjust to available'**
  String get posLineAdjustToAvailable;

  /// No description provided for @posLineWarehouseStockUnknown.
  ///
  /// In en, this message translates to:
  /// **'Stock not checked'**
  String get posLineWarehouseStockUnknown;

  /// No description provided for @posLineWarehouseStockShort.
  ///
  /// In en, this message translates to:
  /// **'Only {available} left'**
  String posLineWarehouseStockShort(String available);

  /// No description provided for @posLineWarehouseStockNone.
  ///
  /// In en, this message translates to:
  /// **'No stock'**
  String get posLineWarehouseStockNone;

  /// `units` is the formatted quantity (it may be fractional, e.g. 2.5); `unitsValue` is the same figure as a number, carried only so the noun can agree with it.
  ///
  /// In en, this message translates to:
  /// **'{lines, plural, =1{{lines} line} other{{lines} lines}} · {units} {unitsValue, plural, =1{unit} other{units}}'**
  String posTotalsCounts(int lines, String units, num unitsValue);

  /// No description provided for @posTotalsArticlesLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get posTotalsArticlesLabel;

  /// No description provided for @posTotalsSubtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get posTotalsSubtotalLabel;

  /// No description provided for @posTotalsDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get posTotalsDiscountLabel;

  /// No description provided for @posTotalsTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get posTotalsTaxLabel;

  /// No description provided for @posTotalsTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posTotalsTotalLabel;

  /// No description provided for @posSaleReadOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'The sale is already confirmed; its details are read-only.'**
  String get posSaleReadOnlyBanner;

  /// No description provided for @posSalesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search sales'**
  String get posSalesSearchLabel;

  /// No description provided for @posSalesStatusFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get posSalesStatusFilterLabel;

  /// No description provided for @posSalesStatusFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get posSalesStatusFilterAll;

  /// No description provided for @posSalesNewSaleAction.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get posSalesNewSaleAction;

  /// No description provided for @posSalesColumnReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get posSalesColumnReference;

  /// No description provided for @posSalesColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get posSalesColumnDate;

  /// No description provided for @posSalesColumnCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get posSalesColumnCustomer;

  /// No description provided for @posSalesColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get posSalesColumnStatus;

  /// No description provided for @posSalesColumnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posSalesColumnTotal;

  /// No description provided for @posSalesColumnBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get posSalesColumnBalance;

  /// No description provided for @posSalesEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No sales on this register today'**
  String get posSalesEmptyToday;

  /// No description provided for @posSalesNoRegister.
  ///
  /// In en, this message translates to:
  /// **'This account has no register assigned.'**
  String get posSalesNoRegister;

  /// No description provided for @posSalesNewSaleBlockedNoSession.
  ///
  /// In en, this message translates to:
  /// **'You must open a cash session before starting a sale.'**
  String get posSalesNewSaleBlockedNoSession;

  /// No description provided for @dateRangeFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateRangeFilterToday;

  /// No description provided for @dateRangeFilterRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String dateRangeFilterRange(String from, String to);

  /// No description provided for @dateRangeFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get dateRangeFilterClear;

  /// No description provided for @posSaleStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Capturing'**
  String get posSaleStatusDraft;

  /// No description provided for @posSaleStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get posSaleStatusCompleted;

  /// No description provided for @posSaleStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get posSaleStatusPaid;

  /// No description provided for @posSaleStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get posSaleStatusCancelled;

  /// No description provided for @posSaleUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'This sale can\'t be opened'**
  String get posSaleUnreachableTitle;

  /// No description provided for @posSaleUnreachableUnknown.
  ///
  /// In en, this message translates to:
  /// **'This sale could not be found.'**
  String get posSaleUnreachableUnknown;

  /// No description provided for @posSaleUnreachableCancelled.
  ///
  /// In en, this message translates to:
  /// **'This sale was cancelled and can no longer be opened.'**
  String get posSaleUnreachableCancelled;

  /// No description provided for @posSaleUnreachableOtherRegister.
  ///
  /// In en, this message translates to:
  /// **'This sale belongs to a different register.'**
  String get posSaleUnreachableOtherRegister;

  /// No description provided for @posSaleBackToListAction.
  ///
  /// In en, this message translates to:
  /// **'Back to sales'**
  String get posSaleBackToListAction;

  /// No description provided for @posNoLinesHint.
  ///
  /// In en, this message translates to:
  /// **'No lines — search or scan a product'**
  String get posNoLinesHint;

  /// No description provided for @posAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get posAmountLabel;

  /// No description provided for @posQuickAmountRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get posQuickAmountRemaining;

  /// No description provided for @posQuickAmountHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get posQuickAmountHalf;

  /// No description provided for @posPaymentTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get posPaymentTotal;

  /// No description provided for @posPaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get posPaymentPaid;

  /// No description provided for @posPaymentBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get posPaymentBalance;

  /// No description provided for @posPaymentReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get posPaymentReferenceLabel;

  /// No description provided for @posPaymentChangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get posPaymentChangeLabel;

  /// No description provided for @posPaymentGateHint.
  ///
  /// In en, this message translates to:
  /// **'Opens once the balance is settled'**
  String get posPaymentGateHint;

  /// No description provided for @posPaymentMethodRequiresReference.
  ///
  /// In en, this message translates to:
  /// **'Requires a reference'**
  String get posPaymentMethodRequiresReference;

  /// No description provided for @posPaymentMethodNoReference.
  ///
  /// In en, this message translates to:
  /// **'No reference needed'**
  String get posPaymentMethodNoReference;

  /// No description provided for @posPaymentMethodSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get posPaymentMethodSectionLabel;

  /// No description provided for @posApplyPayment.
  ///
  /// In en, this message translates to:
  /// **'Apply payment'**
  String get posApplyPayment;

  /// No description provided for @posContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get posContinue;

  /// No description provided for @posAppliedPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applied payments'**
  String get posAppliedPaymentsTitle;

  /// No description provided for @posNoAppliedPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments applied'**
  String get posNoAppliedPayments;

  /// No description provided for @posAppliedPaymentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Applied payments could not be loaded'**
  String get posAppliedPaymentsLoadError;

  /// No description provided for @posPaymentReferenceValue.
  ///
  /// In en, this message translates to:
  /// **'Ref. {reference}'**
  String posPaymentReferenceValue(String reference);

  /// No description provided for @posPaymentPendingValidation.
  ///
  /// In en, this message translates to:
  /// **'Pending validation'**
  String get posPaymentPendingValidation;

  /// No description provided for @posPaymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get posPaymentCancelled;

  /// No description provided for @posReverseAction.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get posReverseAction;

  /// No description provided for @posReversePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse payment'**
  String get posReversePaymentTitle;

  /// No description provided for @posReversalReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get posReversalReasonLabel;

  /// No description provided for @posCustomerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get posCustomerNameLabel;

  /// No description provided for @posCustomerPriceListLabel.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get posCustomerPriceListLabel;

  /// No description provided for @posCustomerSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get posCustomerSearchAction;

  /// No description provided for @posCustomerCreateAction.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get posCustomerCreateAction;

  /// No description provided for @posCustomerSearchCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel search'**
  String get posCustomerSearchCancelAction;

  /// No description provided for @posCustomerNoCreditHint.
  ///
  /// In en, this message translates to:
  /// **'No credit line'**
  String get posCustomerNoCreditHint;

  /// No description provided for @newContactDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get newContactDialogTitle;

  /// No description provided for @contactNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactNameLabel;

  /// No description provided for @contactMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get contactMobileLabel;

  /// No description provided for @contactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhoneLabel;

  /// No description provided for @contactJobTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get contactJobTitleLabel;

  /// No description provided for @contactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmailLabel;

  /// No description provided for @contactMethodRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile or a phone number.'**
  String get contactMethodRequired;

  /// No description provided for @posDeliveryAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get posDeliveryAddressTitle;

  /// No description provided for @posDeliveryContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get posDeliveryContactTitle;

  /// No description provided for @posNoAddressesOnFile.
  ///
  /// In en, this message translates to:
  /// **'This customer has no addresses on file.'**
  String get posNoAddressesOnFile;

  /// No description provided for @posNoContactsOnFile.
  ///
  /// In en, this message translates to:
  /// **'This customer has no contacts on file.'**
  String get posNoContactsOnFile;

  /// No description provided for @posNewAddressAction.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get posNewAddressAction;

  /// No description provided for @posNewContactAction.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get posNewContactAction;

  /// No description provided for @posDeliveryNotPermitted.
  ///
  /// In en, this message translates to:
  /// **'This customer is not set up to receive deliveries.'**
  String get posDeliveryNotPermitted;

  /// No description provided for @posGenericCustomerResetToPickup.
  ///
  /// In en, this message translates to:
  /// **'This customer cannot receive deliveries — the sale was switched to counter pickup.'**
  String get posGenericCustomerResetToPickup;

  /// No description provided for @posCounterPickupRemainder.
  ///
  /// In en, this message translates to:
  /// **'Collected at the counter'**
  String get posCounterPickupRemainder;

  /// No description provided for @posDeliveryAddressPending.
  ///
  /// In en, this message translates to:
  /// **'Address pending'**
  String get posDeliveryAddressPending;

  /// No description provided for @posDestinationCounts.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines · {units} units'**
  String posDestinationCounts(int lines, String units);

  /// No description provided for @posRemoveDestination.
  ///
  /// In en, this message translates to:
  /// **'Remove destination'**
  String get posRemoveDestination;

  /// No description provided for @posRemoveDestinationReason.
  ///
  /// In en, this message translates to:
  /// **'Removed by the cashier during capture'**
  String get posRemoveDestinationReason;

  /// No description provided for @posDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution'**
  String get posDistributionTitle;

  /// No description provided for @posDistributionOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered: {quantity}'**
  String posDistributionOrdered(String quantity);

  /// No description provided for @posDistributionAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned: {quantity}'**
  String posDistributionAssigned(String quantity);

  /// No description provided for @posDistributionAtCounter.
  ///
  /// In en, this message translates to:
  /// **'At counter: {quantity}'**
  String posDistributionAtCounter(String quantity);

  /// No description provided for @posDistributionClaimable.
  ///
  /// In en, this message translates to:
  /// **'Available: {quantity}'**
  String posDistributionClaimable(String quantity);

  /// No description provided for @posDistributionOverClaimed.
  ///
  /// In en, this message translates to:
  /// **'More than is left'**
  String get posDistributionOverClaimed;

  /// Tooltip of the mark on a delivery line not fully assigned to destinations (#299)
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get posDistributionOutstanding;

  /// No description provided for @posDistributionClaimAll.
  ///
  /// In en, this message translates to:
  /// **'Take everything left'**
  String get posDistributionClaimAll;

  /// No description provided for @posDestinationBadge.
  ///
  /// In en, this message translates to:
  /// **'D{ordinal}'**
  String posDestinationBadge(int ordinal);

  /// No description provided for @posDeliveryDestinationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery destinations'**
  String get posDeliveryDestinationsTitle;

  /// No description provided for @posDistributionRailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines · {destinations} destinations'**
  String posDistributionRailSubtitle(int lines, int destinations);

  /// No description provided for @posDeliveryAssignedUnits.
  ///
  /// In en, this message translates to:
  /// **'{assigned} / {total} units assigned'**
  String posDeliveryAssignedUnits(String assigned, String total);

  /// No description provided for @posDestinationLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quantity to deliver from this destination'**
  String get posDestinationLinesTitle;

  /// No description provided for @posAddDestinationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get posAddDestinationSheetTitle;

  /// No description provided for @posEditDestinationSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit destination'**
  String get posEditDestinationSheetTitle;

  /// No description provided for @posUnconfirmedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed changes'**
  String get posUnconfirmedChangesTitle;

  /// No description provided for @posUnconfirmedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'There are typed values that were never confirmed. What would you like to do?'**
  String get posUnconfirmedChangesBody;

  /// No description provided for @posUnconfirmedChangesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get posUnconfirmedChangesKeep;

  /// No description provided for @posUnconfirmedChangesDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get posUnconfirmedChangesDiscard;

  /// No description provided for @posUnconfirmedChangesKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get posUnconfirmedChangesKeepEditing;

  /// No description provided for @posCounterPickupLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quantity staying at the store'**
  String get posCounterPickupLinesTitle;

  /// No description provided for @posDestinationCounterChip.
  ///
  /// In en, this message translates to:
  /// **'Counter {units}'**
  String posDestinationCounterChip(String units);

  /// No description provided for @posDeliveryAssignmentRefused.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t assign: {reason}'**
  String posDeliveryAssignmentRefused(String reason);

  /// No description provided for @posAddDestinationNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to assign'**
  String get posAddDestinationNothingLeft;

  /// No description provided for @posDeliverRestAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Leave the rest at the counter'**
  String get posDeliverRestAtCounter;

  /// No description provided for @posDeliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get posDeliveryDateLabel;

  /// No description provided for @posDeliveryInstructions.
  ///
  /// In en, this message translates to:
  /// **'Delivery instructions'**
  String get posDeliveryInstructions;

  /// No description provided for @posAddDestination.
  ///
  /// In en, this message translates to:
  /// **'Add destination'**
  String get posAddDestination;

  /// No description provided for @posNoDestinationsYet.
  ///
  /// In en, this message translates to:
  /// **'No destinations yet — add the first one.'**
  String get posNoDestinationsYet;

  /// No description provided for @posDeliveryOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still unassigned: {lines}'**
  String posDeliveryOutstanding(String lines);

  /// No description provided for @posFinishSale.
  ///
  /// In en, this message translates to:
  /// **'Finish sale'**
  String get posFinishSale;

  /// No description provided for @posCustomerBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get posCustomerBalanceLabel;

  /// No description provided for @posNoOpenSales.
  ///
  /// In en, this message translates to:
  /// **'No other open sales'**
  String get posNoOpenSales;

  /// No description provided for @posOpenSalesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open} other{{count} open}}'**
  String posOpenSalesCount(int count);

  /// No description provided for @posOpenSaleDraft.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get posOpenSaleDraft;

  /// No description provided for @posOpenSaleUndelivered.
  ///
  /// In en, this message translates to:
  /// **'Awaiting delivery'**
  String get posOpenSaleUndelivered;

  /// No description provided for @posCreateCustomerAction.
  ///
  /// In en, this message translates to:
  /// **'Create customer'**
  String get posCreateCustomerAction;

  /// No description provided for @posStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String posStepProgress(int current, int total);

  /// No description provided for @posLineDecreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get posLineDecreaseQuantity;

  /// No description provided for @posLineIncreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get posLineIncreaseQuantity;

  /// No description provided for @numberPadBackspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get numberPadBackspace;

  /// No description provided for @dismissErrorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissErrorTooltip;

  /// No description provided for @posOpenSaleId.
  ///
  /// In en, this message translates to:
  /// **'Id {id}'**
  String posOpenSaleId(int id);

  /// No description provided for @posOpenSaleSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial {serial}'**
  String posOpenSaleSerial(int serial);

  /// No description provided for @taxpayerRecipientFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax recipient (RFC)'**
  String get taxpayerRecipientFieldLabel;

  /// No description provided for @userProfilesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'User Profiles'**
  String get userProfilesMenuTitle;

  /// No description provided for @newUserProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newUserProfileTooltip;

  /// No description provided for @userProfilesSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get userProfilesSearchLabel;

  /// No description provided for @noUserProfilesYetMessage.
  ///
  /// In en, this message translates to:
  /// **'No user profiles yet — create the first one.'**
  String get noUserProfilesYetMessage;

  /// The profile catalog's own name column — distinct from columnProfile, which heads the users list's origin-profile column
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnProfileName;

  /// Users list column: the profile an account was provisioned from
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get columnProfile;

  /// No description provided for @columnProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get columnProfileDescription;

  /// No description provided for @newUserProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'New Profile'**
  String get newUserProfileTitle;

  /// No description provided for @editUserProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editUserProfileTitle;

  /// No description provided for @viewUserProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewUserProfileTitle;

  /// No description provided for @userProfileNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get userProfileNameFieldLabel;

  /// No description provided for @userProfileDescriptionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get userProfileDescriptionFieldLabel;

  /// No description provided for @userProfileNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get userProfileNameRequiredError;

  /// No description provided for @userProfileLoadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the profile.'**
  String get userProfileLoadFailedError;

  /// No description provided for @userProfileSaveFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the profile.'**
  String get userProfileSaveFailedError;

  /// No description provided for @userProfileDeleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the profile.'**
  String get userProfileDeleteFailedError;

  /// No description provided for @deleteUserProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteUserProfileTooltip;

  /// No description provided for @deleteUserProfileConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete profile?'**
  String get deleteUserProfileConfirmTitle;

  /// No description provided for @deleteUserProfileConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone.'**
  String deleteUserProfileConfirmMessage(String name);

  /// No description provided for @userProfilePickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get userProfilePickerLabel;

  /// No description provided for @applyProfileButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply profile'**
  String get applyProfileButtonLabel;

  /// No description provided for @applyProfileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply Profile'**
  String get applyProfileDialogTitle;

  /// No description provided for @applyProfileReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces every permission this account currently holds.'**
  String get applyProfileReplaceWarning;

  /// No description provided for @applyProfileSessionWarning.
  ///
  /// In en, this message translates to:
  /// **'The account\'s active sessions will end and it must sign in again.'**
  String get applyProfileSessionWarning;

  /// No description provided for @applyProfileSelfWarning.
  ///
  /// In en, this message translates to:
  /// **'This is your own account — your own session will end too.'**
  String get applyProfileSelfWarning;

  /// No description provided for @applyProfileConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyProfileConfirmLabel;

  /// No description provided for @applyProfileSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile applied.'**
  String get applyProfileSuccessMessage;

  /// No description provided for @userFormApplyFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not apply the profile.'**
  String get userFormApplyFailedError;

  /// No description provided for @userProvisionedFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Provisioned from {profileName}'**
  String userProvisionedFromLabel(String profileName);

  /// spec 035 FR-032: shown when a record panel with an unsaved edit is dismissed (barrier tap, Escape, or the close button)
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get recordSheetDiscardTitle;

  /// No description provided for @recordSheetDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this record have not been saved.'**
  String get recordSheetDiscardBody;

  /// No description provided for @recordSheetDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recordSheetDiscardConfirm;

  /// No description provided for @recordSheetDiscardCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get recordSheetDiscardCancel;

  /// spec 044: the document preview's print button
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get documentPrintAction;

  /// spec 044: the document preview's download button (saves the PDF)
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get documentDownloadAction;

  /// No description provided for @documentLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading document…'**
  String get documentLoadingMessage;

  /// spec 044: heading above the server's own reason when a document fetch fails
  ///
  /// In en, this message translates to:
  /// **'The document could not be loaded.'**
  String get documentLoadFailedError;

  /// No description provided for @documentCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get documentCloseTooltip;

  /// No description provided for @documentZoomOutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get documentZoomOutTooltip;

  /// No description provided for @documentZoomInTooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get documentZoomInTooltip;

  /// No description provided for @documentZoomFitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fit to width'**
  String get documentZoomFitTooltip;

  /// spec 044 FR-011: the page in view out of the total; both are strings so a loading document can show a dash
  ///
  /// In en, this message translates to:
  /// **'Page {current} / {total}'**
  String documentPageIndicator(String current, String total);

  /// No description provided for @documentTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket · Reference #{reference}'**
  String documentTicketTitle(String reference);

  /// No description provided for @documentSalesOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales order · {reference}'**
  String documentSalesOrderTitle(String reference);

  /// No description provided for @documentCashCutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash cut · {reference}'**
  String documentCashCutTitle(String reference);

  /// No description provided for @documentSalesQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Quote · {reference}'**
  String documentSalesQuoteTitle(String reference);

  /// spec 044 FR-002: the completed-sale dialog's direct-print button
  ///
  /// In en, this message translates to:
  /// **'Print ticket'**
  String get posSalePrintTicketAction;

  /// spec 044 US1-4: heading above the server's reason when printing the ticket fails
  ///
  /// In en, this message translates to:
  /// **'The ticket could not be printed.'**
  String get posSalePrintTicketError;

  /// spec 044 FR-005/FR-006: opens a closed cash session's cut (corte de caja) in the document preview
  ///
  /// In en, this message translates to:
  /// **'View cut'**
  String get cashSessionViewCutAction;

  /// spec 044 FR-003: the POS sales list row action that opens a sale's ticket in the document preview
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get posSaleViewTicketTooltip;

  /// spec 044 FR-004: opens the order's letter-size document (pedido) in the document preview, from the order workspace header
  ///
  /// In en, this message translates to:
  /// **'View sales order'**
  String get salesOrderViewDocumentAction;

  /// spec 053 FR-001: opens the quote's letter-size document in the document preview, from the quote header
  ///
  /// In en, this message translates to:
  /// **'View quote'**
  String get salesQuoteViewDocumentAction;

  /// spec 053 FR-006: opens the email dialog from the quote header (confirmed quotes only)
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get salesQuoteEmailAction;

  /// spec 053 FR-015a: tooltip of the overflow menu that holds the quote's document actions on a phone
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get salesQuoteMoreActionsTooltip;

  /// No description provided for @salesQuoteEmailDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Send quote {reference}'**
  String salesQuoteEmailDialogTitle(String reference);

  /// spec 053: heading above the recipient chips
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get salesQuoteEmailRecipientsLabel;

  /// spec 053 FR-009a: label of the field for an address that is not among the chips
  ///
  /// In en, this message translates to:
  /// **'Another email address'**
  String get salesQuoteEmailOtherAddressLabel;

  /// spec 053 FR-009a: adds the typed address as a selected chip
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get salesQuoteEmailAddAction;

  /// spec 053: sends the quote to the selected recipients
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get salesQuoteEmailSendAction;

  /// spec 053 FR-011: the send button's label while the server answers
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get salesQuoteEmailSendingLabel;

  /// spec 053 FR-010: shown while no recipient is selected
  ///
  /// In en, this message translates to:
  /// **'Up to 10 recipients.'**
  String get salesQuoteEmailLimitHint;

  /// No description provided for @salesQuoteEmailCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} of 10 recipients.'**
  String salesQuoteEmailCounter(int count);

  /// spec 053 FR-010: shown once ten recipients are selected
  ///
  /// In en, this message translates to:
  /// **'10 of 10 recipients. No more can be added.'**
  String get salesQuoteEmailLimitReached;

  /// spec 053 FR-010: field error for a typed address that fails the check
  ///
  /// In en, this message translates to:
  /// **'That is not a valid email address.'**
  String get salesQuoteEmailInvalidAddress;

  /// spec 053 edge case: shown when the customer has no contact or fiscal-recipient emails
  ///
  /// In en, this message translates to:
  /// **'This customer has no email addresses on file.'**
  String get salesQuoteEmailNoKnownAddresses;

  /// spec 053: shown while the customer's addresses load
  ///
  /// In en, this message translates to:
  /// **'Loading the customer\'s email addresses…'**
  String get salesQuoteEmailSuggestionsLoading;

  /// spec 053: shown, with a retry, when the customer's addresses fail to load
  ///
  /// In en, this message translates to:
  /// **'The customer\'s email addresses could not be loaded.'**
  String get salesQuoteEmailSuggestionsFailed;

  /// spec 053 FR-013: the server refused with 409 — the quote is no longer confirmed
  ///
  /// In en, this message translates to:
  /// **'This quote can no longer be sent.'**
  String get salesQuoteEmailNotSendable;

  /// spec 053 FR-013: the server answered 502 — the mail server refused the send
  ///
  /// In en, this message translates to:
  /// **'The mail server rejected the message. Try again, or download the quote instead.'**
  String get salesQuoteEmailMailRefused;

  /// spec 053 FR-013: the server answered 503 — mail is not configured
  ///
  /// In en, this message translates to:
  /// **'Sending email is not available. Download the quote to send it yourself.'**
  String get salesQuoteEmailMailUnavailable;

  /// No description provided for @salesQuoteEmailSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Quote sent to {recipients}'**
  String salesQuoteEmailSentMessage(String recipients);

  /// spec 046: customer form section listing the addresses linked to the customer
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get customerAddressesSection;

  /// spec 046: customer form section listing the contacts linked to the customer
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get customerContactsSection;

  /// spec 046: customer form section listing the taxpayer recipients (RFCs) linked to the customer
  ///
  /// In en, this message translates to:
  /// **'Tax recipients'**
  String get customerTaxpayersSection;

  /// No description provided for @customerAddressesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No addresses linked.'**
  String get customerAddressesEmpty;

  /// No description provided for @customerContactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts linked.'**
  String get customerContactsEmpty;

  /// No description provided for @customerTaxpayersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tax recipients linked.'**
  String get customerTaxpayersEmpty;

  /// No description provided for @customerAddressLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link an existing address'**
  String get customerAddressLinkLabel;

  /// No description provided for @customerContactLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link an existing contact'**
  String get customerContactLinkLabel;

  /// No description provided for @customerTaxpayerLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link an existing tax recipient'**
  String get customerTaxpayerLinkLabel;

  /// spec 046: removes a link from the customer without deleting the record itself
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get linkedRecordUnlinkTooltip;

  /// spec 046: creates a record from a customer form section and links it
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get linkedRecordNewAction;

  /// spec 046 FR-021: note on the POS default customer's form
  ///
  /// In en, this message translates to:
  /// **'This is the walk-in customer: its only tax recipient is {rfc} (general public), and nothing else can be linked to it.'**
  String customerGenericTaxpayerNote(String rfc);

  /// spec 047 FR-003: snackbar shown when an expired session sends the cashier to its close screen
  ///
  /// In en, this message translates to:
  /// **'Your cash session has expired. Close it to keep selling.'**
  String get posSessionExpiredRedirect;

  /// spec 047 FR-004: blocking banner on the payment step
  ///
  /// In en, this message translates to:
  /// **'The cash session has expired. Close it to take payments.'**
  String get posSessionExpiredPaymentsBlocked;

  /// spec 047: banner action that opens the expired session's close screen
  ///
  /// In en, this message translates to:
  /// **'Close drawer'**
  String get posSessionCloseAction;

  /// spec 047 FR-010: reason shown while Continue is blocked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line without enough stock} other{{count} lines without enough stock}}'**
  String posCaptureShortLines(int count);

  /// spec 047 FR-012: title of the warehouse pop-up
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get posWarehousePickerTitle;

  /// Note at the top of the warehouse pop-up when the product is not checked against stock.
  ///
  /// In en, this message translates to:
  /// **'This product is not stock-tracked, so any warehouse is valid.'**
  String get posWarehousePickerNotTracked;

  /// spec 047: shown when a payment method is tapped with no amount
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get posPaymentAmountRequired;

  /// spec 047 FR-019
  ///
  /// In en, this message translates to:
  /// **'Only cash can exceed the balance.'**
  String get posPaymentOverpayNonCash;

  /// spec 047 FR-005: shown when the pre-payment session re-read finds it expired or closed
  ///
  /// In en, this message translates to:
  /// **'The cash session is no longer valid. Close it and open a new one to take payments.'**
  String get posPaymentSessionInvalid;

  /// spec 047 FR-020: label of the change card
  ///
  /// In en, this message translates to:
  /// **'Change to hand back'**
  String get posPaymentChangeDue;

  /// spec 047: dismisses the change card
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get posPaymentDismissChange;

  /// spec 047 FR-015: title of the reference dialog
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get posPaymentReferenceTitle;

  /// spec 047 FR-015: confirm button of the reference dialog
  ///
  /// In en, this message translates to:
  /// **'Apply payment'**
  String get posPaymentReferenceConfirm;

  /// spec 047: shown when stock could not be loaded for some lines; offers a retry
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line with unverified stock} other{{count} lines with unverified stock}}'**
  String posCaptureUnknownStock(int count);

  /// spec 048 FR-001: confirmation field label on the admin create-user form
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// spec 048 FR-001: confirmation field label on the change, recovery and forced-change forms
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordLabel;

  /// spec 048 FR-002: shown on the confirmation field and as a form error when the two entries differ
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordMismatchError;

  /// spec 048 FR-010: AppBar title of the read-only sale detail (constitution VI: a read-only surface labels itself a View)
  ///
  /// In en, this message translates to:
  /// **'View sale'**
  String get posSaleDetailTitle;

  /// spec 048 FR-011: sale date in the read-only sale detail
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get posSaleDetailDateLabel;

  /// spec 048 FR-011: point of sale in the read-only sale detail
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get posSaleDetailRegisterLabel;

  /// spec 048 FR-013: shown instead of the payments list without customer-payments read access
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to see this sale\'s payments.'**
  String get posSaleDetailPaymentsForbidden;

  /// spec 048 FR-011: date column of an applied payment in the read-only sale detail
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get posPaymentDateLabel;

  /// spec 048 FR-020: section header in the warehouse pop-up for other facilities' warehouses
  ///
  /// In en, this message translates to:
  /// **'Other facilities'**
  String get posWarehousePickerOtherFacilities;

  /// spec 048 FR-023: shown when no other facility has the product available
  ///
  /// In en, this message translates to:
  /// **'Not available in other facilities.'**
  String get posWarehousePickerOtherNone;

  /// spec 048 FR-031: password rule checklist row
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String passwordRuleMinLength(int count);

  /// spec 048 FR-031: password rule checklist row
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter'**
  String get passwordRuleUpper;

  /// spec 048 FR-031: password rule checklist row
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter'**
  String get passwordRuleLower;

  /// spec 048 FR-031: password rule checklist row
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get passwordRuleDigit;

  /// spec 048 FR-031: password rule checklist row
  ///
  /// In en, this message translates to:
  /// **'A symbol'**
  String get passwordRuleSymbol;

  /// spec 048 R2: shown in place of the checklist when the policy fails to load
  ///
  /// In en, this message translates to:
  /// **'The password rules couldn\'t be loaded. The server will check your password.'**
  String get passwordRulesUnavailable;

  /// spec 048 FR-041: title of the forced-change screen
  ///
  /// In en, this message translates to:
  /// **'Change your password'**
  String get passwordRequiredTitle;

  /// spec 048 FR-040: explanation on the forced-change screen
  ///
  /// In en, this message translates to:
  /// **'An administrator set your password. Choose a new one to continue.'**
  String get passwordRequiredExplanation;

  /// spec 050: supplier form section listing the supplier's addresses
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get supplierAddressesSection;

  /// spec 050: empty state of the supplier addresses section
  ///
  /// In en, this message translates to:
  /// **'This supplier has no addresses.'**
  String get supplierAddressesEmpty;

  /// spec 050: supplier form section listing the supplier's contacts
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get supplierContactsSection;

  /// spec 050: empty state of the supplier contacts section
  ///
  /// In en, this message translates to:
  /// **'This supplier has no contacts.'**
  String get supplierContactsEmpty;

  /// spec 050: supplier form section listing the supplier's bank accounts
  ///
  /// In en, this message translates to:
  /// **'Bank accounts'**
  String get supplierBankAccountsSection;

  /// spec 050: empty state of the supplier bank accounts section
  ///
  /// In en, this message translates to:
  /// **'This supplier has no bank accounts.'**
  String get supplierBankAccountsEmpty;

  /// spec 050: supplier form section listing the supplier's dated agreements
  ///
  /// In en, this message translates to:
  /// **'Agreements'**
  String get supplierAgreementsSection;

  /// spec 050: empty state of the supplier agreements section
  ///
  /// In en, this message translates to:
  /// **'This supplier has no agreements.'**
  String get supplierAgreementsEmpty;

  /// spec 050 FR-015: shown in place of the agreements table while creating a supplier
  ///
  /// In en, this message translates to:
  /// **'You can add agreements after saving the supplier.'**
  String get supplierAgreementsAfterSaveNote;

  /// spec 050: agreements table column, the agreement's start date
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get supplierAgreementColumnStart;

  /// spec 050: agreements table column, the agreement's end date
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get supplierAgreementColumnEnd;

  /// spec 050: agreements table column, the agreement's comment
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get supplierAgreementColumnNotes;

  /// spec 050 FR-005: picker label for linking an address to a supplier
  ///
  /// In en, this message translates to:
  /// **'Link an existing address'**
  String get supplierAddressLinkLabel;

  /// spec 050 FR-005: picker label for linking a contact to a supplier
  ///
  /// In en, this message translates to:
  /// **'Link an existing contact'**
  String get supplierContactLinkLabel;

  /// spec 050 FR-005: picker label for linking a bank account to a supplier
  ///
  /// In en, this message translates to:
  /// **'Link an existing bank account'**
  String get supplierBankAccountLinkLabel;

  /// spec 050 FR-006: title of the inline bank-account create dialog
  ///
  /// In en, this message translates to:
  /// **'New bank account'**
  String get newBankAccountDialogTitle;

  /// spec 050: bank account bank name field
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bankAccountBankNameLabel;

  /// spec 050: bank account number field
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get bankAccountNumberLabel;

  /// spec 050: bank account reference field
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get bankAccountReferenceLabel;

  /// spec 050: bank account routing number field
  ///
  /// In en, this message translates to:
  /// **'CLABE / routing'**
  String get bankAccountRoutingLabel;

  /// spec 050 FR-007: bank account field exceeds its maximum length
  ///
  /// In en, this message translates to:
  /// **'Must be at most {max} characters.'**
  String bankAccountFieldTooLongError(int max);

  /// spec 050 FR-007: shown when creating a bank account fails
  ///
  /// In en, this message translates to:
  /// **'Could not create the bank account.'**
  String get bankAccountCreateFailedError;

  /// spec 050 FR-013: opens the new-agreement dialog
  ///
  /// In en, this message translates to:
  /// **'Add agreement'**
  String get addAgreementButton;

  /// spec 050: title of the agreement dialog in add mode
  ///
  /// In en, this message translates to:
  /// **'New agreement'**
  String get newAgreementDialogTitle;

  /// spec 050: title of the agreement dialog in edit mode
  ///
  /// In en, this message translates to:
  /// **'Edit agreement'**
  String get editAgreementDialogTitle;

  /// spec 050 FR-014: shown under the End field when it precedes Start
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be before the start date.'**
  String get supplierAgreementEndBeforeStartError;

  /// spec 050: agreement notes exceed the maximum length
  ///
  /// In en, this message translates to:
  /// **'Notes must be at most {max} characters.'**
  String agreementCommentTooLongError(int max);

  /// spec 050 FR-013: removes the agreement being edited
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAgreementButton;

  /// spec 050: title of the agreement delete confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete agreement?'**
  String get deleteAgreementConfirmTitle;

  /// spec 050: body of the agreement delete confirmation
  ///
  /// In en, this message translates to:
  /// **'This will delete the agreement from {start} to {end}. This cannot be undone.'**
  String deleteAgreementConfirmMessage(String start, String end);

  /// spec 050: shown when saving an agreement fails
  ///
  /// In en, this message translates to:
  /// **'Could not save the agreement.'**
  String get agreementSaveFailedError;

  /// spec 050: shown when deleting an agreement fails
  ///
  /// In en, this message translates to:
  /// **'Could not delete the agreement.'**
  String get agreementDeleteFailedError;

  /// spec 052: customer form section listing the customer's per-product discounts
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get customerDiscountsSection;

  /// spec 052: empty state of the customer discounts section
  ///
  /// In en, this message translates to:
  /// **'No product discounts.'**
  String get customerDiscountsEmpty;

  /// spec 052 FR-007: shown in place of the discounts table while creating a customer
  ///
  /// In en, this message translates to:
  /// **'Discounts can be added once the customer is saved.'**
  String get customerDiscountsAfterSaveNote;

  /// spec 052: customer discounts table, product code column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get customerDiscountColumnCode;

  /// spec 052: customer discounts table, product name column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get customerDiscountColumnProduct;

  /// spec 052: customer discounts table, discount percentage column
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get customerDiscountColumnDiscount;

  /// spec 052: title of the add-discount dialog
  ///
  /// In en, this message translates to:
  /// **'New discount'**
  String get newCustomerDiscountDialogTitle;

  /// spec 052: label of the product field in the discount dialog
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get customerDiscountProductLabel;

  /// spec 052: label of the percentage field in the discount dialog
  ///
  /// In en, this message translates to:
  /// **'Discount (%)'**
  String get customerDiscountPercentLabel;

  /// spec 052 FR-006: the discount percentage is empty
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage.'**
  String get customerDiscountPercentRequiredError;

  /// spec 052 FR-006: the discount percentage is not a number
  ///
  /// In en, this message translates to:
  /// **'Enter a number, e.g. 12.5.'**
  String get customerDiscountPercentInvalidError;

  /// spec 052 FR-006: the discount percentage is below 0 or above 100
  ///
  /// In en, this message translates to:
  /// **'Must be between 0 and 100.'**
  String get customerDiscountPercentOutOfRangeError;

  /// spec 052 FR-006: the discount percentage has more than 6 decimal places
  ///
  /// In en, this message translates to:
  /// **'At most 6 decimal places.'**
  String get customerDiscountPercentTooPreciseError;

  /// spec 052 FR-011: a discount for the product already exists (409)
  ///
  /// In en, this message translates to:
  /// **'This customer already has a discount on that product.'**
  String get customerDiscountDuplicateError;

  /// spec 052 FR-011: the chosen product was deleted before saving (422)
  ///
  /// In en, this message translates to:
  /// **'The product no longer exists.'**
  String get customerDiscountProductMissingError;

  /// spec 052: generic failure saving a customer discount
  ///
  /// In en, this message translates to:
  /// **'The discount could not be saved.'**
  String get customerDiscountSaveFailedError;

  /// spec 052: title of the edit-discount dialog
  ///
  /// In en, this message translates to:
  /// **'Edit discount'**
  String get editCustomerDiscountDialogTitle;

  /// spec 052 FR-011: the discount was removed elsewhere before saving or removing it (404)
  ///
  /// In en, this message translates to:
  /// **'This discount no longer exists.'**
  String get customerDiscountMissingError;

  /// spec 052: generic failure removing a customer discount
  ///
  /// In en, this message translates to:
  /// **'The discount could not be removed.'**
  String get customerDiscountDeleteFailedError;

  /// spec 052 FR-009: remove action inside the edit-discount dialog
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deleteCustomerDiscountButton;

  /// spec 052 FR-009: title of the remove-discount confirmation
  ///
  /// In en, this message translates to:
  /// **'Remove discount'**
  String get deleteCustomerDiscountConfirmTitle;

  /// spec 052 FR-009: body of the remove-discount confirmation
  ///
  /// In en, this message translates to:
  /// **'Remove the discount on {code} — {name}? Lines already entered keep their discount.'**
  String deleteCustomerDiscountConfirmMessage(String code, String name);

  /// spec 052: clears the product picked in the add-discount dialog so another can be searched
  ///
  /// In en, this message translates to:
  /// **'Change product'**
  String get customerDiscountChangeProductTooltip;

  /// spec 054: Sales navigation entry and list title for customer payments
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsMenuTitle;

  /// spec 054 FR-017: payment type NA
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get paymentTypeNa;

  /// spec 054 FR-017: payment type IMMEDIATE (legacy Contado)
  ///
  /// In en, this message translates to:
  /// **'Cash sale'**
  String get paymentTypeImmediate;

  /// spec 054 FR-017: payment type CREDIT_PAYMENT
  ///
  /// In en, this message translates to:
  /// **'Credit payment'**
  String get paymentTypeCreditPayment;

  /// spec 054 FR-017: payment type PAYMENT_IN_ADVANCE
  ///
  /// In en, this message translates to:
  /// **'Payment in advance'**
  String get paymentTypePaymentInAdvance;

  /// spec 054 FR-017: payment type CREDIT_NOTE
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get paymentTypeCreditNote;

  /// spec 054 FR-017: payment type EXPENSE
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get paymentTypeExpense;

  /// spec 054: status chip for a payment someone has verified
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get paymentVerified;

  /// spec 054: status chip for a payment nobody has verified
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get paymentUnverified;

  /// spec 054 FR-014: status chip on a reversed payment application
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get paymentApplicationReversed;

  /// spec 054 FR-005: payment number column
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get paymentsColumnFolio;

  /// spec 054 FR-005: payment date column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentsColumnDate;

  /// spec 054 FR-005: customer column
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get paymentsColumnCustomer;

  /// spec 054 FR-005: payment amount column
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentsColumnAmount;

  /// spec 054 FR-005: method (and option) column
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentsColumnMethod;

  /// spec 054 FR-005: reference column
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get paymentsColumnReference;

  /// spec 054 FR-005: payment type column
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get paymentsColumnType;

  /// spec 054 FR-005: unapplied amount column
  ///
  /// In en, this message translates to:
  /// **'Unapplied'**
  String get paymentsColumnUnapplied;

  /// spec 054 FR-005: verified state column
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get paymentsColumnVerified;

  /// spec 054 FR-006: customer filter label
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get paymentsFilterCustomer;

  /// spec 054 FR-006: date range filter label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentsFilterDate;

  /// spec 054 FR-006: payment method filter label
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentsFilterMethod;

  /// spec 054 FR-006: no payment method selected
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentsFilterMethodAll;

  /// spec 054 FR-007: verified tri-state filter label
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get paymentsFilterVerified;

  /// spec 054 FR-007: verified filter, any state
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentsVerifiedAny;

  /// spec 054 FR-007: verified filter, only verified
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get paymentsVerifiedYes;

  /// spec 054 FR-007: verified filter, only unverified
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get paymentsVerifiedNo;

  /// spec 054 FR-006a: cash session filter label
  ///
  /// In en, this message translates to:
  /// **'Cash session'**
  String get paymentsFilterCashSession;

  /// spec 054: empty state with no filters
  ///
  /// In en, this message translates to:
  /// **'There are no payments yet.'**
  String get paymentsListEmpty;

  /// spec 054: DateRangeFilterChip label when no date range is set
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get dateRangeFilterAny;

  /// spec 054: AppBar title of the read-only payment screen
  ///
  /// In en, this message translates to:
  /// **'View payment'**
  String get paymentViewTitle;

  /// spec 054: heading of the payment screen
  ///
  /// In en, this message translates to:
  /// **'Payment {id}'**
  String paymentHeaderTitle(int id);

  /// spec 054 FR-013a: the payment amount in the header summary
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentSummaryAmount;

  /// spec 054 FR-013a: sum of the non-reversed applications
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get paymentSummaryApplied;

  /// spec 054 FR-013a: the unapplied amount
  ///
  /// In en, this message translates to:
  /// **'Unapplied'**
  String get paymentSummaryUnapplied;

  /// spec 054 FR-013: payment option field
  ///
  /// In en, this message translates to:
  /// **'Payment option'**
  String get paymentFieldPaymentOption;

  /// spec 054 FR-013: facility field
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get paymentFieldFacility;

  /// spec 054 FR-013: cash session field
  ///
  /// In en, this message translates to:
  /// **'Cash session'**
  String get paymentFieldCashSession;

  /// spec 054 FR-013: verifier field
  ///
  /// In en, this message translates to:
  /// **'Verified by'**
  String get paymentFieldVerifier;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'Last rejection'**
  String get paymentFieldLastRejection;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get paymentRejected;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'Rejections'**
  String get paymentVerificationFilterRejected;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentVerificationRejectedAny;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get paymentVerificationRejectedYes;

  /// spec 060: payment verification, mbe-api#310 rejections
  ///
  /// In en, this message translates to:
  /// **'Never rejected'**
  String get paymentVerificationRejectedNo;

  /// spec 054 FR-014: applications section title
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get paymentApplicationsTitle;

  /// spec 054 Story 2 scenario 3: no applications
  ///
  /// In en, this message translates to:
  /// **'This payment hasn\'t been applied to any order.'**
  String get paymentApplicationsEmpty;

  /// spec 054 FR-014: order column
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get paymentApplicationsColumnOrder;

  /// spec 054 FR-014: applied amount column
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get paymentApplicationsColumnApplied;

  /// spec 054 FR-014: change returned column
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get paymentApplicationsColumnChange;

  /// spec 054 FR-014: applier column
  ///
  /// In en, this message translates to:
  /// **'Applied by'**
  String get paymentApplicationsColumnApplier;

  /// spec 054 FR-014: application date column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentApplicationsColumnDate;

  /// spec 054 FR-014: reversed marker column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get paymentApplicationsColumnStatus;

  /// spec 054 FR-013b: not-found state
  ///
  /// In en, this message translates to:
  /// **'Payment {id} doesn\'t exist.'**
  String paymentNotFound(int id);

  /// spec 054: button on the not-found state
  ///
  /// In en, this message translates to:
  /// **'Back to Payments'**
  String get paymentBackToList;

  /// spec 054 FR-002: scope switch, the user's own facility
  ///
  /// In en, this message translates to:
  /// **'This facility'**
  String get paymentsScopeFacility;

  /// spec 054 FR-002: scope switch, across facilities (Payments Editor only)
  ///
  /// In en, this message translates to:
  /// **'All facilities'**
  String get paymentsScopeAll;

  /// spec 054 FR-010: reference search box, all-facilities scope
  ///
  /// In en, this message translates to:
  /// **'Search reference…'**
  String get paymentsSearchReferenceHint;

  /// spec 054 FR-011: facility column, all-facilities scope
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get paymentsColumnFacility;

  /// spec 055 FR-009: customer-name search box, facility scope
  ///
  /// In en, this message translates to:
  /// **'Search customer…'**
  String get paymentsSearchCustomerHint;

  /// spec 055 FR-016: the server refused the payments list (403); no retry
  ///
  /// In en, this message translates to:
  /// **'You aren\'t allowed to see these payments.'**
  String get paymentsListForbidden;

  /// spec 055 FR-002: ticket icon on a payments list row
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get paymentViewTicketTooltip;

  /// spec 055 FR-001: ticket button on the payment view
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get paymentViewTicketAction;

  /// spec 055: title of the payment ticket preview
  ///
  /// In en, this message translates to:
  /// **'Payment ticket · #{id}'**
  String documentPaymentTicketTitle(int id);

  /// spec 057: title of the refund receipt preview
  ///
  /// In en, this message translates to:
  /// **'Refund receipt · #{id}'**
  String documentRefundReceiptTitle(int id);

  /// spec 056: Sales navigation entry and list title for credit notes
  ///
  /// In en, this message translates to:
  /// **'Credit notes'**
  String get creditNotesMenuTitle;

  /// spec 056 FR-010: credit note date column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get creditNotesColumnDate;

  /// spec 056 FR-010: credit note customer column
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get creditNotesColumnCustomer;

  /// spec 056 FR-010: the refund and order a credit note came from
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get creditNotesColumnOrigin;

  /// spec 056 FR-010: amount issued column
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get creditNotesColumnIssued;

  /// spec 056 FR-010: amount remaining column
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get creditNotesColumnRemaining;

  /// spec 056 FR-010: origin cell of a credit note row
  ///
  /// In en, this message translates to:
  /// **'Refund #{refund} · Order #{order}'**
  String creditNotesOrigin(int refund, int order);

  /// spec 056 FR-011: switch limiting the list to notes a customer can spend from their balance (mbe-api open_only: something left, not paid back in cash, not the walk-in customer's)
  ///
  /// In en, this message translates to:
  /// **'Only spendable'**
  String get creditNotesOpenOnlyFilter;

  /// spec 056 FR-011: customer filter in the credit notes drawer
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get creditNotesCustomerFilter;

  /// spec 056: empty state of the credit notes list
  ///
  /// In en, this message translates to:
  /// **'There are no credit notes.'**
  String get creditNotesEmpty;

  /// spec 056 FR-013: shown when the server answers 403 to the list
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to credit notes.'**
  String get creditNotesForbidden;

  /// spec 056 FR-001: payment step tile spending the customer's credit notes
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get paymentCreditNoteTile;

  /// spec 056 FR-001: second line of the credit tile
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String paymentCreditNoteBalance(String amount);

  /// spec 056 FR-005: walk-in tile opening the ticket dialog
  ///
  /// In en, this message translates to:
  /// **'Redeem credit note'**
  String get paymentCreditNoteRedeemTile;

  /// spec 056 FR-005: second line of the redeem tile
  ///
  /// In en, this message translates to:
  /// **'Scan the ticket'**
  String get paymentCreditNoteRedeemHint;

  /// spec 056: some notes were applied before one failed
  ///
  /// In en, this message translates to:
  /// **'{amount} of credit was applied; the rest could not be applied.'**
  String paymentCreditPartlyApplied(String amount);

  /// spec 056 FR-009: ticket number on an applied credit-note row
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String appliedPaymentCreditNoteNumber(int number);

  /// spec 056: ticket dialog title
  ///
  /// In en, this message translates to:
  /// **'Redeem credit note'**
  String get creditNoteTicketTitle;

  /// spec 056: ticket number field
  ///
  /// In en, this message translates to:
  /// **'Ticket number'**
  String get creditNoteTicketInput;

  /// spec 056: help under the ticket number field
  ///
  /// In en, this message translates to:
  /// **'Scan the ticket\'s barcode or type the number.'**
  String get creditNoteTicketHelp;

  /// spec 056: shown while the ticket lookup runs
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get creditNoteTicketSearching;

  /// spec 056: confirm button of the ticket dialog
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get creditNoteTicketConfirm;

  /// spec 056: heading of the found-note card
  ///
  /// In en, this message translates to:
  /// **'Credit note No. {number} · {date}'**
  String creditNoteTicketHeading(int number, String date);

  /// spec 056 FR-005: the found note's remaining amount
  ///
  /// In en, this message translates to:
  /// **'Available balance {amount}'**
  String creditNoteTicketAvailable(String amount);

  /// spec 056: the capped amount that confirming applies
  ///
  /// In en, this message translates to:
  /// **'Will apply {amount}'**
  String creditNoteTicketWillApply(String amount);

  /// spec 056 FR-006: unknown number, not a credit note, or another store's
  ///
  /// In en, this message translates to:
  /// **'No credit note has that number at this store.'**
  String get creditNoteNotFound;

  /// spec 056 FR-006: nothing remaining
  ///
  /// In en, this message translates to:
  /// **'This credit note has been fully used.'**
  String get creditNoteUsedUp;

  /// spec 056 FR-006: already among the sale's applications
  ///
  /// In en, this message translates to:
  /// **'This credit note is already applied to this sale.'**
  String get creditNoteAlreadyOnSale;

  /// spec 056 FR-006a: note issued to another customer
  ///
  /// In en, this message translates to:
  /// **'This credit note belongs to {name}. Make the sale out to them to use it.'**
  String creditNoteOtherCustomer(String name);

  /// spec 057: Sales navigation entry and list title for customer refunds
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refundsMenuTitle;

  /// spec 057: Refunds list: folio column
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get refundsColumnNumber;

  /// spec 057: Refunds list: date column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get refundsColumnDate;

  /// spec 057: Refunds list: customer column
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get refundsColumnCustomer;

  /// spec 057: Refunds list: order column
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get refundsColumnOrder;

  /// spec 057: Refunds list: status column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get refundsColumnStatus;

  /// spec 057: Refunds list: total column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get refundsColumnTotal;

  /// spec 057: Refunds filter sheet: status facet label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get refundsFilterStatus;

  /// spec 057: Refunds filter sheet: order number field label
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get refundsFilterOrder;

  /// spec 057 mbe-api#285: hint of the Refunds list search box (matches refund folio, order number or customer name)
  ///
  /// In en, this message translates to:
  /// **'Folio, order or customer…'**
  String get refundsSearchHint;

  /// spec 057 mbe-api#285: switch limiting the Refunds list to refunds the user created or last updated
  ///
  /// In en, this message translates to:
  /// **'Only my refunds'**
  String get refundsFilterMine;

  /// spec 057: Refunds status filter: no filter
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get refundsFilterAll;

  /// spec 057: Refunds status filter: drafts
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get refundsFilterOpen;

  /// spec 057: Refunds status filter: completed
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get refundsFilterConfirmed;

  /// spec 057: Refunds status filter: cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get refundsFilterCancelled;

  /// spec 057: Refund status chip: draft
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get refundStatusDraft;

  /// spec 057: Refund status chip: completed
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get refundStatusCompleted;

  /// spec 057: Refund status chip: cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get refundStatusCancelled;

  /// spec 057: Refunds list: new refund button and dialog title
  ///
  /// In en, this message translates to:
  /// **'New refund'**
  String get refundsNew;

  /// spec 057: Refunds list: new refund button label on compact screens
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get refundsNewShort;

  /// spec 057: Refunds list: empty state
  ///
  /// In en, this message translates to:
  /// **'There are no refunds.'**
  String get refundsEmpty;

  /// spec 057: Refunds list: 403 state
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view refunds.'**
  String get refundsForbidden;

  /// spec 057: Refunds list: load error
  ///
  /// In en, this message translates to:
  /// **'The refunds could not be loaded.'**
  String get refundsLoadError;

  /// spec 057: New-refund dialog: order number field label
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get refundNewOrderLabel;

  /// spec 057: New-refund dialog: submit button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get refundNewContinue;

  /// spec 057: Refusal: order not found
  ///
  /// In en, this message translates to:
  /// **'Order {n} does not exist.'**
  String refundRefusalOrderNotFound(int n);

  /// spec 057: Refusal: order is a draft or cancelled
  ///
  /// In en, this message translates to:
  /// **'Order {n} is not confirmed.'**
  String refundRefusalNotCompleted(int n);

  /// spec 057: Refusal: order is not paid
  ///
  /// In en, this message translates to:
  /// **'Order {n} is not paid. Cancel it instead of refunding it.'**
  String refundRefusalNotPaid(int n);

  /// spec 057: Refusal: nothing refundable remains; the server detail follows
  ///
  /// In en, this message translates to:
  /// **'Order {n} has nothing left to return.'**
  String refundRefusalNothingToReturn(int n);

  /// spec 057: Button on a paid order that opens or resumes a refund
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundAction;

  /// spec 057: Refund detail: title
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundDetailTitle;

  /// spec 057: Refund detail: title once the refund has a folio
  ///
  /// In en, this message translates to:
  /// **'Refund {n}'**
  String refundDetailTitleWithNumber(int n);

  /// spec 057: Refund detail: folio fact label
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get refundFieldNumber;

  /// spec 057: Refund detail: date fact label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get refundFieldDate;

  /// spec 057: Refund detail: customer fact label
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get refundFieldCustomer;

  /// spec 057: Refund detail: order fact label
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get refundFieldOrder;

  /// spec 057: Refund detail: status fact label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get refundFieldStatus;

  /// spec 057: Refund detail: folio of a refund that has none yet
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get refundDraftNumber;

  /// spec 057: Placeholder for a folio, date or customer a refund does not have
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get refundNoValue;

  /// spec 057: Refund lines: product column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get refundColumnProduct;

  /// spec 057: Refund lines: price column
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get refundColumnPrice;

  /// spec 057: Refund lines: discount column
  ///
  /// In en, this message translates to:
  /// **'Disc.'**
  String get refundColumnDiscount;

  /// spec 057: Refund lines: tax column
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get refundColumnTax;

  /// spec 057: Refund lines: refundable quantity column
  ///
  /// In en, this message translates to:
  /// **'Refundable'**
  String get refundColumnRefundable;

  /// spec 057: Refund lines: refundable quantity, short label
  ///
  /// In en, this message translates to:
  /// **'Refundable'**
  String get refundColumnRefundableShort;

  /// spec 057: Refund lines: return quantity column on a draft
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get refundColumnReturn;

  /// spec 057: Refund lines: return quantity column once confirmed
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get refundColumnReturned;

  /// spec 057: Refund lines: return-to warehouse column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get refundColumnWarehouse;

  /// spec 057: Refund lines: total column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get refundColumnTotal;

  /// spec 057: Refund totals: subtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get refundSubtotal;

  /// spec 057: Refund totals: tax
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get refundTax;

  /// spec 057: Refund totals: total
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get refundTotal;

  /// spec 057: Refund detail: 404
  ///
  /// In en, this message translates to:
  /// **'Refund {id} does not exist.'**
  String refundNotFound(int id);

  /// spec 057: Refund detail: confirm button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm refund'**
  String get refundConfirmAction;

  /// spec 057: Refund detail: cancel button and prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel refund'**
  String get refundCancelAction;

  /// spec 057: Cancel prompt body
  ///
  /// In en, this message translates to:
  /// **'The refund will be cancelled and can no longer be edited.'**
  String get refundCancelPrompt;

  /// spec 057: Confirm dialog: amount owed back
  ///
  /// In en, this message translates to:
  /// **'{total} will be returned to the customer.'**
  String refundConfirmDialogTotal(String total);

  /// spec 057: Confirm dialog: cash payout choice
  ///
  /// In en, this message translates to:
  /// **'Cash from the drawer'**
  String get refundPayoutCash;

  /// spec 057: Confirm dialog: credit note payout choice
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get refundPayoutCreditNote;

  /// spec 057: Confirm and cancel dialogs: dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get refundConfirmBack;

  /// spec 057: Confirm dialog: submit button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get refundConfirmSubmit;

  /// spec 057: Banner when no open cash session
  ///
  /// In en, this message translates to:
  /// **'Open a cash session to confirm the refund.'**
  String get refundSessionBanner;

  /// spec 057: Session banner button: no session
  ///
  /// In en, this message translates to:
  /// **'Go to cash sessions'**
  String get refundSessionOpenAction;

  /// spec 057: Session banner button: stale session
  ///
  /// In en, this message translates to:
  /// **'Close previous session'**
  String get refundSessionStaleAction;

  /// spec 057: Completed refund: payout line label
  ///
  /// In en, this message translates to:
  /// **'Refund method'**
  String get refundPayoutLineLabel;

  /// spec 057: Completed refund: cash payout
  ///
  /// In en, this message translates to:
  /// **'Paid in cash'**
  String get refundPayoutLineCash;

  /// spec 057: Completed refund: credit note payout
  ///
  /// In en, this message translates to:
  /// **'Credit note No. {n}'**
  String refundPayoutLineCreditNote(int n);

  /// spec 057: Completed refund: payout could not be determined
  ///
  /// In en, this message translates to:
  /// **'Refund method not available'**
  String get refundPayoutLineUnknown;

  /// spec 057: Banner right after a confirm that changed quantities
  ///
  /// In en, this message translates to:
  /// **'Some quantities were adjusted because another refund was confirmed first.'**
  String get refundAdjustedBanner;

  /// spec 057: Hint shown to users who can edit but not confirm a refund
  ///
  /// In en, this message translates to:
  /// **'Someone with permission to confirm must finish this refund.'**
  String get refundNeedsConfirmerHint;

  /// Record noun for the API resource name `cash_drawer` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{cash drawer} other{cash drawers}}'**
  String apiResourceCashDrawer(int count);

  /// Grammatical gender of the noun for `cash_drawer` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCashDrawer;

  /// Record noun for the API resource name `cash_session` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{cash session} other{cash sessions}}'**
  String apiResourceCashSession(int count);

  /// Grammatical gender of the noun for `cash_session` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCashSession;

  /// Record noun for the API resource name `credit_note` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{credit note} other{credit notes}}'**
  String apiResourceCreditNote(int count);

  /// Grammatical gender of the noun for `credit_note` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCreditNote;

  /// Record noun for the API resource name `customer` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{customer} other{customers}}'**
  String apiResourceCustomer(int count);

  /// Grammatical gender of the noun for `customer` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCustomer;

  /// Record noun for the API resource name `customer_discount` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{customer discount} other{customer discounts}}'**
  String apiResourceCustomerDiscount(int count);

  /// Grammatical gender of the noun for `customer_discount` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCustomerDiscount;

  /// Record noun for the API resource name `customer_payment` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{payment} other{payments}}'**
  String apiResourceCustomerPayment(int count);

  /// Grammatical gender of the noun for `customer_payment` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCustomerPayment;

  /// Record noun for the API resource name `customer_refund` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{refund} other{refunds}}'**
  String apiResourceCustomerRefund(int count);

  /// Grammatical gender of the noun for `customer_refund` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCustomerRefund;

  /// Record noun for the API resource name `delivery_itinerary` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{itinerary} other{itineraries}}'**
  String apiResourceDeliveryItinerary(int count);

  /// Grammatical gender of the noun for `delivery_itinerary` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderDeliveryItinerary;

  /// Record noun for the API resource name `delivery_order` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{delivery order} other{delivery orders}}'**
  String apiResourceDeliveryOrder(int count);

  /// Grammatical gender of the noun for `delivery_order` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderDeliveryOrder;

  /// Record noun for the API resource name `delivery_order_line` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{delivery line} other{delivery lines}}'**
  String apiResourceDeliveryOrderLine(int count);

  /// Grammatical gender of the noun for `delivery_order_line` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderDeliveryOrderLine;

  /// Record noun for the API resource name `employee` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{employee} other{employees}}'**
  String apiResourceEmployee(int count);

  /// Grammatical gender of the noun for `employee` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderEmployee;

  /// Record noun for the API resource name `exchange_rate` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{exchange rate} other{exchange rates}}'**
  String apiResourceExchangeRate(int count);

  /// Grammatical gender of the noun for `exchange_rate` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderExchangeRate;

  /// Record noun for the API resource name `expense` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{expense} other{expenses}}'**
  String apiResourceExpense(int count);

  /// Grammatical gender of the noun for `expense` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderExpense;

  /// Record noun for the API resource name `expense_voucher` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{expense voucher} other{expense vouchers}}'**
  String apiResourceExpenseVoucher(int count);

  /// Grammatical gender of the noun for `expense_voucher` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderExpenseVoucher;

  /// Record noun for the API resource name `facility` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{facility} other{facilities}}'**
  String apiResourceFacility(int count);

  /// Grammatical gender of the noun for `facility` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderFacility;

  /// Record noun for the API resource name `fiscal_document` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{invoice} other{invoices}}'**
  String apiResourceFiscalDocument(int count);

  /// Grammatical gender of the noun for `fiscal_document` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderFiscalDocument;

  /// Record noun for the API resource name `inventory_issue` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{warehouse issue} other{warehouse issues}}'**
  String apiResourceInventoryIssue(int count);

  /// Grammatical gender of the noun for `inventory_issue` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderInventoryIssue;

  /// Record noun for the API resource name `inventory_receipt` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{warehouse receipt} other{warehouse receipts}}'**
  String apiResourceInventoryReceipt(int count);

  /// Grammatical gender of the noun for `inventory_receipt` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderInventoryReceipt;

  /// Record noun for the API resource name `inventory_transfer` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{transfer} other{transfers}}'**
  String apiResourceInventoryTransfer(int count);

  /// Grammatical gender of the noun for `inventory_transfer` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderInventoryTransfer;

  /// Record noun for the API resource name `label` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{label} other{labels}}'**
  String apiResourceLabel(int count);

  /// Grammatical gender of the noun for `label` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderLabel;

  /// Record noun for the API resource name `payment_method_option` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{payment method} other{payment methods}}'**
  String apiResourcePaymentMethodOption(int count);

  /// Grammatical gender of the noun for `payment_method_option` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderPaymentMethodOption;

  /// Record noun for the API resource name `point_of_sale` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{point of sale} other{points of sale}}'**
  String apiResourcePointOfSale(int count);

  /// Grammatical gender of the noun for `point_of_sale` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderPointOfSale;

  /// Record noun for the API resource name `price_list` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{price list} other{price lists}}'**
  String apiResourcePriceList(int count);

  /// Grammatical gender of the noun for `price_list` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderPriceList;

  /// Record noun for the API resource name `product` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{product} other{products}}'**
  String apiResourceProduct(int count);

  /// Grammatical gender of the noun for `product` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderProduct;

  /// Record noun for the API resource name `product_price` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{price} other{prices}}'**
  String apiResourceProductPrice(int count);

  /// Grammatical gender of the noun for `product_price` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderProductPrice;

  /// Record noun for the API resource name `purchase_order` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{purchase order} other{purchase orders}}'**
  String apiResourcePurchaseOrder(int count);

  /// Grammatical gender of the noun for `purchase_order` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderPurchaseOrder;

  /// Record noun for the API resource name `sales_order` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{order} other{orders}}'**
  String apiResourceSalesOrder(int count);

  /// Grammatical gender of the noun for `sales_order` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSalesOrder;

  /// Record noun for the API resource name `sales_order_line` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{order line} other{order lines}}'**
  String apiResourceSalesOrderLine(int count);

  /// Grammatical gender of the noun for `sales_order_line` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderSalesOrderLine;

  /// Record noun for the API resource name `sales_order_payment` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{order payment} other{order payments}}'**
  String apiResourceSalesOrderPayment(int count);

  /// Grammatical gender of the noun for `sales_order_payment` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSalesOrderPayment;

  /// Record noun for the API resource name `sales_quote` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{quote} other{quotes}}'**
  String apiResourceSalesQuote(int count);

  /// Grammatical gender of the noun for `sales_quote` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderSalesQuote;

  /// Record noun for the API resource name `sales_quote_line` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{quote line} other{quote lines}}'**
  String apiResourceSalesQuoteLine(int count);

  /// Grammatical gender of the noun for `sales_quote_line` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderSalesQuoteLine;

  /// Record noun for the API resource name `stock_movement` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{stock movement} other{stock movements}}'**
  String apiResourceStockMovement(int count);

  /// Grammatical gender of the noun for `stock_movement` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderStockMovement;

  /// Record noun for the API resource name `supplier` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{supplier} other{suppliers}}'**
  String apiResourceSupplier(int count);

  /// Grammatical gender of the noun for `supplier` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSupplier;

  /// Record noun for the API resource name `supplier_payment` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{supplier payment} other{supplier payments}}'**
  String apiResourceSupplierPayment(int count);

  /// Grammatical gender of the noun for `supplier_payment` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSupplierPayment;

  /// Record noun for the API resource name `taxpayer_certificate` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{certificate} other{certificates}}'**
  String apiResourceTaxpayerCertificate(int count);

  /// Grammatical gender of the noun for `taxpayer_certificate` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderTaxpayerCertificate;

  /// Record noun for the API resource name `taxpayer_issuer` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{issuer} other{issuers}}'**
  String apiResourceTaxpayerIssuer(int count);

  /// Grammatical gender of the noun for `taxpayer_issuer` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderTaxpayerIssuer;

  /// Record noun for the API resource name `taxpayer_recipient` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{recipient} other{recipients}}'**
  String apiResourceTaxpayerRecipient(int count);

  /// Grammatical gender of the noun for `taxpayer_recipient` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderTaxpayerRecipient;

  /// Record noun for the API resource name `user` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{user} other{users}}'**
  String apiResourceUser(int count);

  /// Grammatical gender of the noun for `user` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderUser;

  /// Record noun for the API resource name `user_profile` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{profile} other{profiles}}'**
  String apiResourceUserProfile(int count);

  /// Grammatical gender of the noun for `user_profile` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderUserProfile;

  /// Record noun for the API resource name `vehicle` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{vehicle} other{vehicles}}'**
  String apiResourceVehicle(int count);

  /// Grammatical gender of the noun for `vehicle` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderVehicle;

  /// Record noun for the API resource name `vehicle_operator` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{vehicle operator} other{vehicle operators}}'**
  String apiResourceVehicleOperator(int count);

  /// Grammatical gender of the noun for `vehicle_operator` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderVehicleOperator;

  /// Record noun for the API resource name `warehouse` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{warehouse} other{warehouses}}'**
  String apiResourceWarehouse(int count);

  /// Grammatical gender of the noun for `warehouse` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderWarehouse;

  /// Generic record noun for an API resource name the app has no noun for (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{record} other{records}}'**
  String apiResourceGeneric(int count);

  /// Grammatical gender of the generic record noun in Spanish (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderGeneric;

  /// mbe-api error code `auth.administrator_required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Only administrators can do this.'**
  String get apiErrorAuthAdministratorRequired;

  /// mbe-api error code `auth.forbidden` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission for this action.'**
  String get apiErrorAuthForbidden;

  /// mbe-api error code `auth.incorrect_current_password` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The current password is incorrect.'**
  String get apiErrorAuthIncorrectCurrentPassword;

  /// mbe-api error code `auth.invalid_credentials` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password.'**
  String get apiErrorAuthInvalidCredentials;

  /// mbe-api error code `auth.not_authenticated` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get apiErrorAuthNotAuthenticated;

  /// mbe-api error code `auth.password_change_required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'You must change your password before continuing.'**
  String get apiErrorAuthPasswordChangeRequired;

  /// mbe-api error code `auth.recovery_token_invalid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This recovery link is invalid or has expired. Request a new one.'**
  String get apiErrorAuthRecoveryTokenInvalid;

  /// mbe-api error code `request.malformed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The app sent a request the server couldn\'t read. Try again.'**
  String get apiErrorRequestMalformed;

  /// mbe-api error code `request.method_not_allowed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The server doesn\'t allow this operation here.'**
  String get apiErrorRequestMethodNotAllowed;

  /// mbe-api error code `request.route_not_found` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The server doesn\'t offer this function. The app may need an update.'**
  String get apiErrorRequestRouteNotFound;

  /// mbe-api error code `resource.conflict` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The change conflicts with existing data. Reload and try again.'**
  String get apiErrorResourceConflict;

  /// mbe-api error code `server.error` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Try again later.'**
  String get apiErrorServerError;

  /// mbe-api error code `state.transition_invalid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This record can\'t change from its current status to the one requested.'**
  String get apiErrorStateTransitionInvalid;

  /// mbe-api error code `resource.not_found` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{Couldn\'t find the {resource}. It may have been deleted.} other{Couldn\'t find the {resource}. It may have been deleted.}}'**
  String apiErrorResourceNotFound(String gender, String resource);

  /// mbe-api error code `resource.already_exists` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{That value is already in use. Another {resource} has it.} other{That value is already in use. Another {resource} has it.}}'**
  String apiErrorResourceAlreadyExists(String gender, String resource);

  /// mbe-api error code `resource.still_referenced` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This record can\'t be deleted because it\'s still in use: {list}.'**
  String apiErrorResourceStillReferenced(String list);

  /// mbe-api error code `resource.still_referenced` (spec 058), when the blockers are not readable
  ///
  /// In en, this message translates to:
  /// **'This record is still in use and can\'t be deleted.'**
  String get apiErrorResourceStillReferencedGeneric;

  /// Tail of a list of records that still reference one being deleted: how many more there are (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{more, plural, one{and 1 other} other{and {more} others}}'**
  String apiReferenceMore(int more);

  /// mbe-api error code `cash_session.already_closed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This cash session is already closed.'**
  String get apiErrorCashSessionAlreadyClosed;

  /// mbe-api error code `cash_session.closed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The cash session was closed while you were working. Reload to continue.'**
  String get apiErrorCashSessionClosed;

  /// mbe-api error code `cash_session.drawer_busy` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'That cash drawer already has an open session.'**
  String get apiErrorCashSessionDrawerBusy;

  /// mbe-api error code `cash_session.not_closed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The cash session is still open. Close it first.'**
  String get apiErrorCashSessionNotClosed;

  /// mbe-api error code `cash_session.not_open` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'You need an open cash session for this.'**
  String get apiErrorCashSessionNotOpen;

  /// mbe-api error code `cash_session.user_busy` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'You already have an open session. Close it before opening another.'**
  String get apiErrorCashSessionUserBusy;

  /// mbe-api error code `csd.certificate_not_rsa` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The certificate doesn\'t use an RSA key. It isn\'t a valid CSD.'**
  String get apiErrorCsdCertificateNotRsa;

  /// mbe-api error code `csd.certificate_unreadable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The certificate file (.cer) couldn\'t be read.'**
  String get apiErrorCsdCertificateUnreadable;

  /// mbe-api error code `csd.key_mismatch` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The key (.key) doesn\'t match the certificate (.cer).'**
  String get apiErrorCsdKeyMismatch;

  /// mbe-api error code `csd.key_not_encrypted` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The key has no password, so it isn\'t a SAT CSD key.'**
  String get apiErrorCsdKeyNotEncrypted;

  /// mbe-api error code `csd.key_not_rsa` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The key file doesn\'t hold an RSA key.'**
  String get apiErrorCsdKeyNotRsa;

  /// mbe-api error code `csd.key_unreadable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The key couldn\'t be opened. Check the password and the .key file.'**
  String get apiErrorCsdKeyUnreadable;

  /// mbe-api error code `customer.credit_hold` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This customer has {count, plural, one{1 overdue credit order. Settle it} other{{count} overdue credit orders. Settle them}} before creating a new credit order.'**
  String apiErrorCustomerCreditHold(int count);

  /// mbe-api error code `customer.credit_limit_exceeded` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This order would bring the customer\'s balance to {outstanding}, over their credit limit of {limit}.'**
  String apiErrorCustomerCreditLimitExceeded(String outstanding, String limit);

  /// mbe-api error code `customer.credit_limit_reached` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The customer owes {outstanding}, which reaches their credit limit of {limit}. They must pay before buying again.'**
  String apiErrorCustomerCreditLimitReached(String outstanding, String limit);

  /// mbe-api error code `customer.default_not_deletable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The general public customer can\'t be deleted.'**
  String get apiErrorCustomerDefaultNotDeletable;

  /// mbe-api error code `customer.no_credit_limit` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This customer has no credit limit, so they can\'t buy on credit.'**
  String get apiErrorCustomerNoCreditLimit;

  /// mbe-api error code `customer.walk_in_no_credit` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The general public customer can\'t buy on credit.'**
  String get apiErrorCustomerWalkInNoCredit;

  /// mbe-api error code `customer_discount.product_not_found` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The product for this discount no longer exists.'**
  String get apiErrorCustomerDiscountProductNotFound;

  /// mbe-api error code `delivery_order.line_already_present` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'That line is already on this delivery order.'**
  String get apiErrorDeliveryOrderLineAlreadyPresent;

  /// mbe-api error code `delivery_order.line_not_deliverable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'That line can\'t be delivered on this order: it belongs to another sale or was already delivered.'**
  String get apiErrorDeliveryOrderLineNotDeliverable;

  /// mbe-api error code `delivery_order.line_repeated` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The same line was added twice.'**
  String get apiErrorDeliveryOrderLineRepeated;

  /// mbe-api error code `delivery_order.mixed_not_allowed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A delivery order can\'t mix delivery and pickup.'**
  String get apiErrorDeliveryOrderMixedNotAllowed;

  /// mbe-api error code `delivery_order.not_editable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This delivery order is no longer a draft and can\'t be changed.'**
  String get apiErrorDeliveryOrderNotEditable;

  /// mbe-api error code `delivery_order.quantity_exceeds_remaining` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'You asked for {requested}, but only {remaining} are left to deliver on that line.'**
  String apiErrorDeliveryOrderQuantityExceedsRemaining(
    String requested,
    String remaining,
  );

  /// mbe-api error code `delivery_order.reason_required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for this change.'**
  String get apiErrorDeliveryOrderReasonRequired;

  /// mbe-api error code `delivery_order.sales_order_fully_delivered` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This sale has nothing left to deliver.'**
  String get apiErrorDeliveryOrderSalesOrderFullyDelivered;

  /// mbe-api error code `delivery_order.sales_order_not_deliverable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This sale can\'t be delivered: it isn\'t completed, or it was cancelled.'**
  String get apiErrorDeliveryOrderSalesOrderNotDeliverable;

  /// mbe-api error code `delivery_order.sales_order_unpaid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The sale must be paid, or sold on credit, before it can be delivered.'**
  String get apiErrorDeliveryOrderSalesOrderUnpaid;

  /// mbe-api error code `document.not_editable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This document is completed or cancelled and can\'t be edited.'**
  String get apiErrorDocumentNotEditable;

  /// mbe-api error code `email.not_configured` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Email isn\'t set up on the server.'**
  String get apiErrorEmailNotConfigured;

  /// mbe-api error code `email.send_failed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The email couldn\'t be sent. Try again later.'**
  String get apiErrorEmailSendFailed;

  /// mbe-api error code `facility.no_dispatch_warehouse` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This facility has no warehouse to dispatch from.'**
  String get apiErrorFacilityNoDispatchWarehouse;

  /// mbe-api error code `facility.other_facility` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{This {resource} belongs to another facility, and you don\'t have access to other facilities.} other{This {resource} belongs to another facility, and you don\'t have access to other facilities.}}'**
  String apiErrorFacilityOtherFacility(String gender, String resource);

  /// mbe-api error code `facility.required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Choose a facility. Your user has none assigned.'**
  String get apiErrorFacilityRequired;

  /// mbe-api error code `image.too_large` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The image is too large. The maximum is {max}.'**
  String apiErrorImageTooLarge(String max);

  /// mbe-api error code `image.unsupported_format` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The file isn\'t an image the server can read. Try another file.'**
  String get apiErrorImageUnsupportedFormat;

  /// mbe-api error code `incidence.reason_required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get apiErrorIncidenceReasonRequired;

  /// mbe-api error code `lock.busy` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Someone else is updating this right now. Try again in a moment.'**
  String get apiErrorLockBusy;

  /// mbe-api error code `payment.no_ticket` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This kind of payment has no ticket to print.'**
  String get apiErrorPaymentNoTicket;

  /// mbe-api error code `payment.exceeds_order_balance` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The amount {amount} is more than the order\'s balance of {balance}.'**
  String apiErrorPaymentExceedsOrderBalance(String amount, String balance);

  /// mbe-api error code `payment.exceeds_unapplied` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The amount {amount} is more than the {unapplied} left on the payment.'**
  String apiErrorPaymentExceedsUnapplied(String amount, String unapplied);

  /// mbe-api error code `payment.order_settled` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The order is already paid.'**
  String get apiErrorPaymentOrderSettled;

  /// mbe-api error code `payment.order_cancelled` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The order is cancelled and can\'t take a payment.'**
  String get apiErrorPaymentOrderCancelled;

  /// mbe-api error code `payment.order_not_completed` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The order isn\'t confirmed. Confirm it before applying a payment.'**
  String get apiErrorPaymentOrderNotCompleted;

  /// mbe-api error code `payment.currency_mismatch` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The payment is in {paymentCurrency} and the order in {orderCurrency}.'**
  String apiErrorPaymentCurrencyMismatch(
    String paymentCurrency,
    String orderCurrency,
  );

  /// mbe-api error code `payment.customer_mismatch` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'The payment belongs to another customer.'**
  String get apiErrorPaymentCustomerMismatch;

  /// mbe-api error code `payment.application_reversed` (spec 059)
  ///
  /// In en, this message translates to:
  /// **'This application was already reversed.'**
  String get apiErrorPaymentApplicationReversed;

  /// mbe-api error code `payment.already_applied` (mbe-api#309)
  ///
  /// In en, this message translates to:
  /// **'This payment is already applied to this order. Reverse that application before applying it again.'**
  String get apiErrorPaymentAlreadyApplied;

  /// mbe-api error code `point_of_sale.warehouse_facility_mismatch` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The warehouse must belong to the same facility as the point of sale.'**
  String get apiErrorPointOfSaleWarehouseFacilityMismatch;

  /// mbe-api error code `price_list.cost_not_assignable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The cost list can\'t be assigned to a customer or used as a replacement.'**
  String get apiErrorPriceListCostNotAssignable;

  /// mbe-api error code `price_list.cost_not_deletable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The cost list can\'t be deleted.'**
  String get apiErrorPriceListCostNotDeletable;

  /// mbe-api error code `price_list.cost_read_only` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Prices on the cost list can\'t be edited here.'**
  String get apiErrorPriceListCostReadOnly;

  /// mbe-api error code `price_list.replace_with_itself` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A price list can\'t be replaced with itself.'**
  String get apiErrorPriceListReplaceWithItself;

  /// mbe-api error code `product.lookup_criteria_required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Type something to search for.'**
  String get apiErrorProductLookupCriteriaRequired;

  /// mbe-api error code `product.lookup_too_many` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Too many products at once. The maximum is {max}.'**
  String apiErrorProductLookupTooMany(String max);

  /// mbe-api error code `product.merge_with_itself` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A product can\'t be merged into itself.'**
  String get apiErrorProductMergeWithItself;

  /// mbe-api error code `product_price.duplicate_entry` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The same price was entered twice.'**
  String get apiErrorProductPriceDuplicateEntry;

  /// mbe-api error code `product_price.references_not_found` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{Some of the {resource} in this change no longer exist. Reload and try again.} other{Some of the {resource} in this change no longer exist. Reload and try again.}}'**
  String apiErrorProductPriceReferencesNotFound(String gender, String resource);

  /// mbe-api error code `quote.already_cancelled` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This quote is already cancelled.'**
  String get apiErrorQuoteAlreadyCancelled;

  /// mbe-api error code `quote.cancelled` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This quote was cancelled and can\'t be converted.'**
  String get apiErrorQuoteCancelled;

  /// mbe-api error code `quote.expired` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This quote has expired.'**
  String get apiErrorQuoteExpired;

  /// mbe-api error code `quote.not_confirmed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Confirm the quote first.'**
  String get apiErrorQuoteNotConfirmed;

  /// mbe-api error code `refund.already_cancelled` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This refund is already cancelled.'**
  String get apiErrorRefundAlreadyCancelled;

  /// mbe-api error code `refund.completed_cannot_cancel` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A completed refund is final and can\'t be cancelled.'**
  String get apiErrorRefundCompletedCannotCancel;

  /// mbe-api error code `refund.line_invoiced` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{product} is on invoice {invoice}. Cancel or adjust that invoice before refunding it.'**
  String apiErrorRefundLineInvoiced(String product, String invoice);

  /// mbe-api error code `refund.line_invoiced` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'{product} is on a live invoice. Cancel or adjust that invoice before refunding it.'**
  String apiErrorRefundLineInvoicedNoFolio(String product);

  /// mbe-api error code `refund.no_returnable_lines` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity to return on at least one line.'**
  String get apiErrorRefundNoReturnableLines;

  /// mbe-api error code `refund.not_confirmed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Only a confirmed refund has a receipt to print.'**
  String get apiErrorRefundNotConfirmed;

  /// mbe-api error code `refund.nothing_refundable` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Nothing on this order is left to refund.'**
  String get apiErrorRefundNothingRefundable;

  /// mbe-api error code `refund.order_not_completed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This order isn\'t completed, so it can\'t be refunded.'**
  String get apiErrorRefundOrderNotCompleted;

  /// mbe-api error code `refund.order_not_paid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This order isn\'t paid. Cancel it instead of refunding it.'**
  String get apiErrorRefundOrderNotPaid;

  /// mbe-api error code `sales_order.already_cancelled` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This order is already cancelled.'**
  String get apiErrorSalesOrderAlreadyCancelled;

  /// mbe-api error code `sales_order.below_min_quantity` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A product is below its minimum order of {min}.'**
  String apiErrorSalesOrderBelowMinQuantity(String min);

  /// mbe-api error code `sales_order.has_payment_applications` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This order has payments applied. Reverse them first.'**
  String get apiErrorSalesOrderHasPaymentApplications;

  /// mbe-api error code `sales_order.insufficient_stock` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Some lines don\'t have enough stock'**
  String get apiErrorSalesOrderInsufficientStock;

  /// mbe-api error code `sales_order.missing_delivery_details` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Delivery details are missing'**
  String get apiErrorSalesOrderMissingDeliveryDetails;

  /// mbe-api error code `sales_order.no_lines` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Add at least one line before confirming.'**
  String get apiErrorSalesOrderNoLines;

  /// mbe-api error code `sales_order.paid_cannot_cancel` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A paid order can\'t be cancelled. Refund it instead.'**
  String get apiErrorSalesOrderPaidCannotCancel;

  /// mbe-api error code `sales_order.zero_priced_lines` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Some lines have no price'**
  String get apiErrorSalesOrderZeroPricedLines;

  /// mbe-api error code `supplier_agreement.end_before_start` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The end date ({end}) is before the start date ({start}).'**
  String apiErrorSupplierAgreementEndBeforeStart(String end, String start);

  /// mbe-api error code `taxpayer_certificate.holder_mismatch` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The certificate belongs to {certificateTaxpayer}, not to {taxpayer}.'**
  String apiErrorTaxpayerCertificateHolderMismatch(
    String certificateTaxpayer,
    String taxpayer,
  );

  /// mbe-api error code `taxpayer_issuer.unknown` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The issuer {taxpayer} isn\'t registered.'**
  String apiErrorTaxpayerIssuerUnknown(String taxpayer);

  /// mbe-api error code `user.no_cash_drawer` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Your user has no cash drawer assigned.'**
  String get apiErrorUserNoCashDrawer;

  /// mbe-api error code `user.no_facility` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Your user has no facility assigned.'**
  String get apiErrorUserNoFacility;

  /// mbe-api error code `user.no_point_of_sale` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Your user has no point of sale assigned.'**
  String get apiErrorUserNoPointOfSale;

  /// mbe-api error code `user_profile.not_active` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'This profile is inactive and can\'t be applied.'**
  String get apiErrorUserProfileNotActive;

  /// mbe-api error code `warehouse.in_transit_location` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'An in-transit warehouse can\'t be used here.'**
  String get apiErrorWarehouseInTransitLocation;

  /// mbe-api error code `warehouse.in_transit_managed` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'In-transit warehouses are managed by the system and can\'t be edited.'**
  String get apiErrorWarehouseInTransitManaged;

  /// mbe-api error code `warehouse.required` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'Choose a warehouse. Your point of sale has none.'**
  String get apiErrorWarehouseRequired;

  /// mbe-api request-validation type `contact_name_blank` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The name can\'t be blank.'**
  String get apiValidationContactNameBlank;

  /// mbe-api request-validation type `email_address_invalid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a valid email address.'**
  String get apiValidationEmailAddressInvalid;

  /// mbe-api request-validation type `product_barcode_invalid` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The barcode must be empty or exactly 13 digits (EAN-13).'**
  String get apiValidationProductBarcodeInvalid;

  /// mbe-api request-validation type `product_code_has_whitespace` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The code can\'t contain spaces.'**
  String get apiValidationProductCodeHasWhitespace;

  /// mbe-api request-validation type `profile_duplicate_system_object` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'A permission appears twice in this profile.'**
  String get apiValidationProfileDuplicateSystemObject;

  /// mbe-api request-validation type `profile_unknown_system_object` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The profile has a permission the server doesn\'t recognize.'**
  String get apiValidationProfileUnknownSystemObject;

  /// mbe-api request-validation type `supplier_agreement_end_before_start` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The end date can\'t be before the start date.'**
  String get apiValidationSupplierAgreementEndBeforeStart;

  /// mbe-api request-validation type `user_id_not_alphanumeric` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'The username can only have letters and numbers.'**
  String get apiValidationUserIdNotAlphanumeric;

  /// Record noun for the API resource name `customer_address` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{address} other{addresses}}'**
  String apiResourceCustomerAddress(int count);

  /// Grammatical gender of the noun for `customer_address` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCustomerAddress;

  /// Record noun for the API resource name `customer_contact` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{contact} other{contacts}}'**
  String apiResourceCustomerContact(int count);

  /// Grammatical gender of the noun for `customer_contact` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCustomerContact;

  /// Record noun for the API resource name `customer_taxpayer` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{tax recipient} other{tax recipients}}'**
  String apiResourceCustomerTaxpayer(int count);

  /// Grammatical gender of the noun for `customer_taxpayer` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCustomerTaxpayer;

  /// Record noun for the API resource name `supplier_address` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{address} other{addresses}}'**
  String apiResourceSupplierAddress(int count);

  /// Grammatical gender of the noun for `supplier_address` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderSupplierAddress;

  /// Record noun for the API resource name `supplier_agreement` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{agreement} other{agreements}}'**
  String apiResourceSupplierAgreement(int count);

  /// Grammatical gender of the noun for `supplier_agreement` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSupplierAgreement;

  /// Record noun for the API resource name `supplier_bank_account` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{bank account} other{bank accounts}}'**
  String apiResourceSupplierBankAccount(int count);

  /// Grammatical gender of the noun for `supplier_bank_account` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderSupplierBankAccount;

  /// Record noun for the API resource name `supplier_contact` (spec 058), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{contact} other{contacts}}'**
  String apiResourceSupplierContact(int count);

  /// Grammatical gender of the noun for `supplier_contact` in Spanish: `feminine` or `masculine` (spec 058)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderSupplierContact;

  /// spec 059: Reverse dialog title, and the table action tooltip
  ///
  /// In en, this message translates to:
  /// **'Reverse application'**
  String get paymentReverseTitle;

  /// spec 059: Reverse dialog: names what is being reversed
  ///
  /// In en, this message translates to:
  /// **'{amount} applied to order #{order}.'**
  String paymentReverseSubject(String amount, String order);

  /// spec 059: Reverse dialog: mandatory reason field label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get paymentReverseReasonLabel;

  /// spec 059: Reverse dialog: refund caution (FR-004)
  ///
  /// In en, this message translates to:
  /// **'This order has refunds. Reversing the payment does not undo the refund.'**
  String get paymentReverseRefundWarning;

  /// spec 059: Reverse dialog: confirm button
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get paymentReverseConfirm;

  /// spec 059: Snackbar after a reversal
  ///
  /// In en, this message translates to:
  /// **'Application reversed'**
  String get paymentReverseDone;

  /// spec 059: Payment view: apply button
  ///
  /// In en, this message translates to:
  /// **'Apply to order'**
  String get paymentApplyAction;

  /// spec 059: Apply dialog title
  ///
  /// In en, this message translates to:
  /// **'Apply payment #{payment}'**
  String paymentApplyTitle(String payment);

  /// spec 059: Apply dialog header
  ///
  /// In en, this message translates to:
  /// **'Unapplied: {amount}'**
  String paymentApplyUnapplied(String amount);

  /// spec 059: Apply dialog: search hint
  ///
  /// In en, this message translates to:
  /// **'Order or folio…'**
  String get paymentApplySearchHint;

  /// spec 059: Apply dialog: folio column
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get paymentApplyColumnFolio;

  /// spec 059: Apply dialog: total column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get paymentApplyColumnTotal;

  /// spec 059: Apply dialog: balance column
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get paymentApplyColumnBalance;

  /// spec 059: Apply dialog: amount field label
  ///
  /// In en, this message translates to:
  /// **'Amount to apply'**
  String get paymentApplyAmountLabel;

  /// spec 059: Apply dialog: amount bound hint
  ///
  /// In en, this message translates to:
  /// **'Maximum {amount}'**
  String paymentApplyAmountMax(String amount);

  /// spec 059: Apply dialog: amount above the bound
  ///
  /// In en, this message translates to:
  /// **'It can\'t be more than {amount}.'**
  String paymentApplyAmountTooHigh(String amount);

  /// spec 059: Apply dialog: amount missing or zero
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get paymentApplyAmountInvalid;

  /// spec 059: Apply dialog: empty state
  ///
  /// In en, this message translates to:
  /// **'This customer has no orders to pay in {currency}.'**
  String paymentApplyEmpty(String currency);

  /// spec 059: Apply dialog: confirm button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get paymentApplyConfirm;

  /// spec 059: Snackbar after an application
  ///
  /// In en, this message translates to:
  /// **'Payment applied to #{order}'**
  String paymentApplyDone(String order);

  /// spec 059: Pagos list: record button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get paymentRecordAction;

  /// spec 059: Pagos list: record button on compact screens
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentRecordActionShort;

  /// spec 059: Record dialog: currency label
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get paymentRecordCurrencyLabel;

  /// spec 059: Record dialog: save button
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get paymentRecordSave;

  /// spec 059: Record dialog: save button while busy
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get paymentRecordSaving;

  /// spec 059: Record dialog: walk-in customer refused (FR-012)
  ///
  /// In en, this message translates to:
  /// **'Choose a named customer: the general public can\'t hold advances or credit payments.'**
  String get paymentRecordErrorWalkIn;

  /// spec 059: Record dialog: reference required
  ///
  /// In en, this message translates to:
  /// **'This method needs a reference.'**
  String get paymentRecordErrorReference;

  /// spec 059: Record dialog: amount missing or zero
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get paymentRecordErrorAmount;

  /// spec 059: Record dialog: cash without an open session (FR-015)
  ///
  /// In en, this message translates to:
  /// **'To record cash you need a cash session open today.'**
  String get paymentRecordErrorCashSession;

  /// spec 059: Record dialog: link next to the cash-session error
  ///
  /// In en, this message translates to:
  /// **'Go to cash sessions'**
  String get paymentRecordGoToSessions;

  /// spec 059: Record dialog: network failure after saving
  ///
  /// In en, this message translates to:
  /// **'We don\'t know whether the payment was recorded: the connection was lost. Look for it in Payments before trying again.'**
  String get paymentRecordUnknownResult;

  /// spec 059: Pedidos order header: payments button
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get salesOrderPaymentsButton;

  /// spec 059: Pedidos payments dialog title
  ///
  /// In en, this message translates to:
  /// **'Payments on order #{order}'**
  String salesOrderPaymentsTitle(String order);

  /// spec 059: Pedidos payments dialog: open the payment view
  ///
  /// In en, this message translates to:
  /// **'Open payment'**
  String get salesOrderPaymentOpenTooltip;

  /// spec 059: Apply dialog: search found nothing
  ///
  /// In en, this message translates to:
  /// **'No order matches the search.'**
  String get paymentApplyNoMatches;

  /// spec 060: nav label of the payment verification queue
  ///
  /// In en, this message translates to:
  /// **'Payment verification'**
  String get paymentVerificationMenuTitle;

  /// spec 060: queue empty state
  ///
  /// In en, this message translates to:
  /// **'There are no unverified payments for these filters.'**
  String get paymentVerificationEmpty;

  /// spec 060: queue method filter: every method
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentVerificationMethodAll;

  /// spec 060: queue facility filter: every facility
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentVerificationFacilityAll;

  /// spec 060: verify action (row icon tooltip and payment view button)
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get paymentVerifyAction;

  /// spec 060: reject action (row icon tooltip and payment view button)
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get paymentRejectAction;

  /// spec 060: verify dialog title
  ///
  /// In en, this message translates to:
  /// **'Verify payment'**
  String get paymentVerifyTitle;

  /// spec 060: reject dialog title
  ///
  /// In en, this message translates to:
  /// **'Reject payment'**
  String get paymentRejectTitle;

  /// spec 060: verify dialog: irreversibility notice
  ///
  /// In en, this message translates to:
  /// **'Confirm the money is in the bank. This can\'t be undone.'**
  String get paymentVerifyIrreversible;

  /// spec 060: reject dialog: reason field label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get paymentRejectReasonLabel;

  /// spec 060: reject dialog: what a rejection does
  ///
  /// In en, this message translates to:
  /// **'The payment stays unverified; the rejection is recorded with your name and the date.'**
  String get paymentRejectNote;

  /// spec 060: snackbar after a verification
  ///
  /// In en, this message translates to:
  /// **'Payment {id} verified.'**
  String paymentVerifiedSnack(String id);

  /// spec 060: snackbar after a rejection
  ///
  /// In en, this message translates to:
  /// **'Rejection recorded. Payment {id} stays unverified and stays in the verification list.'**
  String paymentRejectedSnack(String id);

  /// spec 060: verify dialog: network failure, result unknown
  ///
  /// In en, this message translates to:
  /// **'We don\'t know whether it was verified: the connection was lost. The list was refreshed.'**
  String get paymentVerifyUnknown;

  /// spec 060: reject dialog: network failure, result unknown
  ///
  /// In en, this message translates to:
  /// **'We don\'t know whether the rejection was recorded: the connection was lost. The list was refreshed.'**
  String get paymentRejectUnknown;

  /// spec 060: mbe-api error code `payment.already_verified`
  ///
  /// In en, this message translates to:
  /// **'Someone else already verified this payment.'**
  String get apiErrorPaymentAlreadyVerified;

  /// spec 061: navigation entry under Ventas (C1)
  ///
  /// In en, this message translates to:
  /// **'Delivery orders'**
  String get navDeliveryOrders;

  /// spec 061: detail app bar title (C4)
  ///
  /// In en, this message translates to:
  /// **'Delivery order {serial}'**
  String deliveryOrderTitle(String serial);

  /// spec 061: detail app bar title of a draft (C4)
  ///
  /// In en, this message translates to:
  /// **'Delivery order · Draft'**
  String get deliveryOrderTitleDraft;

  /// spec 061: folio shown when the order has no serial yet (C2)
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get deliveryOrderDraftFolio;

  /// spec 061: list empty state (C2)
  ///
  /// In en, this message translates to:
  /// **'No delivery orders match these filters.'**
  String get deliveryOrdersEmpty;

  /// spec 061: list search hint, digits only (C2)
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get deliveryOrdersSearchHint;

  /// spec 061: list notice title when the user has no facility (C2)
  ///
  /// In en, this message translates to:
  /// **'No facility configured'**
  String get deliveryOrdersNoFacilityTitle;

  /// spec 061: list notice message when the user has no facility (C2)
  ///
  /// In en, this message translates to:
  /// **'Your account has no facility assigned, so delivery orders cannot be listed. Ask your administrator to configure one on your user.'**
  String get deliveryOrdersNoFacilityMessage;

  /// spec 061: detail not-found / error action (C4)
  ///
  /// In en, this message translates to:
  /// **'Back to delivery orders'**
  String get deliveryOrderBackToList;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get deliveryOrderStatusDraft;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get deliveryOrderStatusPendingApproval;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get deliveryOrderStatusApproved;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get deliveryOrderStatusReadyForPickup;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get deliveryOrderStatusPickedUp;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'In preparation'**
  String get deliveryOrderStatusInPreparation;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get deliveryOrderStatusInTransit;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveryOrderStatusDelivered;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Partially delivered'**
  String get deliveryOrderStatusPartiallyDelivered;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get deliveryOrderStatusFailed;

  /// spec 061: delivery order status label (C11)
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get deliveryOrderStatusCancelled;

  /// spec 061: delivery order type label (C11)
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryOrderTypeDelivery;

  /// spec 061: delivery order type label (C11)
  ///
  /// In en, this message translates to:
  /// **'Store pickup'**
  String get deliveryOrderTypePickup;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get deliveryOrderColumnSerial;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get deliveryOrderColumnCustomer;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get deliveryOrderColumnType;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get deliveryOrderColumnScheduled;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get deliveryOrderColumnDestination;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get deliveryOrderColumnSalesOrders;

  /// spec 061: list column and detail fact label (C2, C4)
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get deliveryOrderColumnStatus;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get deliveryOrderFactFacility;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get deliveryOrderFactPriority;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get deliveryOrderFactContact;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get deliveryOrderFactComment;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'From order'**
  String get deliveryOrderFactParent;

  /// spec 061: detail fact / band label (C4)
  ///
  /// In en, this message translates to:
  /// **'Derived order'**
  String get deliveryOrderFactChild;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get deliveryOrderLineColumnCode;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get deliveryOrderLineColumnProduct;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get deliveryOrderLineColumnWarehouse;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get deliveryOrderLineColumnSalesOrder;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get deliveryOrderLineColumnOrdered;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Committed'**
  String get deliveryOrderLineColumnCommitted;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveryOrderLineColumnDelivered;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get deliveryOrderLineColumnReturned;

  /// spec 061: detail lines table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get deliveryOrderLineColumnOpen;

  /// spec 061: detail section title (C4)
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get deliveryOrderLinesTitle;

  /// spec 061: detail section title (C4)
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get deliveryOrderHistoryTitle;

  /// spec 061: detail section title (C4)
  ///
  /// In en, this message translates to:
  /// **'Proof of delivery'**
  String get deliveryOrderProofTitle;

  /// spec 061: proof section: receiver name label (C4)
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get deliveryOrderProofReceiver;

  /// spec 061: proof section and pickup dialog field label (C4, C9)
  ///
  /// In en, this message translates to:
  /// **'Identification shown'**
  String get deliveryOrderProofIdShown;

  /// spec 061: proof section: capture time label (C4)
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get deliveryOrderProofCapturedAt;

  /// spec 061: proof section: who captured it (C4)
  ///
  /// In en, this message translates to:
  /// **'Captured by'**
  String get deliveryOrderProofCapturedBy;

  /// spec 061: proof section load failure (C4)
  ///
  /// In en, this message translates to:
  /// **'The proof could not be loaded'**
  String get deliveryOrderProofLoadFailed;

  /// spec 061: proof thumbnail tooltip (C4)
  ///
  /// In en, this message translates to:
  /// **'Enlarge photo'**
  String get deliveryOrderProofEnlargeTooltip;

  /// spec 061: history section empty state (C4)
  ///
  /// In en, this message translates to:
  /// **'No history yet.'**
  String get deliveryOrderEventsEmpty;

  /// spec 061: detail rejection banner (C4)
  ///
  /// In en, this message translates to:
  /// **'Rejection reason: {reason}'**
  String deliveryOrderRejectionBanner(String reason);

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get deliveryOrderFilterStatus;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get deliveryOrderFilterType;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Scheduled date'**
  String get deliveryOrderFilterScheduled;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get deliveryOrderFilterCustomer;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get deliveryOrderFilterSalesOrder;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get deliveryOrderFilterFacility;

  /// spec 061 FR-003: the status filter's default, every non-terminal status (mbe-api#312)
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get deliveryOrderFilterActiveStatuses;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get deliveryOrderFilterAllStatuses;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get deliveryOrderFilterAllTypes;

  /// spec 061: list filter sheet label (C3)
  ///
  /// In en, this message translates to:
  /// **'My facility'**
  String get deliveryOrderFilterMyFacility;

  /// spec 061: list filter sheet: sale field hint (C3)
  ///
  /// In en, this message translates to:
  /// **'Sale number'**
  String get deliveryOrderFilterSalesOrderHint;

  /// spec 061: detail action (C4, C10)
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get deliveryOrderEditHeader;

  /// spec 061: detail action (C4, C7)
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get deliveryOrderAddLine;

  /// spec 061: detail primary action (C4)
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get deliveryOrderConfirmAction;

  /// spec 061: detail action (C4)
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get deliveryOrderCancelAction;

  /// spec 061: detail primary action (C4)
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get deliveryOrderRequeueAction;

  /// spec 061: detail primary action (C4)
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get deliveryOrderReadyAction;

  /// spec 061: detail primary action (C4, C9)
  ///
  /// In en, this message translates to:
  /// **'Hand over to customer'**
  String get deliveryOrderPickupAction;

  /// spec 061: dialog dismiss button (C5-C10)
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get deliveryOrderBackButton;

  /// spec 061: line row action tooltip (C4, C8)
  ///
  /// In en, this message translates to:
  /// **'Change quantity'**
  String get deliveryOrderLineEditTooltip;

  /// spec 061: line row action tooltip (C4, C8)
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get deliveryOrderLineRemoveTooltip;

  /// spec 061: confirm dialog title (C5)
  ///
  /// In en, this message translates to:
  /// **'Confirm delivery order?'**
  String get deliveryOrderConfirmTitle;

  /// spec 061: confirm dialog summary (C5)
  ///
  /// In en, this message translates to:
  /// **'{customer} · Scheduled {date} · {count, plural, one{# line} other{# lines}}'**
  String deliveryOrderConfirmSummary(String customer, String date, int count);

  /// spec 061: confirm dialog warning (C5)
  ///
  /// In en, this message translates to:
  /// **'Once confirmed, it can no longer be edited.'**
  String get deliveryOrderConfirmIrreversible;

  /// spec 061: hint beside the disabled Confirm button (C4, FR-016)
  ///
  /// In en, this message translates to:
  /// **'Add at least one line to confirm.'**
  String get deliveryOrderConfirmNeedsLines;

  /// spec 061: requeue dialog title (C5)
  ///
  /// In en, this message translates to:
  /// **'Reschedule order {serial}?'**
  String deliveryOrderRequeueTitle(String serial);

  /// spec 061: requeue dialog body (C5)
  ///
  /// In en, this message translates to:
  /// **'{customer}. The order goes back to In preparation and its quantities become open again.'**
  String deliveryOrderRequeueBody(String customer);

  /// spec 061: ready dialog title (C5)
  ///
  /// In en, this message translates to:
  /// **'Mark order {serial} ready for pickup?'**
  String deliveryOrderReadyTitle(String serial);

  /// spec 061: ready dialog body (C5)
  ///
  /// In en, this message translates to:
  /// **'{customer}. The customer will be able to come and pick the goods up.'**
  String deliveryOrderReadyBody(String customer);

  /// spec 061: cancel dialog title (C6)
  ///
  /// In en, this message translates to:
  /// **'Cancel order {serial}'**
  String deliveryOrderCancelTitle(String serial);

  /// spec 061: cancel dialog summary (C6)
  ///
  /// In en, this message translates to:
  /// **'{customer} · Scheduled {date}'**
  String deliveryOrderCancelSummary(String customer, String date);

  /// spec 061: cancel dialog reason field (C6)
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get deliveryOrderCancelReasonLabel;

  /// spec 061: add-line dialog title, step 1 (C7)
  ///
  /// In en, this message translates to:
  /// **'Add line · 1 of 2'**
  String get deliveryOrderAddLineStep1Title;

  /// spec 061: add-line dialog title, step 2 (C7)
  ///
  /// In en, this message translates to:
  /// **'Add line · 2 of 2 · Sale {serial}'**
  String deliveryOrderAddLineStep2Title(String serial);

  /// spec 061: add-line step 1 intro (C7)
  ///
  /// In en, this message translates to:
  /// **'Completed sales of {customer} at {facility}'**
  String deliveryOrderAddLineStep1Intro(String customer, String facility);

  /// spec 061: add-line step 1 search hint (C7)
  ///
  /// In en, this message translates to:
  /// **'Sale folio'**
  String get deliveryOrderAddLineSearchHint;

  /// spec 061: add-line step 1 table column (C7)
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get deliveryOrderAddLineSaleColumnSerial;

  /// spec 061: add-line step 1 table column (C7)
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get deliveryOrderAddLineSaleColumnDate;

  /// spec 061: add-line step 1 table column (C7)
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get deliveryOrderAddLineSaleColumnTotal;

  /// spec 061: add-line step 1 pagination (C7)
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get deliveryOrderAddLineLoadMore;

  /// spec 061: add-line step 2 table column (C7)
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get deliveryOrderAddLineColumnRemaining;

  /// spec 061: add-line step 2 table column (C7)
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get deliveryOrderAddLineColumnQuantity;

  /// spec 061: add-line step 2 back button (C7)
  ///
  /// In en, this message translates to:
  /// **'Another sale'**
  String get deliveryOrderAddLineAnotherSale;

  /// spec 061: add-line step 2 submit button (C7)
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get deliveryOrderAddLineSubmit;

  /// spec 061: add-line step 1 empty state (C7)
  ///
  /// In en, this message translates to:
  /// **'This customer has no sales with goods left to deliver at this facility.'**
  String get deliveryOrderAddLineEmptySales;

  /// spec 061: add-line step 2 empty state (C7)
  ///
  /// In en, this message translates to:
  /// **'This sale has nothing left to deliver.'**
  String get deliveryOrderAddLineEmptyLines;

  /// spec 061: add-line quantity field validation (C7)
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0 and at most {remaining}.'**
  String deliveryOrderAddLineQuantityInvalid(String remaining);

  /// spec 061: line quantity dialog title (C8)
  ///
  /// In en, this message translates to:
  /// **'Change quantity'**
  String get deliveryOrderLineQuantityTitle;

  /// spec 061: line quantity dialog hint above the field (C8)
  ///
  /// In en, this message translates to:
  /// **'Ordered on the sale: {quantity}'**
  String deliveryOrderLineQuantityOrdered(String quantity);

  /// spec 061: line quantity dialog field label (C8)
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get deliveryOrderLineQuantityLabel;

  /// spec 061: line quantity field validation (C8)
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0.'**
  String get deliveryOrderLineQuantityInvalid;

  /// spec 061: remove-line confirmation title (C8)
  ///
  /// In en, this message translates to:
  /// **'Remove {product} from the order?'**
  String deliveryOrderLineRemoveTitle(String product);

  /// spec 061: remove-line confirmation body (C8)
  ///
  /// In en, this message translates to:
  /// **'The quantity becomes available for delivery again.'**
  String get deliveryOrderLineRemoveBody;

  /// spec 061: remove-line confirmation button (C8)
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deliveryOrderLineRemoveAction;

  /// spec 061: pickup dialog title (C9)
  ///
  /// In en, this message translates to:
  /// **'Hand over to customer · Order {serial}'**
  String deliveryOrderPickupTitle(String serial);

  /// spec 061: pickup dialog field label (C9)
  ///
  /// In en, this message translates to:
  /// **'Receiver name'**
  String get deliveryOrderPickupNameLabel;

  /// spec 061: pickup dialog field label (C9)
  ///
  /// In en, this message translates to:
  /// **'Identification shown'**
  String get deliveryOrderPickupIdLabel;

  /// spec 061: pickup dialog field label (C9)
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get deliveryOrderPickupPhotoLabel;

  /// spec 061: pickup dialog photo button (C9)
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get deliveryOrderPickupChooseFile;

  /// spec 061: pickup dialog clear-file tooltip (C9)
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get deliveryOrderPickupClearFile;

  /// spec 061: pickup dialog confirm button (C9)
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get deliveryOrderPickupSubmit;

  /// spec 061: header dialog title (C10)
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get deliveryOrderHeaderTitle;

  /// spec 061: header dialog field label (C10)
  ///
  /// In en, this message translates to:
  /// **'Scheduled date'**
  String get deliveryOrderHeaderScheduledLabel;

  /// spec 061: header dialog field label (C10)
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get deliveryOrderHeaderPriorityLabel;

  /// spec 061: header dialog field label (C10)
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get deliveryOrderHeaderDestinationLabel;

  /// spec 061: header dialog field label (C10)
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get deliveryOrderHeaderContactLabel;

  /// spec 061: header dialog field label (C10)
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get deliveryOrderHeaderCommentLabel;

  /// spec 061: header dialog priority validation (C10)
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number, 0 or more.'**
  String get deliveryOrderHeaderPriorityInvalid;

  /// spec 061: header dialog: read-only destination of a pickup order (C10)
  ///
  /// In en, this message translates to:
  /// **'Store {facility}'**
  String deliveryOrderHeaderPickupDestination(String facility);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} confirmed'**
  String deliveryOrderSnackConfirmed(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} cancelled'**
  String deliveryOrderSnackCancelled(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} rescheduled'**
  String deliveryOrderSnackRequeued(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} ready for pickup'**
  String deliveryOrderSnackReady(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} handed over to the customer'**
  String deliveryOrderSnackPickedUp(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Order {serial} header saved'**
  String deliveryOrderSnackHeaderSaved(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Line added to order {serial}'**
  String deliveryOrderSnackLineAdded(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Quantity updated on order {serial}'**
  String deliveryOrderSnackLineUpdated(String serial);

  /// spec 061: snackbar after the action succeeds
  ///
  /// In en, this message translates to:
  /// **'Line removed from order {serial}'**
  String deliveryOrderSnackLineRemoved(String serial);

  /// spec 061: action network failure, result unknown (FR-022)
  ///
  /// In en, this message translates to:
  /// **'We don\'t know whether it completed: the connection was lost. The order was refreshed.'**
  String get deliveryOrderActionUnknown;

  /// spec 061: mbe-api error code `delivery_order.insufficient_notice` (R10)
  ///
  /// In en, this message translates to:
  /// **'At least {minHours} h of notice are required. Earliest date: {earliest}.'**
  String apiErrorDeliveryOrderInsufficientNotice(
    String minHours,
    String earliest,
  );

  /// spec 061: mbe-api error code `delivery_order.no_lines` (R10)
  ///
  /// In en, this message translates to:
  /// **'The delivery order has no lines.'**
  String get apiErrorDeliveryOrderNoLines;

  /// spec 061: mbe-api error code `delivery_order.not_failed` (R10)
  ///
  /// In en, this message translates to:
  /// **'Only a failed order can be rescheduled.'**
  String get apiErrorDeliveryOrderNotFailed;

  /// mbe-api error code `delivery_order.on_itinerary` (mbe-api#311)
  ///
  /// In en, this message translates to:
  /// **'This order is on an open delivery itinerary. Remove it from the itinerary before cancelling it.'**
  String get apiErrorDeliveryOrderOnItinerary;

  /// spec 061: mbe-api error code `delivery_order.proof_incomplete` (R10)
  ///
  /// In en, this message translates to:
  /// **'The proof is incomplete: enter who received the goods and the identification they showed.'**
  String get apiErrorDeliveryOrderProofIncomplete;

  /// spec 062: navigation entry under Logística (C1)
  ///
  /// In en, this message translates to:
  /// **'Delivery approval'**
  String get navDeliveryOrderApproval;

  /// spec 062: queue column (C2)
  ///
  /// In en, this message translates to:
  /// **'Prio.'**
  String get deliveryOrderApprovalColumnPriority;

  /// spec 062: queue empty state (C2)
  ///
  /// In en, this message translates to:
  /// **'No delivery orders are waiting for approval.'**
  String get deliveryOrderApprovalEmpty;

  /// spec 062: queue notice title when the user has no facility (FR-004)
  ///
  /// In en, this message translates to:
  /// **'No facility configured'**
  String get deliveryOrderApprovalNoFacilityTitle;

  /// spec 062: queue notice message when the user has no facility (FR-004)
  ///
  /// In en, this message translates to:
  /// **'Your account has no facility assigned. Delivery approval shows your facility\'s orders. Ask your administrator to configure one on your user.'**
  String get deliveryOrderApprovalNoFacilityMessage;

  /// spec 062: queue not-allowed state after a 403 (C2)
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to delivery approval.'**
  String get deliveryOrderApprovalForbidden;

  /// spec 062: row tooltip, detail button and dialog confirm (C2, C3, C7)
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get deliveryOrderApproveAction;

  /// spec 062: row tooltip, detail button and dialog confirm (C2, C4, C7)
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get deliveryOrderRejectAction;

  /// spec 062: approve dialog title (C3)
  ///
  /// In en, this message translates to:
  /// **'Approve delivery order {serial}?'**
  String deliveryOrderApproveTitle(String serial);

  /// spec 062: approve dialog note for a delivery (FR-008)
  ///
  /// In en, this message translates to:
  /// **'It will move to In preparation and appear for the warehouse.'**
  String get deliveryOrderApproveNextDelivery;

  /// spec 062: approve dialog note for a pickup (FR-008)
  ///
  /// In en, this message translates to:
  /// **'It will move to Approved; then it is marked ready for pickup.'**
  String get deliveryOrderApproveNextPickup;

  /// spec 062: reject dialog title (C4)
  ///
  /// In en, this message translates to:
  /// **'Reject delivery order {serial}'**
  String deliveryOrderRejectTitle(String serial);

  /// spec 062: reject dialog summary (C4)
  ///
  /// In en, this message translates to:
  /// **'{customer} · Scheduled {date}'**
  String deliveryOrderRejectSummary(String customer, String date);

  /// spec 062: reject dialog reason field (C4)
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get deliveryOrderRejectReasonLabel;

  /// spec 062: reject dialog note (FR-011)
  ///
  /// In en, this message translates to:
  /// **'The order goes back to its author as a draft so they can fix it and confirm it again. The reason stays on the order.'**
  String get deliveryOrderRejectNote;

  /// spec 062: snackbar after an approval (FR-009)
  ///
  /// In en, this message translates to:
  /// **'Order {serial} approved: {status}'**
  String deliveryOrderSnackApproved(String serial, String status);

  /// spec 062: snackbar after a rejection (FR-012)
  ///
  /// In en, this message translates to:
  /// **'Order {serial} rejected. It went back to draft with the reason.'**
  String deliveryOrderSnackRejected(String serial);

  /// spec 062: mbe-api error code `delivery_order.not_pending_approval` (R9)
  ///
  /// In en, this message translates to:
  /// **'This order is no longer pending approval.'**
  String get apiErrorDeliveryOrderNotPendingApproval;

  /// spec 063: navigation entry under Logística (C1) and screen title
  ///
  /// In en, this message translates to:
  /// **'For delivery'**
  String get navForDelivery;

  /// spec 063: label of the period filter (C3)
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get forDeliveryPeriodLabel;

  /// spec 063: period option, before yesterday
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get forDeliveryPeriodEarlier;

  /// spec 063: period option
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get forDeliveryPeriodYesterday;

  /// spec 063: period option, the default
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get forDeliveryPeriodToday;

  /// spec 063: period option
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get forDeliveryPeriodTomorrow;

  /// spec 063: period option
  ///
  /// In en, this message translates to:
  /// **'Day after tomorrow'**
  String get forDeliveryPeriodDayAfter;

  /// spec 063: period option, later than the day after tomorrow or with no date
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get forDeliveryPeriodLater;

  /// spec 063: single-day period option with its date and line count (C3)
  ///
  /// In en, this message translates to:
  /// **'{label} · {date} ({total})'**
  String forDeliveryPeriodOptionDated(String label, String date, int total);

  /// spec 063: open-ended period option with its line count (C3)
  ///
  /// In en, this message translates to:
  /// **'{label} ({total})'**
  String forDeliveryPeriodOptionUndated(String label, int total);

  /// spec 063: scheduled date of a line whose order has none (FR-005)
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get forDeliveryNoDate;

  /// spec 063: empty state (C5)
  ///
  /// In en, this message translates to:
  /// **'No deliveries pending for this period.'**
  String get forDeliveryEmpty;

  /// spec 063: table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Prio.'**
  String get forDeliveryColumnPriority;

  /// spec 063: table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get forDeliveryColumnProduct;

  /// spec 063: table column (C4)
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get forDeliveryColumnWarehouse;

  /// spec 063: table column, quantity still to load (C4)
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get forDeliveryColumnOpenQuantity;

  /// spec 064: detail button and list row action that open the delivery ticket (U1, U2)
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get deliveryOrderViewTicket;

  /// spec 064: detail button that opens the Letter-size delivery order (U1)
  ///
  /// In en, this message translates to:
  /// **'View letter format'**
  String get deliveryOrderViewLetter;

  /// spec 064: title of the warehouse chooser (U5)
  ///
  /// In en, this message translates to:
  /// **'Which lines to print?'**
  String get deliveryTicketScopeTitle;

  /// spec 064: chooser option that prints every line (U5)
  ///
  /// In en, this message translates to:
  /// **'All warehouses'**
  String get deliveryTicketScopeAll;

  /// spec 064: preview title of the delivery or pickup ticket
  ///
  /// In en, this message translates to:
  /// **'Delivery ticket · {folio}'**
  String documentDeliveryTicketTitle(String folio);

  /// spec 064: preview title of a ticket limited to one warehouse
  ///
  /// In en, this message translates to:
  /// **'Delivery ticket · {folio} · {warehouse}'**
  String documentDeliveryTicketWarehouseTitle(String folio, String warehouse);

  /// spec 064: preview title of the Letter-size delivery order
  ///
  /// In en, this message translates to:
  /// **'Delivery order · {folio} (letter)'**
  String documentDeliveryOrderLetterTitle(String folio);

  /// spec 064: mbe-api error code `delivery_order.not_approved` (R9)
  ///
  /// In en, this message translates to:
  /// **'The delivery order isn\'t approved yet, so it can\'t be printed.'**
  String get apiErrorDeliveryOrderNotApproved;

  /// spec 064: mbe-api error code `delivery_order.unknown_warehouse` (R9)
  ///
  /// In en, this message translates to:
  /// **'The chosen warehouse doesn\'t exist.'**
  String get apiErrorDeliveryOrderUnknownWarehouse;

  /// spec 064: mbe-api error code `delivery_order.no_lines_from_warehouse` (R9)
  ///
  /// In en, this message translates to:
  /// **'No line of this order leaves from the chosen warehouse.'**
  String get apiErrorDeliveryOrderNoLinesFromWarehouse;

  /// spec 065: Series section title on the taxpayer issuer detail
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get taxpayerBatchesSectionTitle;

  /// spec 065: Series section title with the number of series
  ///
  /// In en, this message translates to:
  /// **'Series ({count})'**
  String taxpayerBatchesSectionTitleWithCount(int count);

  /// spec 065: empty state of the Series section
  ///
  /// In en, this message translates to:
  /// **'This issuer has no series. Without a series of the right type it can\'t issue that document.'**
  String get taxpayerBatchesEmpty;

  /// spec 065: Series table column
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get taxpayerBatchColumnSeries;

  /// spec 065: Series table column: the document type
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get taxpayerBatchColumnType;

  /// spec 065: Series table column: the print template name
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get taxpayerBatchColumnTemplate;

  /// spec 065: Series table column and tooltip: documents already use the series
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get taxpayerBatchColumnInUse;

  /// spec 065: series dialog title in create mode
  ///
  /// In en, this message translates to:
  /// **'New series'**
  String get taxpayerBatchDialogCreateTitle;

  /// spec 065: series dialog title in read-only mode
  ///
  /// In en, this message translates to:
  /// **'View series'**
  String get taxpayerBatchDialogViewTitle;

  /// spec 065: series dialog title in edit mode
  ///
  /// In en, this message translates to:
  /// **'Edit series'**
  String get taxpayerBatchDialogEditTitle;

  /// spec 065: series field label
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get taxpayerBatchSeriesLabel;

  /// spec 065: document type field label
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get taxpayerBatchTypeLabel;

  /// spec 065: template name field label
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get taxpayerBatchTemplateNameLabel;

  /// spec 065: logo file name field label
  ///
  /// In en, this message translates to:
  /// **'Logo (file name)'**
  String get taxpayerBatchLogoLabel;

  /// spec 065: header height field label
  ///
  /// In en, this message translates to:
  /// **'Header height (mm)'**
  String get taxpayerBatchHeaderHeightLabel;

  /// spec 065: footer height field label
  ///
  /// In en, this message translates to:
  /// **'Footer height (mm)'**
  String get taxpayerBatchFooterHeightLabel;

  /// spec 065: note shown when the series is locked
  ///
  /// In en, this message translates to:
  /// **'Documents have already been issued with this series; only the template can change.'**
  String get taxpayerBatchInUseNote;

  /// spec 065: bank accounts group title
  ///
  /// In en, this message translates to:
  /// **'Bank accounts'**
  String get taxpayerBatchAccountsTitle;

  /// spec 065: bank account field label
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get taxpayerBatchAccountBank;

  /// spec 065: bank account number field label
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get taxpayerBatchAccountNumber;

  /// spec 065: bank account CLABE field label
  ///
  /// In en, this message translates to:
  /// **'CLABE'**
  String get taxpayerBatchAccountClabe;

  /// spec 065: bank account currency field label
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get taxpayerBatchAccountCurrency;

  /// spec 065: button to add a bank account row
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get taxpayerBatchAddAccount;

  /// spec 065: tooltip to move a bank account up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get taxpayerBatchMoveAccountUp;

  /// spec 065: tooltip to move a bank account down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get taxpayerBatchMoveAccountDown;

  /// spec 065: tooltip to remove a bank account row
  ///
  /// In en, this message translates to:
  /// **'Remove account'**
  String get taxpayerBatchRemoveAccount;

  /// spec 065: bank accounts group when empty in read-only mode
  ///
  /// In en, this message translates to:
  /// **'No bank accounts'**
  String get taxpayerBatchNoAccounts;

  /// spec 065: close button of the read-only series dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get taxpayerBatchCloseButton;

  /// spec 065: delete confirmation title
  ///
  /// In en, this message translates to:
  /// **'Delete series?'**
  String get taxpayerBatchDeleteTitle;

  /// spec 065: delete confirmation message
  ///
  /// In en, this message translates to:
  /// **'Series {series} ({type}) will be deleted.'**
  String taxpayerBatchDeleteMessage(String series, String type);

  /// spec 065: client validation: series blank
  ///
  /// In en, this message translates to:
  /// **'Enter the series.'**
  String get taxpayerBatchSeriesRequiredError;

  /// spec 065: client validation: series longer than 10
  ///
  /// In en, this message translates to:
  /// **'The series can have at most 10 characters.'**
  String get taxpayerBatchSeriesTooLongError;

  /// spec 065: client validation: no document type
  ///
  /// In en, this message translates to:
  /// **'Choose the document type.'**
  String get taxpayerBatchTypeRequiredError;

  /// spec 065: client validation: template name blank
  ///
  /// In en, this message translates to:
  /// **'Enter the template name.'**
  String get taxpayerBatchTemplateNameRequiredError;

  /// spec 065: client validation: template name longer than 50
  ///
  /// In en, this message translates to:
  /// **'The template name can have at most 50 characters.'**
  String get taxpayerBatchTemplateNameTooLongError;

  /// spec 065: client validation: height not a whole number >= 0
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number, 0 or more.'**
  String get taxpayerBatchHeightInvalidError;

  /// spec 065: label of the fiscal document kind Invoice
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get fiscalDocumentKindInvoice;

  /// spec 065: label of the fiscal document kind FeeReceipt
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get fiscalDocumentKindFeeReceipt;

  /// spec 065: label of the fiscal document kind RentReceipt
  ///
  /// In en, this message translates to:
  /// **'Rent receipt'**
  String get fiscalDocumentKindRentReceipt;

  /// spec 065: label of the fiscal document kind DebitNote
  ///
  /// In en, this message translates to:
  /// **'Debit note'**
  String get fiscalDocumentKindDebitNote;

  /// spec 065: label of the fiscal document kind CreditNote
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get fiscalDocumentKindCreditNote;

  /// spec 065: label of the fiscal document kind PaymentReceipt
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get fiscalDocumentKindPaymentReceipt;

  /// spec 065: label of the fiscal document kind AdvancePaymentsApplied
  ///
  /// In en, this message translates to:
  /// **'Advance payments applied'**
  String get fiscalDocumentKindAdvancePaymentsApplied;

  /// spec 065: label of a fiscal document type code this app does not know
  ///
  /// In en, this message translates to:
  /// **'Unknown type ({code})'**
  String fiscalDocumentKindUnknown(int code);

  /// spec 065: mbe-api error code `taxpayer_batch.in_use` with action `update`
  ///
  /// In en, this message translates to:
  /// **'The series is already used by issued documents; only its template can change.'**
  String get apiErrorTaxpayerBatchInUseUpdate;

  /// spec 065: mbe-api error code `taxpayer_batch.in_use` with action `delete`
  ///
  /// In en, this message translates to:
  /// **'The series is already used by issued documents and can\'t be deleted.'**
  String get apiErrorTaxpayerBatchInUseDelete;

  /// spec 065: mbe-api request-validation type `taxpayer_batch_series_blank`
  ///
  /// In en, this message translates to:
  /// **'The series can\'t be blank.'**
  String get apiValidationTaxpayerBatchSeriesBlank;

  /// Record noun for the API resource name `taxpayer_batch` (spec 065), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{series} other{series}}'**
  String apiResourceTaxpayerBatch(int count);

  /// Grammatical gender of the noun for `taxpayer_batch` in Spanish: `feminine` or `masculine` (spec 065)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderTaxpayerBatch;

  /// spec 065: banner headline when saving a series fails
  ///
  /// In en, this message translates to:
  /// **'The series couldn\'t be saved.'**
  String get taxpayerBatchSaveFailed;

  /// spec 065: banner headline when deleting a series fails
  ///
  /// In en, this message translates to:
  /// **'The series couldn\'t be deleted.'**
  String get taxpayerBatchDeleteFailed;

  /// spec 066: navFiscalDocuments
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navFiscalDocuments;

  /// spec 066: fiscalDocumentTitle
  ///
  /// In en, this message translates to:
  /// **'Invoice {folio}'**
  String fiscalDocumentTitle(String folio);

  /// spec 066: fiscalDocumentTitleKind
  ///
  /// In en, this message translates to:
  /// **'{kind} {folio}'**
  String fiscalDocumentTitleKind(String kind, String folio);

  /// spec 066: fiscalDocumentTitleDraft
  ///
  /// In en, this message translates to:
  /// **'Draft #{id}'**
  String fiscalDocumentTitleDraft(int id);

  /// spec 066: fiscalDocumentDraftFolio
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get fiscalDocumentDraftFolio;

  /// spec 066: fiscalDocumentsEmpty
  ///
  /// In en, this message translates to:
  /// **'There are no invoices yet.'**
  String get fiscalDocumentsEmpty;

  /// spec 066: fiscalDocumentsSearchHint
  ///
  /// In en, this message translates to:
  /// **'Folio, UUID, recipient RFC or name'**
  String get fiscalDocumentsSearchHint;

  /// spec 066: fiscalDocumentBackToList
  ///
  /// In en, this message translates to:
  /// **'Back to invoices'**
  String get fiscalDocumentBackToList;

  /// spec 066: fiscalDocumentNotFound
  ///
  /// In en, this message translates to:
  /// **'We could not find this document.'**
  String get fiscalDocumentNotFound;

  /// spec 066: fiscalDocumentLoadFailed
  ///
  /// In en, this message translates to:
  /// **'The document could not be loaded.'**
  String get fiscalDocumentLoadFailed;

  /// spec 066: fiscalDocumentStatusDraft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get fiscalDocumentStatusDraft;

  /// spec 066: fiscalDocumentStatusSealed
  ///
  /// In en, this message translates to:
  /// **'Sealed'**
  String get fiscalDocumentStatusSealed;

  /// spec 066: fiscalDocumentStatusIssued
  ///
  /// In en, this message translates to:
  /// **'Stamped'**
  String get fiscalDocumentStatusIssued;

  /// spec 066: fiscalDocumentStatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get fiscalDocumentStatusCancelled;

  /// spec 066: fiscalDocumentColFolio
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get fiscalDocumentColFolio;

  /// spec 066: fiscalDocumentColType
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fiscalDocumentColType;

  /// spec 066: fiscalDocumentColIssuer
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fiscalDocumentColIssuer;

  /// spec 066: fiscalDocumentColRecipient
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get fiscalDocumentColRecipient;

  /// spec 066: fiscalDocumentColIssued
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fiscalDocumentColIssued;

  /// spec 066: fiscalDocumentColStatus
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fiscalDocumentColStatus;

  /// spec 066: fiscalDocumentColTotal
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fiscalDocumentColTotal;

  /// spec 066: fiscalDocumentFacetStatus
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fiscalDocumentFacetStatus;

  /// spec 066: fiscalDocumentFacetType
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fiscalDocumentFacetType;

  /// spec 066: fiscalDocumentFacetIssuer
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fiscalDocumentFacetIssuer;

  /// spec 066: fiscalDocumentFacetIssued
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fiscalDocumentFacetIssued;

  /// spec 066: fiscalDocumentFacetAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fiscalDocumentFacetAll;

  /// spec 066: fiscalDocumentDateFacetHelper
  ///
  /// In en, this message translates to:
  /// **'Drafts have no issue date and do not appear when filtering by date.'**
  String get fiscalDocumentDateFacetHelper;

  /// spec 066: fiscalDocumentBannerSealed
  ///
  /// In en, this message translates to:
  /// **'Sealed, no fiscal validity yet.'**
  String get fiscalDocumentBannerSealed;

  /// spec 066: fiscalDocumentBannerReadOnlyKind
  ///
  /// In en, this message translates to:
  /// **'This type of document can only be viewed.'**
  String get fiscalDocumentBannerReadOnlyKind;

  /// spec 066: fiscalDocumentBannerCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled on {date}.'**
  String fiscalDocumentBannerCancelled(String date);

  /// spec 066: fiscalDocumentNoCustomerNote
  ///
  /// In en, this message translates to:
  /// **'This draft has no customer: the recipient cannot be changed and orders cannot be added.'**
  String get fiscalDocumentNoCustomerNote;

  /// spec 066: fiscalDocumentFactIssuer
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fiscalDocumentFactIssuer;

  /// spec 066: fiscalDocumentFactRecipient
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get fiscalDocumentFactRecipient;

  /// spec 066: fiscalDocumentFactCustomer
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get fiscalDocumentFactCustomer;

  /// spec 066: fiscalDocumentFactFacility
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get fiscalDocumentFactFacility;

  /// spec 066: fiscalDocumentFactSeriesFolio
  ///
  /// In en, this message translates to:
  /// **'Series and folio'**
  String get fiscalDocumentFactSeriesFolio;

  /// spec 066: fiscalDocumentFactIssued
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fiscalDocumentFactIssued;

  /// spec 066: fiscalDocumentFactPaymentTerms
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get fiscalDocumentFactPaymentTerms;

  /// spec 066: fiscalDocumentFactPaymentForm
  ///
  /// In en, this message translates to:
  /// **'Payment form'**
  String get fiscalDocumentFactPaymentForm;

  /// spec 066: fiscalDocumentFactUsage
  ///
  /// In en, this message translates to:
  /// **'CFDI use'**
  String get fiscalDocumentFactUsage;

  /// spec 066: fiscalDocumentFactCurrency
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get fiscalDocumentFactCurrency;

  /// spec 066: fiscalDocumentFactReference
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get fiscalDocumentFactReference;

  /// spec 066: fiscalDocumentFactComment
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fiscalDocumentFactComment;

  /// spec 066: fiscalDocumentFactUuid
  ///
  /// In en, this message translates to:
  /// **'UUID'**
  String get fiscalDocumentFactUuid;

  /// spec 066: fiscalDocumentFactStamped
  ///
  /// In en, this message translates to:
  /// **'Stamp date'**
  String get fiscalDocumentFactStamped;

  /// spec 066: fiscalDocumentFactRegime
  ///
  /// In en, this message translates to:
  /// **'Regime'**
  String get fiscalDocumentFactRegime;

  /// spec 066: fiscalDocumentFactPostalCode
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get fiscalDocumentFactPostalCode;

  /// spec 066: fiscalDocumentFactIssuedOnConfirm
  ///
  /// In en, this message translates to:
  /// **'when confirmed'**
  String get fiscalDocumentFactIssuedOnConfirm;

  /// spec 066: fiscalDocumentTermsPue
  ///
  /// In en, this message translates to:
  /// **'Payment in a single installment (PUE)'**
  String get fiscalDocumentTermsPue;

  /// spec 066: fiscalDocumentTermsPpd
  ///
  /// In en, this message translates to:
  /// **'Payment in installments or deferred (PPD)'**
  String get fiscalDocumentTermsPpd;

  /// spec 066: fiscalDocumentLinesTitle
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get fiscalDocumentLinesTitle;

  /// spec 066: fiscalDocumentLineQuantity
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fiscalDocumentLineQuantity;

  /// spec 066: fiscalDocumentLineUnit
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fiscalDocumentLineUnit;

  /// spec 066: fiscalDocumentLineSatKey
  ///
  /// In en, this message translates to:
  /// **'SAT key'**
  String get fiscalDocumentLineSatKey;

  /// spec 066: fiscalDocumentLineDescription
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fiscalDocumentLineDescription;

  /// spec 066: fiscalDocumentLinePrice
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get fiscalDocumentLinePrice;

  /// spec 066: fiscalDocumentLineDiscount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get fiscalDocumentLineDiscount;

  /// spec 066: fiscalDocumentLineTax
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get fiscalDocumentLineTax;

  /// spec 066: fiscalDocumentLineAmount
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fiscalDocumentLineAmount;

  /// spec 066: fiscalDocumentLineInternalCode
  ///
  /// In en, this message translates to:
  /// **'Internal code: {code}'**
  String fiscalDocumentLineInternalCode(String code);

  /// spec 066: fiscalDocumentLineFromOrder
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get fiscalDocumentLineFromOrder;

  /// spec 066: fiscalDocumentLinesEmpty
  ///
  /// In en, this message translates to:
  /// **'The document has no lines.'**
  String get fiscalDocumentLinesEmpty;

  /// spec 066: fiscalDocumentTaxIva16
  ///
  /// In en, this message translates to:
  /// **'16 %'**
  String get fiscalDocumentTaxIva16;

  /// spec 066: fiscalDocumentTaxZero
  ///
  /// In en, this message translates to:
  /// **'0 %'**
  String get fiscalDocumentTaxZero;

  /// spec 066: fiscalDocumentTaxExempt
  ///
  /// In en, this message translates to:
  /// **'Exempt'**
  String get fiscalDocumentTaxExempt;

  /// spec 066: fiscalDocumentTaxOther
  ///
  /// In en, this message translates to:
  /// **'{rate}'**
  String fiscalDocumentTaxOther(String rate);

  /// spec 066: fiscalDocumentRelationsTitle
  ///
  /// In en, this message translates to:
  /// **'Related documents'**
  String get fiscalDocumentRelationsTitle;

  /// spec 066: fiscalDocumentTotalSubtotal
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get fiscalDocumentTotalSubtotal;

  /// spec 066: fiscalDocumentTotalDiscount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get fiscalDocumentTotalDiscount;

  /// spec 066: fiscalDocumentTotalTax
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get fiscalDocumentTotalTax;

  /// spec 066: fiscalDocumentTotalTotal
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fiscalDocumentTotalTotal;

  /// spec 066: fiscalDocumentTotalEstimated
  ///
  /// In en, this message translates to:
  /// **'Total (estimated)'**
  String get fiscalDocumentTotalEstimated;

  /// spec 066: fiscalDocumentRelationSubstitution
  ///
  /// In en, this message translates to:
  /// **'04 · Substitution of a cancelled CFDI'**
  String get fiscalDocumentRelationSubstitution;

  /// spec 066: fiscalDocumentRelationAdvance
  ///
  /// In en, this message translates to:
  /// **'07 · Application of an advance'**
  String get fiscalDocumentRelationAdvance;

  /// spec 066: fiscalDocumentRelationCreditNote
  ///
  /// In en, this message translates to:
  /// **'01 · Credit note'**
  String get fiscalDocumentRelationCreditNote;

  /// spec 066: fiscalDocumentNewAction
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get fiscalDocumentNewAction;

  /// spec 066: fiscalDocumentEditHeader
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get fiscalDocumentEditHeader;

  /// spec 066: fiscalDocumentAddOrder
  ///
  /// In en, this message translates to:
  /// **'Add order'**
  String get fiscalDocumentAddOrder;

  /// spec 066: fiscalDocumentAddProduct
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get fiscalDocumentAddProduct;

  /// spec 066: fiscalDocumentAddRelation
  ///
  /// In en, this message translates to:
  /// **'Add relation'**
  String get fiscalDocumentAddRelation;

  /// spec 066: fiscalDocumentConfirmAction
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get fiscalDocumentConfirmAction;

  /// spec 066: fiscalDocumentReopenAction
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get fiscalDocumentReopenAction;

  /// spec 066: fiscalDocumentViewPdf
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get fiscalDocumentViewPdf;

  /// spec 066: fiscalDocumentDownloadXml
  ///
  /// In en, this message translates to:
  /// **'Download XML'**
  String get fiscalDocumentDownloadXml;

  /// spec 066: fiscalDocumentNewTitle
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get fiscalDocumentNewTitle;

  /// spec 066: fiscalDocumentNewCustomer
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get fiscalDocumentNewCustomer;

  /// spec 066: fiscalDocumentNewRecipient
  ///
  /// In en, this message translates to:
  /// **'Recipient RFC'**
  String get fiscalDocumentNewRecipient;

  /// spec 066: fiscalDocumentNewNoTaxpayers
  ///
  /// In en, this message translates to:
  /// **'This customer has no registered RFC.'**
  String get fiscalDocumentNewNoTaxpayers;

  /// spec 066: fiscalDocumentNewCreate
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get fiscalDocumentNewCreate;

  /// spec 066: fiscalDocumentHeaderTitle
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get fiscalDocumentHeaderTitle;

  /// spec 066: fiscalDocumentHeaderRecipient
  ///
  /// In en, this message translates to:
  /// **'Recipient (RFC)'**
  String get fiscalDocumentHeaderRecipient;

  /// spec 066: fiscalDocumentHeaderSeries
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get fiscalDocumentHeaderSeries;

  /// spec 066: fiscalDocumentHeaderUsage
  ///
  /// In en, this message translates to:
  /// **'CFDI use'**
  String get fiscalDocumentHeaderUsage;

  /// spec 066: fiscalDocumentHeaderTerms
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get fiscalDocumentHeaderTerms;

  /// spec 066: fiscalDocumentHeaderForm
  ///
  /// In en, this message translates to:
  /// **'Payment form'**
  String get fiscalDocumentHeaderForm;

  /// spec 066: fiscalDocumentHeaderIssued
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fiscalDocumentHeaderIssued;

  /// spec 066: fiscalDocumentHeaderFacility
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get fiscalDocumentHeaderFacility;

  /// spec 066: fiscalDocumentHeaderReference
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get fiscalDocumentHeaderReference;

  /// spec 066: fiscalDocumentHeaderComment
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fiscalDocumentHeaderComment;

  /// spec 066: fiscalDocumentHeaderSeriesLocked
  ///
  /// In en, this message translates to:
  /// **'The series cannot change once the folio is assigned.'**
  String get fiscalDocumentHeaderSeriesLocked;

  /// spec 066: fiscalDocumentHeaderFormPpd
  ///
  /// In en, this message translates to:
  /// **'99 — To be defined'**
  String get fiscalDocumentHeaderFormPpd;

  /// spec 066: fiscalDocumentHeaderIssuedHelper
  ///
  /// In en, this message translates to:
  /// **'Empty: the confirmation date is used. If set, it must be within the last 72 hours.'**
  String get fiscalDocumentHeaderIssuedHelper;

  /// spec 066: fiscalDocumentHeaderIssuedOutOfRange
  ///
  /// In en, this message translates to:
  /// **'The date must be within the last 72 hours and not in the future.'**
  String get fiscalDocumentHeaderIssuedOutOfRange;

  /// spec 066: fiscalDocumentHeaderSaved
  ///
  /// In en, this message translates to:
  /// **'Header updated.'**
  String get fiscalDocumentHeaderSaved;

  /// spec 066: fiscalDocumentLineDialogTitle
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get fiscalDocumentLineDialogTitle;

  /// spec 066: fiscalDocumentLineFieldQuantity
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fiscalDocumentLineFieldQuantity;

  /// spec 066: fiscalDocumentLineFieldPrice
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get fiscalDocumentLineFieldPrice;

  /// spec 066: fiscalDocumentLineFieldDiscount
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get fiscalDocumentLineFieldDiscount;

  /// spec 066: fiscalDocumentLineFieldTax
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get fiscalDocumentLineFieldTax;

  /// spec 066: fiscalDocumentLineFieldCode
  ///
  /// In en, this message translates to:
  /// **'Internal code'**
  String get fiscalDocumentLineFieldCode;

  /// spec 066: fiscalDocumentLineFieldName
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fiscalDocumentLineFieldName;

  /// spec 066: fiscalDocumentLineFieldComment
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get fiscalDocumentLineFieldComment;

  /// spec 066: fiscalDocumentLineNameHelper
  ///
  /// In en, this message translates to:
  /// **'If left blank, it resets to the product name.'**
  String get fiscalDocumentLineNameHelper;

  /// spec 066: fiscalDocumentLineQuantityInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0.'**
  String get fiscalDocumentLineQuantityInvalid;

  /// spec 066: fiscalDocumentLinePriceInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a price of 0 or more.'**
  String get fiscalDocumentLinePriceInvalid;

  /// spec 066: fiscalDocumentLineDiscountInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a discount between 0 and 100.'**
  String get fiscalDocumentLineDiscountInvalid;

  /// spec 066: fiscalDocumentLineCodeTooLong
  ///
  /// In en, this message translates to:
  /// **'The internal code can be up to 35 characters.'**
  String get fiscalDocumentLineCodeTooLong;

  /// spec 066: fiscalDocumentRemoveLineTitle
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get fiscalDocumentRemoveLineTitle;

  /// spec 066: fiscalDocumentRemoveLineBody
  ///
  /// In en, this message translates to:
  /// **'Remove this line from the document?'**
  String get fiscalDocumentRemoveLineBody;

  /// spec 066: fiscalDocumentRemoveAction
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get fiscalDocumentRemoveAction;

  /// spec 066: fiscalDocumentAddOrderTitle
  ///
  /// In en, this message translates to:
  /// **'Add order'**
  String get fiscalDocumentAddOrderTitle;

  /// spec 066: fiscalDocumentAddOrderSearch
  ///
  /// In en, this message translates to:
  /// **'Search orders'**
  String get fiscalDocumentAddOrderSearch;

  /// spec 066: fiscalDocumentAddOrderEmpty
  ///
  /// In en, this message translates to:
  /// **'The customer has no completed orders.'**
  String get fiscalDocumentAddOrderEmpty;

  /// spec 066: fiscalDocumentOrderAdded
  ///
  /// In en, this message translates to:
  /// **'The lines of order {folio} were added.'**
  String fiscalDocumentOrderAdded(String folio);

  /// spec 066: fiscalDocumentAddProductTitle
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get fiscalDocumentAddProductTitle;

  /// spec 066: fiscalDocumentAddProductPicker
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get fiscalDocumentAddProductPicker;

  /// spec 066: fiscalDocumentProductAdded
  ///
  /// In en, this message translates to:
  /// **'Product added.'**
  String get fiscalDocumentProductAdded;

  /// spec 066: fiscalDocumentAddRelationTitle
  ///
  /// In en, this message translates to:
  /// **'Add relation'**
  String get fiscalDocumentAddRelationTitle;

  /// spec 066: fiscalDocumentRelationType
  ///
  /// In en, this message translates to:
  /// **'Relation type'**
  String get fiscalDocumentRelationType;

  /// spec 066: fiscalDocumentRelationDocument
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get fiscalDocumentRelationDocument;

  /// spec 066: fiscalDocumentRelationSearch
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get fiscalDocumentRelationSearch;

  /// spec 066: fiscalDocumentRelationEmpty
  ///
  /// In en, this message translates to:
  /// **'There are no documents to relate.'**
  String get fiscalDocumentRelationEmpty;

  /// spec 066: fiscalDocumentRelationAdded
  ///
  /// In en, this message translates to:
  /// **'Relation added.'**
  String get fiscalDocumentRelationAdded;

  /// spec 066: fiscalDocumentRemoveRelationTitle
  ///
  /// In en, this message translates to:
  /// **'Remove relation'**
  String get fiscalDocumentRemoveRelationTitle;

  /// spec 066: fiscalDocumentRemoveRelationBody
  ///
  /// In en, this message translates to:
  /// **'Remove this related document?'**
  String get fiscalDocumentRemoveRelationBody;

  /// spec 066: fiscalDocumentConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Confirm document'**
  String get fiscalDocumentConfirmTitle;

  /// spec 066: fiscalDocumentConfirmBody
  ///
  /// In en, this message translates to:
  /// **'The next folio of series {series} will be assigned and the document will be sealed. After that it can only be reopened while it is not stamped.'**
  String fiscalDocumentConfirmBody(String series);

  /// #655: confirming a reopened document
  ///
  /// In en, this message translates to:
  /// **'The document keeps folio {folio} and will be sealed. After that it can only be reopened while it is not stamped.'**
  String fiscalDocumentConfirmBodyKeepsFolio(String folio);

  /// spec 066: fiscalDocumentConfirmed (spec 073: kind placeholder)
  ///
  /// In en, this message translates to:
  /// **'{kind} {folio} sealed.'**
  String fiscalDocumentConfirmed(String kind, String folio);

  /// spec 066: fiscalDocumentReopenTitle
  ///
  /// In en, this message translates to:
  /// **'Reopen document'**
  String get fiscalDocumentReopenTitle;

  /// spec 066: fiscalDocumentReopenBody
  ///
  /// In en, this message translates to:
  /// **'The document goes back to draft and keeps folio {folio}. The seal is discarded.'**
  String fiscalDocumentReopenBody(String folio);

  /// spec 066: fiscalDocumentReopened (spec 073: kind placeholder)
  ///
  /// In en, this message translates to:
  /// **'{kind} {folio} reopened.'**
  String fiscalDocumentReopened(String kind, String folio);

  /// spec 066: fiscalDocumentXmlSaved
  ///
  /// In en, this message translates to:
  /// **'XML saved.'**
  String get fiscalDocumentXmlSaved;

  /// spec 066: fiscalDocumentUnknownResult
  ///
  /// In en, this message translates to:
  /// **'We do not know if it completed: the connection was lost. The document was refreshed.'**
  String get fiscalDocumentUnknownResult;

  /// mbe-api error code `fiscal_document.not_issued` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'This document has not been stamped yet, so it has no PDF or XML and cannot be cancelled.'**
  String get apiErrorFiscalDocumentNotIssued;

  /// mbe-api error code `fiscal_document.version_not_printable` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'This document is CFDI version {version} and cannot be printed.'**
  String apiErrorFiscalDocumentVersionNotPrintable(String version);

  /// mbe-api error code `fiscal_document.not_stamped` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'This document is not stamped, so its PDF cannot be generated.'**
  String get apiErrorFiscalDocumentNotStamped;

  /// mbe-api error code `fiscal_document.xml_unavailable` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The XML of this document is not available.'**
  String get apiErrorFiscalDocumentXmlUnavailable;

  /// mbe-api error code `fiscal_document.issuer_has_no_series` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The issuer has no series for this type of document. Create one on the issuer and try again.'**
  String get apiErrorFiscalDocumentIssuerHasNoSeries;

  /// mbe-api error code `fiscal_document.series_not_of_type` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Series {batch} is not for this type of document.'**
  String apiErrorFiscalDocumentSeriesNotOfType(String batch);

  /// mbe-api error code `fiscal_document.recipient_not_linked` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'That RFC is not registered on the customer.'**
  String get apiErrorFiscalDocumentRecipientNotLinked;

  /// mbe-api error code `fiscal_document.field_not_for_type` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Some fields do not apply to this type of document.'**
  String get apiErrorFiscalDocumentFieldNotForType;

  /// mbe-api error code `fiscal_document.unknown_facility` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The chosen facility does not exist.'**
  String get apiErrorFiscalDocumentUnknownFacility;

  /// mbe-api error code `fiscal_document.series_locked` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The series cannot be changed because the invoice already has a folio.'**
  String get apiErrorFiscalDocumentSeriesLocked;

  /// mbe-api error code `fiscal_document.unknown_usage` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'CFDI use {usage} does not exist.'**
  String apiErrorFiscalDocumentUnknownUsage(String usage);

  /// mbe-api error code `fiscal_document.issue_date_out_of_range` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The issue date must be within the last 72 hours and not in the future.'**
  String get apiErrorFiscalDocumentIssueDateOutOfRange;

  /// mbe-api error code `fiscal_document.not_draft` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'This document is no longer a draft and cannot be changed.'**
  String get apiErrorFiscalDocumentNotDraft;

  /// mbe-api error code `fiscal_document.not_sealed` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Only a sealed document that is not being stamped can be stamped or reopened.'**
  String get apiErrorFiscalDocumentNotSealed;

  /// mbe-api error code `fiscal_document.type_not_supported` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'This type of document cannot be changed here.'**
  String get apiErrorFiscalDocumentTypeNotSupported;

  /// mbe-api error code `fiscal_document.order_not_invoiceable` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'That order cannot be invoiced: it must be completed and not cancelled.'**
  String get apiErrorFiscalDocumentOrderNotInvoiceable;

  /// mbe-api error code `fiscal_document.no_invoiceable_lines` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'That order has no lines left to invoice.'**
  String get apiErrorFiscalDocumentNoInvoiceableLines;

  /// mbe-api error code `fiscal_document.product_unpriced` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The product is not on the customer’s price list.'**
  String get apiErrorFiscalDocumentProductUnpriced;

  /// mbe-api error code `fiscal_document.quantity_exceeds_invoiceable` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Only {remaining} are left to invoice on this order line.'**
  String apiErrorFiscalDocumentQuantityExceedsInvoiceable(String remaining);

  /// mbe-api error code `fiscal_document.quantity_exceeds_invoiceable` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Line {line}: only {remaining} are left to invoice on this order line.'**
  String apiErrorFiscalDocumentQuantityExceedsInvoiceableLine(
    String line,
    String remaining,
  );

  /// mbe-api error code `fiscal_document.relation_not_allowed` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'That document cannot be related to this invoice: it must have the same issuer and recipient and the status the relation type requires.'**
  String get apiErrorFiscalDocumentRelationNotAllowed;

  /// mbe-api error code `fiscal_document.already_related` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'That document is already related to this invoice.'**
  String get apiErrorFiscalDocumentAlreadyRelated;

  /// mbe-api error code `fiscal_document.relation_types_mixed` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'An invoice can only have relations of one type.'**
  String get apiErrorFiscalDocumentRelationTypesMixed;

  /// mbe-api error code `fiscal_document.no_lines` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The document has no lines.'**
  String get apiErrorFiscalDocumentNoLines;

  /// mbe-api error code `fiscal_document.line_missing_sat_key` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Line {line}: the SAT product key or unit is missing.'**
  String apiErrorFiscalDocumentLineMissingSatKey(String line);

  /// mbe-api error code `fiscal_document.line_quantity_not_positive` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Line {line}: the quantity must be greater than 0.'**
  String apiErrorFiscalDocumentLineQuantityNotPositive(String line);

  /// mbe-api error code `fiscal_document.recipient_incomplete` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The recipient’s tax data is incomplete (name, regime or postal code).'**
  String get apiErrorFiscalDocumentRecipientIncomplete;

  /// mbe-api error code `fiscal_document.no_valid_certificate` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The issuer has no valid certificate to seal or cancel with.'**
  String get apiErrorFiscalDocumentNoValidCertificate;

  /// mbe-api error code `fiscal_document.series_missing` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'Series {batch} no longer exists.'**
  String apiErrorFiscalDocumentSeriesMissing(String batch);

  /// mbe-api error code `fiscal_document.certificate_cannot_sign` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The issuer’s certificate cannot sign this document.'**
  String get apiErrorFiscalDocumentCertificateCannotSign;

  /// mbe-api request-validation type `fiscal_document_tax_rate_invalid` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The VAT rate must be 16 %, 0 % or exempt.'**
  String get apiValidationFiscalDocumentTaxRateInvalid;

  /// mbe-api request-validation type `fiscal_document_payment_form_unknown` (spec 066)
  ///
  /// In en, this message translates to:
  /// **'The payment form is not valid.'**
  String get apiValidationFiscalDocumentPaymentFormUnknown;

  /// Record noun for the API resource name `fiscal_document_line` (spec 066), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{invoice line} other{invoice lines}}'**
  String apiResourceFiscalDocumentLine(int count);

  /// Grammatical gender of the noun for `fiscal_document_line` in Spanish (spec 066)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderFiscalDocumentLine;

  /// Record noun for the API resource name `fiscal_document_relation` (spec 066), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{related document} other{related documents}}'**
  String apiResourceFiscalDocumentRelation(int count);

  /// Grammatical gender of the noun for `fiscal_document_relation` in Spanish (spec 066)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderFiscalDocumentRelation;

  /// spec 066: fiscalDocumentAddOrderIntro
  ///
  /// In en, this message translates to:
  /// **'Completed orders of {customer}. Pick the one to invoice.'**
  String fiscalDocumentAddOrderIntro(String customer);

  /// spec 066: fiscalDocumentAddOrderColFolio
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get fiscalDocumentAddOrderColFolio;

  /// spec 066: fiscalDocumentAddOrderColDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fiscalDocumentAddOrderColDate;

  /// spec 066: fiscalDocumentAddOrderColTotal
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fiscalDocumentAddOrderColTotal;

  /// spec 066: fiscalDocumentAddOrderLoadMore
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get fiscalDocumentAddOrderLoadMore;

  /// spec 066: fiscalDocumentHeaderIssuedOnConfirm
  ///
  /// In en, this message translates to:
  /// **'When confirmed'**
  String get fiscalDocumentHeaderIssuedOnConfirm;

  /// spec 066: fiscalDocumentHeaderPickIssued
  ///
  /// In en, this message translates to:
  /// **'Pick date and time'**
  String get fiscalDocumentHeaderPickIssued;

  /// spec 066: fiscalDocumentHeaderReferenceTooLong
  ///
  /// In en, this message translates to:
  /// **'The reference can be up to 25 characters.'**
  String get fiscalDocumentHeaderReferenceTooLong;

  /// spec 066: fiscalDocumentHeaderCommentTooLong
  ///
  /// In en, this message translates to:
  /// **'The notes can be up to 1000 characters.'**
  String get fiscalDocumentHeaderCommentTooLong;

  /// spec 066: fiscalDocumentHeaderTermsPue
  ///
  /// In en, this message translates to:
  /// **'PUE'**
  String get fiscalDocumentHeaderTermsPue;

  /// spec 066: fiscalDocumentHeaderTermsPpd
  ///
  /// In en, this message translates to:
  /// **'PPD'**
  String get fiscalDocumentHeaderTermsPpd;

  /// spec 066: fiscalDocumentLineEditTooltip
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get fiscalDocumentLineEditTooltip;

  /// spec 066: fiscalDocumentLineRemoveTooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get fiscalDocumentLineRemoveTooltip;

  /// spec 066: fiscalDocumentRelationRemoveTooltip
  ///
  /// In en, this message translates to:
  /// **'Remove relation'**
  String get fiscalDocumentRelationRemoveTooltip;

  /// spec 067: navigation group
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventoryGroup;

  /// spec 077: navigation group
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get navOperationGroup;

  /// spec 077: navigation group
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get navFinanceGroup;

  /// spec 077: navigation group; the administration screens, not the theme mode
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get navSystemGroup;

  /// spec 067: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Warehouse receipts'**
  String get navInventoryReceipts;

  /// spec 067: detail title, confirmed or cancelled
  ///
  /// In en, this message translates to:
  /// **'Receipt {folio}'**
  String inventoryReceiptTitle(String folio);

  /// spec 067: detail title of a draft
  ///
  /// In en, this message translates to:
  /// **'Receipt · Draft #{id}'**
  String inventoryReceiptTitleDraft(String id);

  /// detail title of a receipt cancelled before it got a folio (#334)
  ///
  /// In en, this message translates to:
  /// **'Receipt · #{id}'**
  String inventoryReceiptTitleUnnumbered(String id);

  /// spec 067: status label
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get inventoryDocumentStatusDraft;

  /// tooltip and screen-reader label of the draft icon before a draft's #id in list Folio columns (#337)
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get documentDraftMarker;

  /// spec 067: status label
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get inventoryDocumentStatusCompleted;

  /// spec 067: status label
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get inventoryDocumentStatusCancelled;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryReceiptColFolio;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryReceiptColWarehouse;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryReceiptColFacility;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Purchase order'**
  String get inventoryReceiptColPurchaseOrder;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryReceiptColStatus;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryReceiptColCreator;

  /// spec 067: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inventoryReceiptColDate;

  /// spec 067: filter facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryReceiptFacetStatus;

  /// spec 067: filter facet
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryReceiptFacetWarehouse;

  /// spec 067: filter facet, no selection
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryReceiptFacetAll;

  /// spec 067: list empty state
  ///
  /// In en, this message translates to:
  /// **'There are no warehouse receipts'**
  String get inventoryReceiptEmpty;

  /// spec 067: list filtered-empty state
  ///
  /// In en, this message translates to:
  /// **'No receipt matches the filters.'**
  String get inventoryReceiptFilteredEmpty;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryReceiptFactStatus;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryReceiptFactFolio;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryReceiptFactWarehouse;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryReceiptFactFacility;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Purchase order'**
  String get inventoryReceiptFactPurchaseOrder;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inventoryReceiptFactComment;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryReceiptFactCreatedBy;

  /// spec 067: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Modified by'**
  String get inventoryReceiptFactModifiedBy;

  /// spec 067: detail lines section title
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get inventoryReceiptLinesTitle;

  /// spec 067: lines table header
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryReceiptLineColCode;

  /// spec 067: lines table header
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryReceiptLineColProduct;

  /// spec 067: lines table header
  ///
  /// In en, this message translates to:
  /// **'Quantity received'**
  String get inventoryReceiptLineColQuantity;

  /// spec 067: lines table header, linked receipts
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get inventoryReceiptLineColOrdered;

  /// spec 067: lines table header, linked receipts
  ///
  /// In en, this message translates to:
  /// **'Received in other receipts'**
  String get inventoryReceiptLineColElsewhere;

  /// spec 067: empty draft lines text
  ///
  /// In en, this message translates to:
  /// **'Add the products received.'**
  String get inventoryReceiptLinesEmpty;

  /// spec 067: shown when the user has no facility
  ///
  /// In en, this message translates to:
  /// **'Your user has no facility assigned.'**
  String get inventoryDocumentNoFacility;

  /// spec 067: list action
  ///
  /// In en, this message translates to:
  /// **'New receipt'**
  String get inventoryReceiptNewAction;

  /// spec 067: detail action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryReceiptEditHeader;

  /// spec 067: detail action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryReceiptAddProduct;

  /// spec 067: detail action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get inventoryReceiptConfirm;

  /// spec 067: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt'**
  String get inventoryReceiptCancel;

  /// spec 067: detail action
  ///
  /// In en, this message translates to:
  /// **'Complementary receipt'**
  String get inventoryReceiptComplementary;

  /// spec 067: line row icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit quantity'**
  String get inventoryReceiptLineEditTooltip;

  /// spec 067: line row icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get inventoryReceiptLineRemoveTooltip;

  /// spec 067: new-receipt dialog title
  ///
  /// In en, this message translates to:
  /// **'New receipt'**
  String get inventoryReceiptNewTitle;

  /// spec 067: new-receipt dialog submit
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get inventoryReceiptNewSubmit;

  /// spec 067: header dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryReceiptEditHeaderTitle;

  /// spec 067: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryReceiptFieldWarehouse;

  /// spec 067: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inventoryReceiptFieldComment;

  /// spec 067: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryReceiptFieldProduct;

  /// spec 067: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryReceiptFieldQuantity;

  /// spec 067: read-only warehouse hint on a linked receipt
  ///
  /// In en, this message translates to:
  /// **'Fixed: purchase order'**
  String get inventoryReceiptWarehouseFixed;

  /// spec 067: add-line dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryReceiptAddProductTitle;

  /// spec 067: add-line dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryReceiptAddProductSubmit;

  /// spec 067: line quantity dialog title
  ///
  /// In en, this message translates to:
  /// **'Line quantity'**
  String get inventoryReceiptLineQuantityTitle;

  /// spec 067: remove-line prompt title
  ///
  /// In en, this message translates to:
  /// **'Remove {product} from the receipt?'**
  String inventoryReceiptRemoveTitle(String product);

  /// spec 067: remove-line prompt body
  ///
  /// In en, this message translates to:
  /// **'The line is removed from the draft.'**
  String get inventoryReceiptRemoveBody;

  /// spec 067: remove-line prompt button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inventoryReceiptRemoveAction;

  /// spec 067: confirm prompt title
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get inventoryReceiptConfirmTitle;

  /// spec 067: confirm prompt body (R11)
  ///
  /// In en, this message translates to:
  /// **'Confirming the receipt assigns a folio and adds the stock to the warehouse. It can\'t be edited afterwards.'**
  String get inventoryReceiptConfirmBody;

  /// spec 067: confirm prompt button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get inventoryReceiptConfirmAction;

  /// spec 067: prompt dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get inventoryReceiptBack;

  /// spec 067: cancel prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt'**
  String get inventoryReceiptCancelTitle;

  /// spec 067: cancel prompt body for a draft (R11)
  ///
  /// In en, this message translates to:
  /// **'Cancelling the draft adds no stock to the warehouse.'**
  String get inventoryReceiptCancelDraftBody;

  /// spec 067: cancel prompt body for a confirmed receipt (R11)
  ///
  /// In en, this message translates to:
  /// **'Cancelling the receipt removes from the warehouse the stock it added.'**
  String get inventoryReceiptCancelCompletedBody;

  /// spec 067: cancel prompt button
  ///
  /// In en, this message translates to:
  /// **'Cancel receipt'**
  String get inventoryReceiptCancelAction;

  /// spec 067: over-receipt warning line
  ///
  /// In en, this message translates to:
  /// **'Over-received {code}: {excess} (received {received} of {ordered} ordered)'**
  String inventoryReceiptOverReceipt(
    String code,
    String excess,
    String received,
    String ordered,
  );

  /// spec 067: cost notice after confirm or cancel
  ///
  /// In en, this message translates to:
  /// **'Costs were updated with exceptions.'**
  String get inventoryReceiptCostNotice;

  /// spec 067: cost notice close tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get inventoryReceiptCostNoticeClose;

  /// mbe-api#322: purchase_cost.zero_price warning
  ///
  /// In en, this message translates to:
  /// **'{code} is priced at 0; its cost was not changed.'**
  String inventoryReceiptCostZeroPrice(String code);

  /// mbe-api#322: purchase_cost.not_restored warning
  ///
  /// In en, this message translates to:
  /// **'The cost of {code} was not restored: receipt {receipt} changed it since.'**
  String inventoryReceiptCostNotRestored(String code, String receipt);

  /// spec 067: product added to the insufficient-stock refusal
  ///
  /// In en, this message translates to:
  /// **'Product: {code}'**
  String inventoryReceiptRefusalProduct(String code);

  /// spec 067: error under a receipt quantity field that is not above 0
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0.'**
  String get inventoryReceiptQuantityInvalid;

  /// spec 067: button on the receipt not-found and load-failed views
  ///
  /// In en, this message translates to:
  /// **'Back to warehouse receipts'**
  String get inventoryReceiptBackToList;

  /// spec 068: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Warehouse issues'**
  String get navInventoryIssues;

  /// spec 068: detail title, confirmed or cancelled
  ///
  /// In en, this message translates to:
  /// **'Issue {folio}'**
  String inventoryIssueTitle(String folio);

  /// spec 068: detail title of a draft
  ///
  /// In en, this message translates to:
  /// **'Issue · Draft #{id}'**
  String inventoryIssueTitleDraft(String id);

  /// detail title of an issue cancelled before it got a folio (#334)
  ///
  /// In en, this message translates to:
  /// **'Issue · #{id}'**
  String inventoryIssueTitleUnnumbered(String id);

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryIssueColFolio;

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryIssueColWarehouse;

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryIssueColFacility;

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryIssueColStatus;

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryIssueColCreator;

  /// spec 068: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inventoryIssueColDate;

  /// spec 068: filter facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryIssueFacetStatus;

  /// spec 068: filter facet
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryIssueFacetWarehouse;

  /// spec 068: filter facet: no value
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryIssueFacetAll;

  /// spec 068: empty list
  ///
  /// In en, this message translates to:
  /// **'There are no warehouse issues'**
  String get inventoryIssueEmpty;

  /// spec 068: filtered-empty list
  ///
  /// In en, this message translates to:
  /// **'No issue matches the filters.'**
  String get inventoryIssueFilteredEmpty;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryIssueFactStatus;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryIssueFactFolio;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryIssueFactWarehouse;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryIssueFactFacility;

  /// spec 068: detail fact, only when the issue is linked to a supplier return
  ///
  /// In en, this message translates to:
  /// **'Supplier return #{id}'**
  String inventoryIssueFactSupplierReturn(String id);

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Reason / notes'**
  String get inventoryIssueFactComment;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryIssueFactCreatedBy;

  /// spec 068: detail fact
  ///
  /// In en, this message translates to:
  /// **'Modified by'**
  String get inventoryIssueFactModifiedBy;

  /// spec 068: lines table title
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get inventoryIssueLinesTitle;

  /// spec 068: lines table column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryIssueLineColCode;

  /// spec 068: lines table column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryIssueLineColProduct;

  /// spec 068: lines table column
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryIssueLineColQuantity;

  /// spec 068: empty draft lines
  ///
  /// In en, this message translates to:
  /// **'Add the products that leave the warehouse.'**
  String get inventoryIssueLinesEmpty;

  /// spec 068: list action
  ///
  /// In en, this message translates to:
  /// **'New issue'**
  String get inventoryIssueNewAction;

  /// spec 068: detail action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryIssueEditHeader;

  /// spec 068: detail action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryIssueAddProduct;

  /// spec 068: detail action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get inventoryIssueConfirm;

  /// spec 068: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inventoryIssueCancel;

  /// spec 068: line action tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit quantity'**
  String get inventoryIssueLineEditTooltip;

  /// spec 068: line action tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get inventoryIssueLineRemoveTooltip;

  /// spec 068: new-issue dialog title
  ///
  /// In en, this message translates to:
  /// **'New issue'**
  String get inventoryIssueNewTitle;

  /// spec 068: new-issue dialog submit
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get inventoryIssueNewSubmit;

  /// spec 068: header dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryIssueEditHeaderTitle;

  /// spec 068: dialog field
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryIssueFieldWarehouse;

  /// spec 068: dialog field
  ///
  /// In en, this message translates to:
  /// **'Reason / notes'**
  String get inventoryIssueFieldComment;

  /// spec 068: hint of the notes field
  ///
  /// In en, this message translates to:
  /// **'e.g. shrinkage, damage, internal use'**
  String get inventoryIssueFieldCommentHint;

  /// spec 068: dialog field
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryIssueFieldProduct;

  /// spec 068: dialog field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryIssueFieldQuantity;

  /// spec 068: add-line dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryIssueAddProductTitle;

  /// spec 068: add-line dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryIssueAddProductSubmit;

  /// spec 068: quantity dialog title
  ///
  /// In en, this message translates to:
  /// **'Line quantity'**
  String get inventoryIssueLineQuantityTitle;

  /// spec 068: remove-line prompt title
  ///
  /// In en, this message translates to:
  /// **'Remove {product} from the issue?'**
  String inventoryIssueRemoveTitle(String product);

  /// spec 068: remove-line prompt body
  ///
  /// In en, this message translates to:
  /// **'The line is deleted from the draft.'**
  String get inventoryIssueRemoveBody;

  /// spec 068: remove-line prompt action
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inventoryIssueRemoveAction;

  /// spec 068: confirm prompt title
  ///
  /// In en, this message translates to:
  /// **'Confirm issue'**
  String get inventoryIssueConfirmTitle;

  /// spec 068: confirm prompt body
  ///
  /// In en, this message translates to:
  /// **'Confirming assigns a folio and takes the stock out of {warehouse}. It can\'t be edited afterwards.'**
  String inventoryIssueConfirmBody(String warehouse);

  /// spec 068: confirm prompt action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get inventoryIssueConfirmAction;

  /// spec 068: cancel prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel issue'**
  String get inventoryIssueCancelTitle;

  /// spec 068: cancel prompt body for a draft (#338)
  ///
  /// In en, this message translates to:
  /// **'Cancelling the draft takes no stock out of {warehouse}.'**
  String inventoryIssueCancelDraftBody(String warehouse);

  /// spec 068: cancel prompt body for a confirmed issue
  ///
  /// In en, this message translates to:
  /// **'Cancelling issue {folio} puts back into {warehouse} the stock it took out.'**
  String inventoryIssueCancelCompletedBody(String folio, String warehouse);

  /// spec 068: cancel prompt action
  ///
  /// In en, this message translates to:
  /// **'Cancel issue'**
  String get inventoryIssueCancelAction;

  /// spec 068: product and warehouse added to the insufficient-stock refusal
  ///
  /// In en, this message translates to:
  /// **'Product: {code} · Warehouse: {warehouse}'**
  String inventoryIssueRefusalProductWarehouse(String code, String warehouse);

  /// spec 068: error under an issue quantity field that is not above 0
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0.'**
  String get inventoryIssueQuantityInvalid;

  /// spec 068: button on the issue not-found and load-failed views
  ///
  /// In en, this message translates to:
  /// **'Back to warehouse issues'**
  String get inventoryIssueBackToList;

  /// spec 068: prompt dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get inventoryIssueBack;

  /// spec 067: mbe-api error code `inventory_receipt.warehouse_fixed`
  ///
  /// In en, this message translates to:
  /// **'A purchase order\'s receipt can\'t move to another warehouse.'**
  String get apiErrorInventoryReceiptWarehouseFixed;

  /// spec 067: mbe-api error code `inventory_receipt.complementary_unavailable`, reason no_purchase_order
  ///
  /// In en, this message translates to:
  /// **'The receipt isn\'t linked to a purchase order.'**
  String get apiErrorInventoryReceiptComplementaryNoPurchaseOrder;

  /// spec 067: mbe-api error code `inventory_receipt.complementary_unavailable`, reason purchase_order_cancelled
  ///
  /// In en, this message translates to:
  /// **'The purchase order is cancelled.'**
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderCancelled;

  /// spec 067: mbe-api error code `inventory_receipt.complementary_unavailable`, reason purchase_order_not_completed
  ///
  /// In en, this message translates to:
  /// **'The purchase order isn\'t completed yet.'**
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderNotCompleted;

  /// spec 067: mbe-api error code `inventory_receipt.complementary_unavailable`, reason purchase_order_fully_received
  ///
  /// In en, this message translates to:
  /// **'The purchase order was already fully received in this warehouse.'**
  String get apiErrorInventoryReceiptComplementaryPurchaseOrderFullyReceived;

  /// spec 067: mbe-api error code `inventory_receipt.complementary_unavailable`, unknown or missing reason
  ///
  /// In en, this message translates to:
  /// **'No complementary receipt can be created for this receipt.'**
  String get apiErrorInventoryReceiptComplementaryUnavailable;

  /// spec 067: mbe-api error code `inventory_document.insufficient_stock`
  ///
  /// In en, this message translates to:
  /// **'Not enough stock: {requested} required, {available} available.'**
  String apiErrorInventoryDocumentInsufficientStock(
    String requested,
    String available,
  );

  /// spec 067: mbe-api error code `inventory_document.no_lines`
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{The {resource} has no lines.} other{The {resource} has no lines.}}'**
  String apiErrorInventoryDocumentNoLines(String gender, String resource);

  /// spec 067: mbe-api error code `inventory_document.line_without_quantity`
  ///
  /// In en, this message translates to:
  /// **'Line {product} has no quantity.'**
  String apiErrorInventoryDocumentLineWithoutQuantity(String product);

  /// spec 067: mbe-api error code `inventory_document.already_cancelled`
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{The {resource} is already cancelled.} other{The {resource} is already cancelled.}}'**
  String apiErrorInventoryDocumentAlreadyCancelled(
    String gender,
    String resource,
  );

  /// spec 067: mbe-api error code `product.not_stockable`
  ///
  /// In en, this message translates to:
  /// **'Product {product} isn\'t stockable.'**
  String apiErrorProductNotStockable(String product);

  /// spec 067: mbe-api error code `facility.no_in_transit_location`
  ///
  /// In en, this message translates to:
  /// **'The facility has no in-transit location configured.'**
  String get apiErrorFacilityNoInTransitLocation;

  /// spec 067: mbe-api error code `status_filter.unsupported`
  ///
  /// In en, this message translates to:
  /// **'The status filter isn\'t valid.'**
  String get apiErrorStatusFilterUnsupported;

  /// spec 069: mbe-api error code `inventory_transfer.same_warehouse`
  ///
  /// In en, this message translates to:
  /// **'The source and destination warehouses must be different.'**
  String get apiErrorInventoryTransferSameWarehouse;

  /// spec 069: mbe-api error code `inventory_transfer.not_in_transit`
  ///
  /// In en, this message translates to:
  /// **'The transfer isn\'t in transit.'**
  String get apiErrorInventoryTransferNotInTransit;

  /// spec 069: mbe-api error code `inventory_transfer.over_received`
  ///
  /// In en, this message translates to:
  /// **'{product_code}: trying to receive {received} but only {outstanding} are outstanding.'**
  String apiErrorInventoryTransferOverReceived(
    String product_code,
    String received,
    String outstanding,
  );

  /// spec 069: mbe-api error code `inventory_transfer.line_repeated`
  ///
  /// In en, this message translates to:
  /// **'A line is being received more than once.'**
  String get apiErrorInventoryTransferLineRepeated;

  /// spec 069: mbe-api error code `sales_order.not_confirmed`
  ///
  /// In en, this message translates to:
  /// **'The order isn\'t confirmed or is cancelled.'**
  String get apiErrorSalesOrderNotConfirmed;

  /// spec 069: mbe-api request-validation type `inventory_transfer_duplicate_line`
  ///
  /// In en, this message translates to:
  /// **'A line is being received more than once.'**
  String get apiValidationInventoryTransferDuplicateLine;

  /// spec 069: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get navInventoryTransfers;

  /// spec 069: detail title, dispatched or cancelled
  ///
  /// In en, this message translates to:
  /// **'Transfer {folio}'**
  String inventoryTransferTitle(String folio);

  /// spec 069: detail title of a draft
  ///
  /// In en, this message translates to:
  /// **'Transfer · Draft #{id}'**
  String inventoryTransferTitleDraft(String id);

  /// detail title of a transfer cancelled before it got a folio (#334)
  ///
  /// In en, this message translates to:
  /// **'Transfer · #{id}'**
  String inventoryTransferTitleUnnumbered(String id);

  /// spec 069: status label (masculine in es, so not the shared inventoryDocumentStatusDraft)
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get inventoryTransferStatusDraft;

  /// spec 069: status label
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get inventoryTransferStatusInTransit;

  /// spec 069: status label
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get inventoryTransferStatusReceived;

  /// spec 069: status label (masculine in es: Cancelado)
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get inventoryTransferStatusCancelled;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryTransferColFolio;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get inventoryTransferColSource;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get inventoryTransferColDestination;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryTransferColFacility;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryTransferColStatus;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryTransferColCreator;

  /// spec 069: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inventoryTransferColDate;

  /// spec 069: filter facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryTransferFacetStatus;

  /// spec 069: filter facet, matches either end
  ///
  /// In en, this message translates to:
  /// **'Warehouse (source or destination)'**
  String get inventoryTransferFacetWarehouse;

  /// spec 069: filter facet: no value
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryTransferFacetAll;

  /// spec 069: empty list
  ///
  /// In en, this message translates to:
  /// **'There are no transfers'**
  String get inventoryTransferEmpty;

  /// spec 069: filtered-empty list
  ///
  /// In en, this message translates to:
  /// **'No transfer matches the filters.'**
  String get inventoryTransferFilteredEmpty;

  /// spec 069: list action opening the in-transit view
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get inventoryTransferInTransitAction;

  /// spec 069: list action
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get inventoryTransferNewAction;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryTransferFactStatus;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryTransferFactFolio;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get inventoryTransferFactSource;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get inventoryTransferFactDestination;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryTransferFactFacility;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inventoryTransferFactNotes;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryTransferFactCreatedBy;

  /// spec 069: detail fact
  ///
  /// In en, this message translates to:
  /// **'Modified by'**
  String get inventoryTransferFactModifiedBy;

  /// spec 069: lines table title
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get inventoryTransferLinesTitle;

  /// spec 069: lines table column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryTransferLineColCode;

  /// spec 069: lines table column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryTransferLineColProduct;

  /// spec 069: lines table column of a draft
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryTransferLineColQuantity;

  /// spec 069: lines table column of a dispatched transfer
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get inventoryTransferLineColSent;

  /// spec 069: lines table column of a dispatched transfer
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get inventoryTransferLineColReceived;

  /// spec 069: lines table column of a dispatched transfer
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get inventoryTransferLineColOutstanding;

  /// spec 069: empty draft lines
  ///
  /// In en, this message translates to:
  /// **'Add the products to be transferred.'**
  String get inventoryTransferLinesEmpty;

  /// #376: read-only inventory document (receipt, issue, transfer, count) past draft that has no lines
  ///
  /// In en, this message translates to:
  /// **'No lines.'**
  String get inventoryDocumentNoLines;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryTransferEditHeader;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryTransferAddProduct;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Add from order'**
  String get inventoryTransferAddFromOrder;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get inventoryTransferDispatch;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get inventoryTransferReceive;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Close outstanding'**
  String get inventoryTransferClose;

  /// spec 069: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inventoryTransferCancel;

  /// spec 069: line action tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit quantity'**
  String get inventoryTransferLineEditTooltip;

  /// spec 069: line action tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get inventoryTransferLineRemoveTooltip;

  /// spec 069: new-transfer dialog title
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get inventoryTransferNewTitle;

  /// spec 069: new-transfer dialog submit
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get inventoryTransferNewSubmit;

  /// spec 069: header dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryTransferEditHeaderTitle;

  /// spec 069: dialog field
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get inventoryTransferFieldSource;

  /// spec 069: dialog field
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get inventoryTransferFieldDestination;

  /// spec 069: dialog field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inventoryTransferFieldNotes;

  /// spec 069: dialog field
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryTransferFieldProduct;

  /// spec 069: dialog field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryTransferFieldQuantity;

  /// spec 069: add-line dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryTransferAddProductTitle;

  /// spec 069: add-line dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryTransferAddProductSubmit;

  /// spec 069: quantity dialog title
  ///
  /// In en, this message translates to:
  /// **'Line quantity'**
  String get inventoryTransferLineQuantityTitle;

  /// spec 069: error under a quantity field that is not above 0
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0.'**
  String get inventoryTransferQuantityInvalid;

  /// spec 069: remove-line prompt title
  ///
  /// In en, this message translates to:
  /// **'Remove {product} from the transfer?'**
  String inventoryTransferRemoveTitle(String product);

  /// spec 069: remove-line prompt body
  ///
  /// In en, this message translates to:
  /// **'The line is deleted from the draft.'**
  String get inventoryTransferRemoveBody;

  /// spec 069: remove-line prompt action
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inventoryTransferRemoveAction;

  /// spec 069: dispatch prompt title
  ///
  /// In en, this message translates to:
  /// **'Dispatch transfer'**
  String get inventoryTransferDispatchTitle;

  /// spec 069: dispatch prompt body
  ///
  /// In en, this message translates to:
  /// **'Dispatching assigns a folio and takes the stock out of {source}. It stays in transit until {destination} receives it. It can\'t be edited afterwards.'**
  String inventoryTransferDispatchBody(String source, String destination);

  /// spec 069: dispatch prompt action
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get inventoryTransferDispatchAction;

  /// spec 069: close prompt title
  ///
  /// In en, this message translates to:
  /// **'Close outstanding'**
  String get inventoryTransferCloseTitle;

  /// spec 069: close prompt body
  ///
  /// In en, this message translates to:
  /// **'What is outstanding ({count} lines) goes back to {source} and the transfer becomes Received. If it was lost, record it afterwards with a warehouse issue.'**
  String inventoryTransferCloseBody(int count, String source);

  /// spec 069: close prompt action
  ///
  /// In en, this message translates to:
  /// **'Close outstanding'**
  String get inventoryTransferCloseAction;

  /// spec 069: cancel prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get inventoryTransferCancelTitle;

  /// spec 069: cancel prompt body for a draft (#338)
  ///
  /// In en, this message translates to:
  /// **'Cancelling the draft moves no stock.'**
  String get inventoryTransferCancelDraftBody;

  /// spec 069: cancel prompt body for a dispatched transfer with nothing received
  ///
  /// In en, this message translates to:
  /// **'Cancelling transfer {folio} puts back into {source} what is in transit.'**
  String inventoryTransferCancelDispatchedBody(String folio, String source);

  /// spec 069: cancel prompt body for a dispatched transfer with some quantity received
  ///
  /// In en, this message translates to:
  /// **'Cancelling transfer {folio} puts back into {source} what is in transit and what {destination} already received.'**
  String inventoryTransferCancelDispatchedReceivedBody(
    String folio,
    String source,
    String destination,
  );

  /// spec 069: cancel prompt action
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get inventoryTransferCancelAction;

  /// spec 069: prompt dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get inventoryTransferBack;

  /// spec 069: product and warehouse added to the insufficient-stock refusal
  ///
  /// In en, this message translates to:
  /// **'Product: {code} · Warehouse: {warehouse}'**
  String inventoryTransferRefusalProductWarehouse(
    String code,
    String warehouse,
  );

  /// spec 069: button on the transfer not-found and load-failed views
  ///
  /// In en, this message translates to:
  /// **'Back to transfers'**
  String get inventoryTransferBackToList;

  /// spec 069: receive dialog title
  ///
  /// In en, this message translates to:
  /// **'Receive transfer {folio}'**
  String inventoryTransferReceiveTitle(String folio);

  /// spec 069: receive dialog hint
  ///
  /// In en, this message translates to:
  /// **'Leave 0 for what didn\'t arrive. What is outstanding can be received later.'**
  String get inventoryTransferReceiveHint;

  /// spec 069: receive dialog column and field label
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get inventoryTransferReceiveColReceive;

  /// spec 069: receive dialog hint of the quantity field
  ///
  /// In en, this message translates to:
  /// **'Maximum {outstanding}'**
  String inventoryTransferReceiveMax(String outstanding);

  /// spec 069: receive dialog submit
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get inventoryTransferReceiveSubmit;

  /// spec 069: receive dialog field error for an empty, unreadable or negative quantity
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity of 0 or more.'**
  String get inventoryTransferReceiveInvalid;

  /// spec 069: add-from-order dialog title
  ///
  /// In en, this message translates to:
  /// **'Add from order'**
  String get inventoryTransferFromOrderTitle;

  /// spec 069: add-from-order dialog field
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get inventoryTransferFromOrderField;

  /// spec 069: add-from-order picker option
  ///
  /// In en, this message translates to:
  /// **'{folio} · {customer} · {date}'**
  String inventoryTransferFromOrderOption(
    String folio,
    String customer,
    String date,
  );

  /// spec 069: add-from-order dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryTransferFromOrderSubmit;

  /// spec 069: snackbar after adding lines from a sales order
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 product to the transfer.} other{Added {count} products to the transfer.}} Products already on it were left unchanged.'**
  String inventoryTransferFromOrderAdded(int count);

  /// spec 069: snackbar when the order added nothing
  ///
  /// In en, this message translates to:
  /// **'The order\'s products were already on the transfer.'**
  String get inventoryTransferFromOrderNone;

  /// spec 069: in-transit screen title for an administrator
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get inventoryTransferInTransitTitle;

  /// spec 069: in-transit screen title with the facility name
  ///
  /// In en, this message translates to:
  /// **'In transit · {facility}'**
  String inventoryTransferInTransitTitleFacility(String facility);

  /// spec 069: in-transit facility picker label
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryTransferInTransitFacilityField;

  /// spec 069: in-transit facility reset
  ///
  /// In en, this message translates to:
  /// **'My facility'**
  String get inventoryTransferInTransitMyFacility;

  /// spec 069: in-transit prompt for an administrator with no facility
  ///
  /// In en, this message translates to:
  /// **'Select a facility.'**
  String get inventoryTransferInTransitSelectFacility;

  /// spec 069: in-transit table title
  ///
  /// In en, this message translates to:
  /// **'By product'**
  String get inventoryTransferInTransitByProduct;

  /// spec 069: in-transit table title
  ///
  /// In en, this message translates to:
  /// **'By transfer'**
  String get inventoryTransferInTransitByTransfer;

  /// spec 069: in-transit empty state
  ///
  /// In en, this message translates to:
  /// **'There is no stock in transit.'**
  String get inventoryTransferInTransitEmpty;

  /// spec 070: inventory_count.batch_invalid
  ///
  /// In en, this message translates to:
  /// **'Some products in the list cannot be recorded. Check the marked rows.'**
  String get apiErrorInventoryCountBatchInvalid;

  /// spec 070: inventory_count.confirmed_cannot_cancel
  ///
  /// In en, this message translates to:
  /// **'A confirmed count cannot be cancelled. Correct it with a new count.'**
  String get apiErrorInventoryCountConfirmedCannotCancel;

  /// spec 070: inventory_count_line.product_unknown
  ///
  /// In en, this message translates to:
  /// **'The product does not exist.'**
  String get apiErrorInventoryCountLineProductUnknown;

  /// spec 070: inventory_count_line.not_stockable
  ///
  /// In en, this message translates to:
  /// **'The product is not stockable.'**
  String get apiErrorInventoryCountLineNotStockable;

  /// spec 070: inventory_count_line.repeated
  ///
  /// In en, this message translates to:
  /// **'The product is repeated in the list.'**
  String get apiErrorInventoryCountLineRepeated;

  /// spec 070: inventory_count_line.product_reference
  ///
  /// In en, this message translates to:
  /// **'Name the product by its id or by its code, not both.'**
  String get apiErrorInventoryCountLineProductReference;

  /// Record noun for the API resource name `inventory_count` (spec 070), singular or plural
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{count} other{counts}}'**
  String apiResourceInventoryCount(int count);

  /// Grammatical gender of the noun for `inventory_count` in Spanish: `feminine` or `masculine` (spec 070)
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderInventoryCount;

  /// spec 070: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Physical counts'**
  String get navInventoryCounts;

  /// spec 070: status label
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get inventoryCountStatusDraft;

  /// spec 070: status label
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get inventoryCountStatusCompleted;

  /// spec 070: status label
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get inventoryCountStatusCancelled;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get inventoryCountColFolio;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryCountColWarehouse;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryCountColFacility;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryCountColStatus;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get inventoryCountColCreatedBy;

  /// spec 070: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inventoryCountColDate;

  /// spec 070: filter facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get inventoryCountFilterStatus;

  /// spec 070: filter facet
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryCountFilterWarehouse;

  /// spec 070: filter facet: no selection
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryCountFilterAll;

  /// spec 070: list empty state
  ///
  /// In en, this message translates to:
  /// **'There are no physical counts'**
  String get inventoryCountListEmpty;

  /// spec 070: list folio of a count with no serial
  ///
  /// In en, this message translates to:
  /// **'Draft #{id}'**
  String inventoryCountDraftFolio(String id);

  /// spec 070: detail title of a draft
  ///
  /// In en, this message translates to:
  /// **'Count · Draft #{id}'**
  String inventoryCountTitleDraft(String id);

  /// detail title of a cancelled count, which never has a folio (#334)
  ///
  /// In en, this message translates to:
  /// **'Count · #{id}'**
  String inventoryCountTitleUnnumbered(String id);

  /// spec 070: detail title, completed
  ///
  /// In en, this message translates to:
  /// **'Count {folio}'**
  String inventoryCountTitle(String folio);

  /// spec 070: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get inventoryCountFactComment;

  /// spec 070: detail fact label: number of lines
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get inventoryCountFactLines;

  /// spec 070: lines table column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryCountLineColCode;

  /// spec 070: lines table column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryCountLineColProduct;

  /// spec 070: lines table column
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get inventoryCountLineColCounted;

  /// spec 070: lines table column, completed only
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get inventoryCountLineColExpected;

  /// spec 070: lines table column, completed only
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get inventoryCountLineColDifference;

  /// spec 070: line search hint
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get inventoryCountLinesSearchHint;

  /// spec 070: empty draft text
  ///
  /// In en, this message translates to:
  /// **'Record what you counted. Expected stock is shown on confirm.'**
  String get inventoryCountDraftEmpty;

  /// spec 070: quick entry label
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get inventoryCountQuickEntryTitle;

  /// spec 070: quick entry field
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryCountQuickEntryCode;

  /// spec 070: quick entry field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryCountQuickEntryQuantity;

  /// spec 070: quick entry button
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get inventoryCountQuickEntrySubmit;

  /// spec 070: quick entry feedback, new line
  ///
  /// In en, this message translates to:
  /// **'{code} {name}: {newQty}'**
  String inventoryCountQuickEntryFeedback(
    String code,
    String name,
    String newQty,
  );

  /// spec 070: quick entry feedback, replaced quantity
  ///
  /// In en, this message translates to:
  /// **'{code} {name}: {oldQty} → {newQty} (replaced)'**
  String inventoryCountQuickEntryFeedbackReplaced(
    String code,
    String name,
    String oldQty,
    String newQty,
  );

  /// spec 070: action
  ///
  /// In en, this message translates to:
  /// **'New count'**
  String get inventoryCountActionNew;

  /// spec 070: action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryCountActionEditHeader;

  /// spec 070: action
  ///
  /// In en, this message translates to:
  /// **'Paste list'**
  String get inventoryCountActionPaste;

  /// spec 070: action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryCountActionAddProduct;

  /// spec 070: action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get inventoryCountActionConfirm;

  /// spec 070: action: cancel the draft
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inventoryCountActionCancel;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'New count'**
  String get inventoryCountDialogNewTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get inventoryCountDialogEditTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryCountDialogAddTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Counted quantity'**
  String get inventoryCountDialogQuantityTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get inventoryCountDialogRemoveTitle;

  /// spec 070: remove-line prompt
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the count?'**
  String inventoryCountDialogRemoveBody(String name);

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Paste list'**
  String get inventoryCountDialogPasteTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm count'**
  String get inventoryCountDialogConfirmTitle;

  /// spec 070: dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel draft'**
  String get inventoryCountDialogCancelTitle;

  /// spec 070: field label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryCountFieldWarehouse;

  /// spec 070: field label
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get inventoryCountFieldComment;

  /// spec 070: field label
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryCountFieldProduct;

  /// spec 070: field label
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get inventoryCountFieldCounted;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get inventoryCountDialogCreate;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get inventoryCountDialogSave;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get inventoryCountDialogRecord;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get inventoryCountDialogBack;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get inventoryCountDialogClose;

  /// spec 070: dialog button
  ///
  /// In en, this message translates to:
  /// **'Cancel draft'**
  String get inventoryCountDialogCancelDraft;

  /// spec 070: add-line dialog note
  ///
  /// In en, this message translates to:
  /// **'Already counted: {qty}. It will be replaced.'**
  String inventoryCountReplaceNote(String qty);

  /// spec 070: confirm prompt
  ///
  /// In en, this message translates to:
  /// **'On confirm, the stock of {warehouse} is set to the counted quantities and a folio is assigned. A confirmed count cannot be cancelled: correct it with a new count.'**
  String inventoryCountConfirmBody(String warehouse);

  /// spec 070: confirm checkbox
  ///
  /// In en, this message translates to:
  /// **'Count as 0 the products with stock that are not in this count'**
  String get inventoryCountConfirmIncludeUncounted;

  /// spec 070: cancel-draft prompt
  ///
  /// In en, this message translates to:
  /// **'Cancel draft #{id}. No stock is changed.'**
  String inventoryCountCancelBody(String id);

  /// spec 070: paste dialog instructions
  ///
  /// In en, this message translates to:
  /// **'Paste two columns from your spreadsheet: code and quantity.'**
  String get inventoryCountPasteInstructions;

  /// spec 070: paste dialog live summary
  ///
  /// In en, this message translates to:
  /// **'{n} rows read · {m} with problems'**
  String inventoryCountPasteSummary(String n, String m);

  /// spec 070: paste dialog problem line
  ///
  /// In en, this message translates to:
  /// **'Row {row}: {reason}'**
  String inventoryCountPasteProblemRow(int row, String reason);

  /// spec 070: paste problem: wrong field count
  ///
  /// In en, this message translates to:
  /// **'separate the code and the quantity'**
  String get inventoryCountPasteProblemFieldCount;

  /// spec 070: paste problem
  ///
  /// In en, this message translates to:
  /// **'the code is missing'**
  String get inventoryCountPasteProblemMissingCode;

  /// spec 070: paste problem
  ///
  /// In en, this message translates to:
  /// **'the quantity is not a number'**
  String get inventoryCountPasteProblemNotANumber;

  /// spec 070: paste problem
  ///
  /// In en, this message translates to:
  /// **'the quantity is negative'**
  String get inventoryCountPasteProblemNegative;

  /// spec 070: paste problem
  ///
  /// In en, this message translates to:
  /// **'the quantity has more than 4 decimals'**
  String get inventoryCountPasteProblemTooManyDecimals;

  /// spec 070: paste problem
  ///
  /// In en, this message translates to:
  /// **'the code is repeated'**
  String get inventoryCountPasteProblemRepeatedCode;

  /// spec 070: paste dialog button
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get inventoryCountPasteSend;

  /// spec 070: paste dialog progress title
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get inventoryCountPasteSending;

  /// spec 070: paste dialog progress count
  ///
  /// In en, this message translates to:
  /// **'{sent} of {total}'**
  String inventoryCountPasteProgress(String sent, String total);

  /// spec 070: paste dialog batch progress
  ///
  /// In en, this message translates to:
  /// **'Batch {k} of {n}'**
  String inventoryCountPasteBatch(int k, int n);

  /// spec 070: paste dialog stop text
  ///
  /// In en, this message translates to:
  /// **'Sending stopped. {applied} of {total} rows were applied.'**
  String inventoryCountPasteStopped(String applied, String total);

  /// spec 070: paste dialog rejected heading
  ///
  /// In en, this message translates to:
  /// **'Codes rejected in batch {k}:'**
  String inventoryCountPasteRejectedHeading(int k);

  /// spec 070: paste dialog rejected code line
  ///
  /// In en, this message translates to:
  /// **'{code}  {reason} (row {row})'**
  String inventoryCountPasteRejectedLine(String code, String reason, int row);

  /// spec 070: paste dialog safe-to-repaste note
  ///
  /// In en, this message translates to:
  /// **'Fix your list and paste it again: quantities are replaced, not added.'**
  String get inventoryCountPasteSafeNote;

  /// spec 070: warnings band title
  ///
  /// In en, this message translates to:
  /// **'Count confirmed with warnings'**
  String get inventoryCountWarningsTitle;

  /// spec 070: warnings band heading
  ///
  /// In en, this message translates to:
  /// **'Counted below what is reserved:'**
  String get inventoryCountWarningsNegativeHeading;

  /// spec 070: warnings band heading
  ///
  /// In en, this message translates to:
  /// **'Also corrected by another count of this warehouse:'**
  String get inventoryCountWarningsCorrectedHeading;

  /// spec 070: warnings band negative-available line
  ///
  /// In en, this message translates to:
  /// **'{code}  counted {counted} · reserved {reserved} · available {available}'**
  String inventoryCountWarningsNegativeLine(
    String code,
    String counted,
    String reserved,
    String available,
  );

  /// spec 070: warnings band corrected-by-other line
  ///
  /// In en, this message translates to:
  /// **'{code}  count {serial}'**
  String inventoryCountWarningsCorrectedLine(String code, String serial);

  /// spec 070: warnings band dismiss tooltip
  ///
  /// In en, this message translates to:
  /// **'Dismiss warnings'**
  String get inventoryCountWarningsDismiss;

  /// spec 070: counted quantity validation
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity of 0 or more, with up to 4 decimals.'**
  String get inventoryCountQuantityInvalid;

  /// spec 070: line edit icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit quantity'**
  String get inventoryCountLineEditTooltip;

  /// spec 070: line remove icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get inventoryCountLineRemoveTooltip;

  /// spec 070: remove-line prompt button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inventoryCountRemoveAction;

  /// spec 070: not-found back button
  ///
  /// In en, this message translates to:
  /// **'Back to physical counts'**
  String get inventoryCountBackToList;

  /// spec 070: detail fact
  ///
  /// In en, this message translates to:
  /// **'Modified by'**
  String get inventoryCountFactModifiedBy;

  /// spec 071: kardex.range_reversed
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be before the start date.'**
  String get apiErrorKardexRangeReversed;

  /// spec 071: kardex.range_too_long
  ///
  /// In en, this message translates to:
  /// **'The range cannot exceed {maxDays} days.'**
  String apiErrorKardexRangeTooLong(String maxDays);

  /// spec 071: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navInventoryStock;

  /// spec 071: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Kardex'**
  String get navInventoryKardex;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inventoryStockColumnCode;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryStockColumnProduct;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get inventoryStockColumnOnHand;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get inventoryStockColumnReserved;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get inventoryStockColumnAvailable;

  /// spec 071: stock table column
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get inventoryStockColumnIncoming;

  /// spec 071: stock filter facet
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryStockFilterWarehouse;

  /// spec 071: stock filter switch
  ///
  /// In en, this message translates to:
  /// **'Show out of stock'**
  String get inventoryStockFilterIncludeZero;

  /// spec 071: facts-strip label for the chosen warehouse
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryStockSelectionWarehouse;

  /// spec 071: stock list state with no warehouse
  ///
  /// In en, this message translates to:
  /// **'Choose a warehouse to see its stock.'**
  String get inventoryStockPickWarehousePrompt;

  /// spec 071: button opening the filter sheet
  ///
  /// In en, this message translates to:
  /// **'Choose warehouse'**
  String get inventoryStockPickWarehouseButton;

  /// spec 071: stock list empty state
  ///
  /// In en, this message translates to:
  /// **'This warehouse has no stock.'**
  String get inventoryStockEmpty;

  /// spec 071: stock list filtered-empty state
  ///
  /// In en, this message translates to:
  /// **'No product matches the search.'**
  String get inventoryStockFilteredEmpty;

  /// spec 071: stock list search box label
  ///
  /// In en, this message translates to:
  /// **'Search by code or name'**
  String get inventoryStockSearchLabel;

  /// spec 071: product stock view title
  ///
  /// In en, this message translates to:
  /// **'Stock · {code} {name}'**
  String inventoryStockProductTitle(String code, String name);

  /// spec 071: product stock table column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryStockColumnWarehouse;

  /// spec 071: product stock table column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get inventoryStockColumnFacility;

  /// spec 071: product stock totals label
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get inventoryStockTotalOnHand;

  /// spec 071: product stock totals label
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get inventoryStockTotalReserved;

  /// spec 071: product stock totals label
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get inventoryStockTotalAvailable;

  /// spec 071: product stock totals label
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get inventoryStockTotalIncoming;

  /// spec 071: row action tooltip
  ///
  /// In en, this message translates to:
  /// **'View kardex'**
  String get inventoryStockViewKardex;

  /// spec 071: in-transit section heading
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get inventoryStockInTransitHeading;

  /// spec 071: product stock view empty state
  ///
  /// In en, this message translates to:
  /// **'This product has no stock in any warehouse.'**
  String get inventoryStockProductEmpty;

  /// spec 071: kardex filter facet
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryKardexFilterProduct;

  /// spec 071: kardex filter facet
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryKardexFilterWarehouse;

  /// spec 071: kardex filter facet
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get inventoryKardexFilterRange;

  /// spec 071: kardex facts-strip label
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryKardexSelectionProduct;

  /// spec 071: kardex facts-strip label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryKardexSelectionWarehouse;

  /// spec 071: kardex facts-strip label
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get inventoryKardexSelectionRange;

  /// spec 071: kardex summary label
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get inventoryKardexSummaryOpening;

  /// spec 071: kardex summary label
  ///
  /// In en, this message translates to:
  /// **'Inflows'**
  String get inventoryKardexSummaryIn;

  /// spec 071: kardex summary label
  ///
  /// In en, this message translates to:
  /// **'Outflows'**
  String get inventoryKardexSummaryOut;

  /// spec 071: kardex summary label
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get inventoryKardexSummaryClosing;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get inventoryKardexColumnDate;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get inventoryKardexColumnSource;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get inventoryKardexColumnDocument;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get inventoryKardexColumnIn;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get inventoryKardexColumnOut;

  /// spec 071: kardex table column
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get inventoryKardexColumnBalance;

  /// spec 071: kardex state with a missing selection
  ///
  /// In en, this message translates to:
  /// **'Choose a product and a warehouse to see its kardex.'**
  String get inventoryKardexIncompletePrompt;

  /// spec 071: button opening the filter sheet
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get inventoryKardexIncompleteButton;

  /// mbe-ui#582: why Existencias figures show a dash while searching
  ///
  /// In en, this message translates to:
  /// **'Not calculated for a text search.'**
  String get inventoryStockKpiNotSearched;

  /// mbe-ui#580: why turnover shows a dash
  ///
  /// In en, this message translates to:
  /// **'Needs a year of history before this day.'**
  String get inventoryStockKpiTurnoverNoYear;

  /// mbe-ui#584: kardex without permission for either picker
  ///
  /// In en, this message translates to:
  /// **'To choose a product and a warehouse you need permission to view Products and Warehouses. Ask your administrator for it.'**
  String get inventoryKardexNoPickersMessage;

  /// mbe-ui#584: kardex without permission for the product picker
  ///
  /// In en, this message translates to:
  /// **'To choose a product you need permission to view Products. Ask your administrator for it.'**
  String get inventoryKardexNoProductsMessage;

  /// mbe-ui#584: kardex without permission for the warehouse picker
  ///
  /// In en, this message translates to:
  /// **'To choose a warehouse you need permission to view Warehouses. Ask your administrator for it.'**
  String get inventoryKardexNoWarehousesMessage;

  /// spec 071: client-side range check
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be before the start date.'**
  String get inventoryKardexRangeReversed;

  /// spec 071: client-side range check
  ///
  /// In en, this message translates to:
  /// **'The range cannot exceed {max} days.'**
  String inventoryKardexRangeTooLong(String max);

  /// spec 071: kardex empty state
  ///
  /// In en, this message translates to:
  /// **'No movements in this range.'**
  String get inventoryKardexEmpty;

  /// spec 071: source type 1
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get inventoryKardexSourceSalesOrder;

  /// spec 071: source type 2
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get inventoryKardexSourceSalesReturn;

  /// spec 071: source type 3
  ///
  /// In en, this message translates to:
  /// **'Warehouse issue'**
  String get inventoryKardexSourceWarehouseIssue;

  /// spec 071: source type 4
  ///
  /// In en, this message translates to:
  /// **'Warehouse receipt'**
  String get inventoryKardexSourceWarehouseReceipt;

  /// spec 071: source type 5
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get inventoryKardexSourceTransfer;

  /// spec 071: source type 6
  ///
  /// In en, this message translates to:
  /// **'Purchase order'**
  String get inventoryKardexSourcePurchaseOrder;

  /// spec 071: source type 8
  ///
  /// In en, this message translates to:
  /// **'Adjustment (legacy system)'**
  String get inventoryKardexSourceLegacyAdjustment;

  /// spec 071: source type 10
  ///
  /// In en, this message translates to:
  /// **'Delivery itinerary'**
  String get inventoryKardexSourceDeliveryItinerary;

  /// spec 071: source type 12
  ///
  /// In en, this message translates to:
  /// **'Physical count'**
  String get inventoryKardexSourceCount;

  /// spec 071: source type 13
  ///
  /// In en, this message translates to:
  /// **'Counter delivery'**
  String get inventoryKardexSourceCounterDelivery;

  /// spec 071: source type not recognised
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get inventoryKardexSourceFallback;

  /// spec 071: product detail button
  ///
  /// In en, this message translates to:
  /// **'View stock'**
  String get catalogViewStockButton;

  /// spec 072: status
  ///
  /// In en, this message translates to:
  /// **'Stamping'**
  String get fiscalDocumentStatusStamping;

  /// spec 072: status
  ///
  /// In en, this message translates to:
  /// **'Cancellation pending'**
  String get fiscalDocumentStatusCancellationPending;

  /// spec 072: sealed invoice, user can update
  ///
  /// In en, this message translates to:
  /// **'Sealed, no fiscal validity yet. Stamp it to give it fiscal validity, or reopen it if it needs correcting (it keeps its folio).'**
  String get fiscalDocumentBannerSealedStampOrReopen;

  /// spec 072: sealed non-invoice, user can update
  ///
  /// In en, this message translates to:
  /// **'Sealed, no fiscal validity yet. Stamp it to give it fiscal validity.'**
  String get fiscalDocumentBannerSealedStamp;

  /// spec 072: stamping banner, user can refresh
  ///
  /// In en, this message translates to:
  /// **'Stamping since {since}. The PAC has not confirmed the result yet; the system checks every 10 minutes, or you can check now.'**
  String fiscalDocumentBannerStamping(String since);

  /// spec 072: stamping banner, read-only user
  ///
  /// In en, this message translates to:
  /// **'Stamping since {since}. The PAC has not confirmed the result yet; the system checks every 10 minutes.'**
  String fiscalDocumentBannerStampingNoRefresh(String since);

  /// spec 072: cancellation pending banner
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested on {requested}. SAT is waiting for the receiver to accept it; meanwhile the document remains valid.'**
  String fiscalDocumentBannerCancellationPending(String requested);

  /// spec 072: cancellation pending banner without a date
  ///
  /// In en, this message translates to:
  /// **'Cancellation in process. SAT is waiting for the receiver to accept it; meanwhile the document remains valid.'**
  String get fiscalDocumentBannerCancellationPendingNoDate;

  /// spec 072: stamp fact
  ///
  /// In en, this message translates to:
  /// **'SAT certificate'**
  String get fiscalDocumentFactSatCertificate;

  /// spec 072: stamp fact, the PAC provider RFC
  ///
  /// In en, this message translates to:
  /// **'PAC'**
  String get fiscalDocumentFactProviderRfc;

  /// spec 072: UUID of the replacement document
  ///
  /// In en, this message translates to:
  /// **'Replaced by'**
  String get fiscalDocumentFactSubstitution;

  /// spec 072: badge
  ///
  /// In en, this message translates to:
  /// **'Simulated stamp, no fiscal validity'**
  String get fiscalDocumentSimulatedBadge;

  /// spec 072: action
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get fiscalDocumentStampAction;

  /// spec 072: action
  ///
  /// In en, this message translates to:
  /// **'Cancel with SAT'**
  String get fiscalDocumentCancelCfdiAction;

  /// spec 072: action
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get fiscalDocumentRefreshAction;

  /// spec 072: cancel dialog
  ///
  /// In en, this message translates to:
  /// **'Send cancellation'**
  String get fiscalDocumentCancelSubmit;

  /// spec 072: cancel dialog, not "Cancelar" which would be ambiguous
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get fiscalDocumentCancelBack;

  /// spec 072: stamp dialog title
  ///
  /// In en, this message translates to:
  /// **'Stamp {kind} {folio}?'**
  String fiscalDocumentStampTitle(String kind, String folio);

  /// spec 072: stamp dialog body
  ///
  /// In en, this message translates to:
  /// **'It will be sent to the PAC to be stamped with SAT. Once stamped it can no longer be reopened or edited; it can only be cancelled.'**
  String get fiscalDocumentStampBody;

  /// spec 072: snackbar
  ///
  /// In en, this message translates to:
  /// **'{folio} stamped.'**
  String fiscalDocumentStamped(String folio);

  /// spec 072: snackbar
  ///
  /// In en, this message translates to:
  /// **'{folio} stamped (simulated).'**
  String fiscalDocumentStampedSimulated(String folio);

  /// spec 072: cancel dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel {folio} with SAT'**
  String fiscalDocumentCancelTitle(String folio);

  /// spec 072: cancel dialog
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get fiscalDocumentCancelReasonLabel;

  /// spec 072: SAT reason 01
  ///
  /// In en, this message translates to:
  /// **'Document issued with errors, with relation'**
  String get fiscalDocumentCancelReason01;

  /// spec 072: SAT reason 02
  ///
  /// In en, this message translates to:
  /// **'Document issued with errors, without relation'**
  String get fiscalDocumentCancelReason02;

  /// spec 072: SAT reason 03
  ///
  /// In en, this message translates to:
  /// **'The operation was not carried out'**
  String get fiscalDocumentCancelReason03;

  /// spec 072: SAT reason 04
  ///
  /// In en, this message translates to:
  /// **'Nominative operation related to a global invoice'**
  String get fiscalDocumentCancelReason04;

  /// spec 072: cancel dialog, reason 01
  ///
  /// In en, this message translates to:
  /// **'Replacement document'**
  String get fiscalDocumentCancelSubstituteLabel;

  /// spec 072: cancel dialog, reason 01
  ///
  /// In en, this message translates to:
  /// **'It must be stamped and have the same issuer and recipient.'**
  String get fiscalDocumentCancelSubstituteHint;

  /// spec 072: cancel dialog
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get fiscalDocumentCancelSubstituteChange;

  /// spec 072: cancel dialog, reason 01
  ///
  /// In en, this message translates to:
  /// **'There are no stamped documents for this recipient that could replace it. Cancel with reason 02 and issue the new document afterwards, relating it to the cancelled one (04).'**
  String get fiscalDocumentCancelNoCandidates;

  /// spec 072: cancel dialog
  ///
  /// In en, this message translates to:
  /// **'The request is sent to SAT and cannot be undone from here. If SAT needs the receiver to accept, it will stay pending.'**
  String get fiscalDocumentCancelNote;

  /// spec 072: snackbar
  ///
  /// In en, this message translates to:
  /// **'Cancellation sent: {state}.'**
  String fiscalDocumentCancelSent(String state);

  /// spec 072: snackbar after a refresh changed the state
  ///
  /// In en, this message translates to:
  /// **'{folio}: {state}.'**
  String fiscalDocumentRefreshMoved(String folio, String state);

  /// spec 072: info notice after a refresh that changed nothing
  ///
  /// In en, this message translates to:
  /// **'Still in process. Check again in a few minutes.'**
  String get fiscalDocumentStillInProcess;

  /// spec 076: info notice after a refresh that left a cancellation pending
  ///
  /// In en, this message translates to:
  /// **'The cancellation is still in process. SAT and the receiver can take up to 72 hours to settle it; the document stays valid meanwhile.'**
  String get fiscalDocumentCancellationStillPending;

  /// spec 072: history section
  ///
  /// In en, this message translates to:
  /// **'Cancellations'**
  String get fiscalDocumentCancellationsTitle;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get fiscalDocumentCancellationOutcomeRequested;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get fiscalDocumentCancellationOutcomePending;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get fiscalDocumentCancellationOutcomeAccepted;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get fiscalDocumentCancellationOutcomeExpired;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get fiscalDocumentCancellationOutcomeRejected;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Not cancellable'**
  String get fiscalDocumentCancellationOutcomeNotCancellable;

  /// spec 072: outcome
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get fiscalDocumentCancellationOutcomeFailed;

  /// spec 072: outcome this version does not know
  ///
  /// In en, this message translates to:
  /// **'Unknown ({value})'**
  String fiscalDocumentCancellationOutcomeUnknown(String value);

  /// spec 072: history row
  ///
  /// In en, this message translates to:
  /// **'Requested by {who} · {when}'**
  String fiscalDocumentCancellationRequestedBy(String who, String when);

  /// spec 072: history row
  ///
  /// In en, this message translates to:
  /// **'Answered {when}'**
  String fiscalDocumentCancellationAnswered(String when);

  /// spec 072: history row
  ///
  /// In en, this message translates to:
  /// **'Resolved {when}'**
  String fiscalDocumentCancellationResolved(String when);

  /// spec 072: history row, detail is the PAC code and message as the PAC wrote them
  ///
  /// In en, this message translates to:
  /// **'PAC {detail}'**
  String fiscalDocumentCancellationPac(String detail);

  /// spec 072: hint under the issue_date_out_of_range refusal when stamping
  ///
  /// In en, this message translates to:
  /// **'Reopen it, change the issue date (or leave it empty) and confirm it again.'**
  String get fiscalDocumentStampIssueDateHint;

  /// mbe-api error code `fiscal_document.cancellation_open` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'A cancellation is already in process for this document. Check its status.'**
  String get apiErrorFiscalDocumentCancellationOpen;

  /// mbe-api error code `fiscal_document.has_live_documents` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'It can\'t be cancelled: cancel the documents that depend on it first: {documents}.'**
  String apiErrorFiscalDocumentHasLiveDocuments(String documents);

  /// mbe-api error code `fiscal_document.not_cancellable` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'SAT says this document cannot be cancelled.'**
  String get apiErrorFiscalDocumentNotCancellable;

  /// mbe-api error code `fiscal_document.nothing_to_refresh` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'Nothing is in process for this document: it has already been resolved.'**
  String get apiErrorFiscalDocumentNothingToRefresh;

  /// mbe-api error code `fiscal_document.stamping` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'This document is being stamped. Check its status in a few minutes.'**
  String get apiErrorFiscalDocumentStamping;

  /// mbe-api error code `fiscal_document.substitution_invalid` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'The replacement document is not valid: it must be stamped, live, and have the same issuer and recipient.'**
  String get apiErrorFiscalDocumentSubstitutionInvalid;

  /// mbe-api error code `fiscal_document.substitution_required` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'Reason 01 requires the document that replaces the cancelled one.'**
  String get apiErrorFiscalDocumentSubstitutionRequired;

  /// mbe-api error code `fiscal_document.unknown_cancellation_reason` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'The cancellation reason \"{reason}\" is not valid.'**
  String apiErrorFiscalDocumentUnknownCancellationReason(String reason);

  /// mbe-api error code `pac.not_configured` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'This system has no PAC configured, so documents can\'t be stamped or cancelled.'**
  String get apiErrorPacNotConfigured;

  /// mbe-api error code `pac.rejected` (spec 072); the message is the PAC's own text, shown as written
  ///
  /// In en, this message translates to:
  /// **'The PAC rejected the request: {code} · \"{message}\".'**
  String apiErrorPacRejected(String code, String message);

  /// mbe-api error code `pac.timeout` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'The PAC did not answer in time. The document is left in process; check its status.'**
  String get apiErrorPacTimeout;

  /// mbe-api error code `pac.unavailable` (spec 072)
  ///
  /// In en, this message translates to:
  /// **'The PAC could not be reached. Nothing changed; try again.'**
  String get apiErrorPacUnavailable;

  /// spec 073: fiscalDocumentIssueCreditNoteAction
  ///
  /// In en, this message translates to:
  /// **'Issue credit note'**
  String get fiscalDocumentIssueCreditNoteAction;

  /// spec 073: fiscalDocumentIssueCreditNoteTitle
  ///
  /// In en, this message translates to:
  /// **'Issue a credit note?'**
  String get fiscalDocumentIssueCreditNoteTitle;

  /// spec 073: fiscalDocumentIssueCreditNoteBody
  ///
  /// In en, this message translates to:
  /// **'A draft credit note will be created for invoice {folio} ({recipient}), related with type 01. It takes the invoice\'s customer, recipient, payment form and CFDI use.'**
  String fiscalDocumentIssueCreditNoteBody(String folio, String recipient);

  /// spec 073: fiscalDocumentIssueCreditNoteCreate
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get fiscalDocumentIssueCreditNoteCreate;

  /// spec 073: fiscalDocumentCopyInvoiceLinesAction
  ///
  /// In en, this message translates to:
  /// **'Add from invoice'**
  String get fiscalDocumentCopyInvoiceLinesAction;

  /// spec 073: fiscalDocumentCopyInvoiceLinesTitle
  ///
  /// In en, this message translates to:
  /// **'Lines of invoice {folio}'**
  String fiscalDocumentCopyInvoiceLinesTitle(String folio);

  /// spec 073: fiscalDocumentCopyInvoiceLinesIntro
  ///
  /// In en, this message translates to:
  /// **'Check the lines you are crediting and adjust the quantity; it cannot exceed the invoiced one.'**
  String get fiscalDocumentCopyInvoiceLinesIntro;

  /// spec 073: fiscalDocumentCopyInvoiceLinesSubmit
  ///
  /// In en, this message translates to:
  /// **'Add ({count})'**
  String fiscalDocumentCopyInvoiceLinesSubmit(int count);

  /// spec 073: fiscalDocumentCopyInvoiceLinesEmpty
  ///
  /// In en, this message translates to:
  /// **'The invoice has no lines.'**
  String get fiscalDocumentCopyInvoiceLinesEmpty;

  /// spec 073: fiscalDocumentCopyInvoiceLineMax
  ///
  /// In en, this message translates to:
  /// **'Maximum {max} (the invoiced quantity)'**
  String fiscalDocumentCopyInvoiceLineMax(String max);

  /// spec 073: fiscalDocumentCopyInvoiceLineQtyPositive
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0'**
  String get fiscalDocumentCopyInvoiceLineQtyPositive;

  /// spec 073: fiscalDocumentCopyInvoiceLineAdded
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get fiscalDocumentCopyInvoiceLineAdded;

  /// spec 073: fiscalDocumentCopyInvoiceLineFailed
  ///
  /// In en, this message translates to:
  /// **'Line {code}: {message}'**
  String fiscalDocumentCopyInvoiceLineFailed(String code, String message);

  /// spec 073: fiscalDocumentCopyInvoiceLinesDone
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line added} other{{count} lines added}}'**
  String fiscalDocumentCopyInvoiceLinesDone(int count);

  /// spec 073: fiscalDocumentInvoiceQuantity
  ///
  /// In en, this message translates to:
  /// **'Invoiced qty'**
  String get fiscalDocumentInvoiceQuantity;

  /// spec 073: fiscalDocumentBannerCreditNoteForm
  ///
  /// In en, this message translates to:
  /// **'The payment form is 99 (To be defined). Choose the real payment form in the header before confirming.'**
  String get fiscalDocumentBannerCreditNoteForm;

  /// spec 073: fiscalDocumentHeaderTermsFixedPue
  ///
  /// In en, this message translates to:
  /// **'PUE (fixed on credit notes)'**
  String get fiscalDocumentHeaderTermsFixedPue;

  /// spec 073: fiscalDocumentCreditExceedsInvoice
  ///
  /// In en, this message translates to:
  /// **'The credit note exceeds what is left of invoice {folio}: {remaining}.'**
  String fiscalDocumentCreditExceedsInvoice(String folio, String remaining);

  /// spec 073: apiErrorFiscalDocumentInvoiceNotCreditable
  ///
  /// In en, this message translates to:
  /// **'This invoice no longer accepts credit notes: it must be stamped, valid and without a cancellation in progress.'**
  String get apiErrorFiscalDocumentInvoiceNotCreditable;

  /// spec 073: apiErrorFiscalDocumentCreditExceedsInvoice
  ///
  /// In en, this message translates to:
  /// **'The credit note exceeds what is left to credit on the invoice: {remaining}.'**
  String apiErrorFiscalDocumentCreditExceedsInvoice(String remaining);

  /// spec 073: apiErrorFiscalDocumentCreditQuantityExceedsLine
  ///
  /// In en, this message translates to:
  /// **'The quantity exceeds the invoice\'s: maximum {max}.'**
  String apiErrorFiscalDocumentCreditQuantityExceedsLine(String max);

  /// spec 073: apiErrorFiscalDocumentPaymentFormRequired
  ///
  /// In en, this message translates to:
  /// **'Choose the real payment form; 99 (To be defined) is not accepted on this document.'**
  String get apiErrorFiscalDocumentPaymentFormRequired;

  /// spec 074: paymentIssueReceiptAction
  ///
  /// In en, this message translates to:
  /// **'Issue payment receipt'**
  String get paymentIssueReceiptAction;

  /// spec 074: fiscalDocumentNewReceiptAction
  ///
  /// In en, this message translates to:
  /// **'New payment receipt'**
  String get fiscalDocumentNewReceiptAction;

  /// spec 074: fiscalDocumentNewReceiptTitle
  ///
  /// In en, this message translates to:
  /// **'New payment receipt'**
  String get fiscalDocumentNewReceiptTitle;

  /// spec 074: fiscalDocumentIssueReceiptTitle
  ///
  /// In en, this message translates to:
  /// **'Issue payment receipt'**
  String get fiscalDocumentIssueReceiptTitle;

  /// spec 074: fiscalDocumentNewReceiptHint
  ///
  /// In en, this message translates to:
  /// **'Enter the payment and the invoices it settles in the draft.'**
  String get fiscalDocumentNewReceiptHint;

  /// spec 074: fiscalDocumentIssueReceiptHint
  ///
  /// In en, this message translates to:
  /// **'A draft will be created with the payment\'s date, amount, payment form and reference, and the PPD invoices of its orders.'**
  String get fiscalDocumentIssueReceiptHint;

  /// spec 074: fiscalDocumentIssueReceiptPaymentSummary
  ///
  /// In en, this message translates to:
  /// **'Payment #{id} · {customer} · {amount} · {date}'**
  String fiscalDocumentIssueReceiptPaymentSummary(
    int id,
    String customer,
    String amount,
    String date,
  );

  /// spec 074: fiscalDocumentReceiptOpenExisting
  ///
  /// In en, this message translates to:
  /// **'Open receipt'**
  String get fiscalDocumentReceiptOpenExisting;

  /// spec 074: fiscalDocumentReceiptPaymentSection
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get fiscalDocumentReceiptPaymentSection;

  /// spec 074: fiscalDocumentReceiptPaymentDate
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get fiscalDocumentReceiptPaymentDate;

  /// spec 074: fiscalDocumentReceiptPaymentAmount
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get fiscalDocumentReceiptPaymentAmount;

  /// spec 074: fiscalDocumentReceiptPaymentForm
  ///
  /// In en, this message translates to:
  /// **'Payment form'**
  String get fiscalDocumentReceiptPaymentForm;

  /// spec 074: fiscalDocumentReceiptOperationNumber
  ///
  /// In en, this message translates to:
  /// **'Operation no.'**
  String get fiscalDocumentReceiptOperationNumber;

  /// spec 074: fiscalDocumentReceiptOrderingBank
  ///
  /// In en, this message translates to:
  /// **'Ordering bank'**
  String get fiscalDocumentReceiptOrderingBank;

  /// spec 074: fiscalDocumentReceiptSourcePayment
  ///
  /// In en, this message translates to:
  /// **'Source payment'**
  String get fiscalDocumentReceiptSourcePayment;

  /// spec 074: fiscalDocumentReceiptSourcePaymentValue
  ///
  /// In en, this message translates to:
  /// **'Payment #{id}'**
  String fiscalDocumentReceiptSourcePaymentValue(int id);

  /// spec 074: fiscalDocumentPaidInvoicesSection
  ///
  /// In en, this message translates to:
  /// **'Paid invoices'**
  String get fiscalDocumentPaidInvoicesSection;

  /// spec 074: fiscalDocumentPaidInvoicesEmpty
  ///
  /// In en, this message translates to:
  /// **'No invoices.'**
  String get fiscalDocumentPaidInvoicesEmpty;

  /// spec 074: fiscalDocumentPaidInvoicesColumnInvoice
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get fiscalDocumentPaidInvoicesColumnInvoice;

  /// spec 074: fiscalDocumentPaidInvoicesColumnUuid
  ///
  /// In en, this message translates to:
  /// **'UUID'**
  String get fiscalDocumentPaidInvoicesColumnUuid;

  /// spec 074: fiscalDocumentPaidInvoicesColumnInstallment
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get fiscalDocumentPaidInvoicesColumnInstallment;

  /// spec 074: fiscalDocumentPaidInvoicesColumnPreviousBalance
  ///
  /// In en, this message translates to:
  /// **'Previous balance'**
  String get fiscalDocumentPaidInvoicesColumnPreviousBalance;

  /// spec 074: fiscalDocumentPaidInvoicesColumnAmount
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get fiscalDocumentPaidInvoicesColumnAmount;

  /// spec 074: fiscalDocumentPaidInvoicesColumnRemaining
  ///
  /// In en, this message translates to:
  /// **'Remaining balance'**
  String get fiscalDocumentPaidInvoicesColumnRemaining;

  /// spec 074: fiscalDocumentAddPaidInvoiceAction
  ///
  /// In en, this message translates to:
  /// **'Add invoice'**
  String get fiscalDocumentAddPaidInvoiceAction;

  /// spec 074: fiscalDocumentReceiptSummaryPayment
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get fiscalDocumentReceiptSummaryPayment;

  /// spec 074: fiscalDocumentReceiptSummaryAssigned
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get fiscalDocumentReceiptSummaryAssigned;

  /// spec 074: fiscalDocumentReceiptSummaryUnassigned
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get fiscalDocumentReceiptSummaryUnassigned;

  /// spec 074: fiscalDocumentBannerReceiptNoProposal
  ///
  /// In en, this message translates to:
  /// **'No stamped PPD invoices were found for this payment\'s orders and this recipient. Add them with \"Add invoice\".'**
  String get fiscalDocumentBannerReceiptNoProposal;

  /// spec 074: addPaidInvoiceTitle
  ///
  /// In en, this message translates to:
  /// **'Add invoice'**
  String get addPaidInvoiceTitle;

  /// spec 074: addPaidInvoiceIntro
  ///
  /// In en, this message translates to:
  /// **'Stamped invoices of {issuer} for {recipient}.'**
  String addPaidInvoiceIntro(String issuer, String recipient);

  /// spec 074: addPaidInvoiceEmpty
  ///
  /// In en, this message translates to:
  /// **'There are no stamped invoices for this recipient.'**
  String get addPaidInvoiceEmpty;

  /// spec 074: addPaidInvoiceAmountLabel
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get addPaidInvoiceAmountLabel;

  /// spec 074: addPaidInvoiceAmountHelper
  ///
  /// In en, this message translates to:
  /// **'Empty = the balance, up to what is left to assign'**
  String get addPaidInvoiceAmountHelper;

  /// spec 074: addPaidInvoiceSubmit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addPaidInvoiceSubmit;

  /// spec 074: editPaidInvoiceTitle
  ///
  /// In en, this message translates to:
  /// **'Amount paid · {folio}'**
  String editPaidInvoiceTitle(String folio);

  /// spec 074: editPaidInvoicePreviousBalance
  ///
  /// In en, this message translates to:
  /// **'Previous balance {amount}'**
  String editPaidInvoicePreviousBalance(String amount);

  /// spec 074: editPaidInvoiceAmountMax
  ///
  /// In en, this message translates to:
  /// **'Maximum {max} (the previous balance)'**
  String editPaidInvoiceAmountMax(String max);

  /// spec 074: editPaidInvoiceAmountPositive
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0'**
  String get editPaidInvoiceAmountPositive;

  /// spec 074: removePaidInvoiceTitle
  ///
  /// In en, this message translates to:
  /// **'Remove paid invoice'**
  String get removePaidInvoiceTitle;

  /// spec 074: removePaidInvoiceBody
  ///
  /// In en, this message translates to:
  /// **'Remove invoice {folio} from this receipt?'**
  String removePaidInvoiceBody(String folio);

  /// spec 074: fiscalDocumentHeaderPaymentDate
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get fiscalDocumentHeaderPaymentDate;

  /// spec 074: fiscalDocumentHeaderPaymentAmount
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get fiscalDocumentHeaderPaymentAmount;

  /// spec 074: fiscalDocumentHeaderOperationNumber
  ///
  /// In en, this message translates to:
  /// **'Operation no.'**
  String get fiscalDocumentHeaderOperationNumber;

  /// spec 074: fiscalDocumentHeaderOrderingBank
  ///
  /// In en, this message translates to:
  /// **'Ordering bank'**
  String get fiscalDocumentHeaderOrderingBank;

  /// spec 074: fiscalDocumentHeaderOrderingBankHelper
  ///
  /// In en, this message translates to:
  /// **'Only if the ordering bank is foreign'**
  String get fiscalDocumentHeaderOrderingBankHelper;

  /// spec 074: fiscalDocumentHeaderReceiptFixed
  ///
  /// In en, this message translates to:
  /// **'CFDI usage CP01 · Currency MXN (fixed on payment receipts)'**
  String get fiscalDocumentHeaderReceiptFixed;

  /// spec 074: apiErrorFiscalDocumentInvoiceNotPayable
  ///
  /// In en, this message translates to:
  /// **'The invoice cannot be paid by this receipt: it must be PPD, stamped and live, with no cancellation in process, and of the same issuer and recipient.'**
  String get apiErrorFiscalDocumentInvoiceNotPayable;

  /// spec 074: apiErrorFiscalDocumentInvoiceAlreadyOnReceipt
  ///
  /// In en, this message translates to:
  /// **'The invoice is already on this receipt.'**
  String get apiErrorFiscalDocumentInvoiceAlreadyOnReceipt;

  /// spec 074: apiErrorFiscalDocumentAmountExceedsBalance
  ///
  /// In en, this message translates to:
  /// **'The amount exceeds the invoice balance: {balance}.'**
  String apiErrorFiscalDocumentAmountExceedsBalance(String balance);

  /// spec 074: apiErrorFiscalDocumentAmountsExceedPayment
  ///
  /// In en, this message translates to:
  /// **'The amounts paid exceed the payment amount.'**
  String get apiErrorFiscalDocumentAmountsExceedPayment;

  /// spec 074: apiErrorFiscalDocumentAmountsNotEqualPayment
  ///
  /// In en, this message translates to:
  /// **'The amounts paid must equal the payment amount.'**
  String get apiErrorFiscalDocumentAmountsNotEqualPayment;

  /// spec 074: apiErrorFiscalDocumentPaymentDateOutOfRange
  ///
  /// In en, this message translates to:
  /// **'The payment date must be between the invoices\' dates and today.'**
  String get apiErrorFiscalDocumentPaymentDateOutOfRange;

  /// spec 074: apiErrorFiscalDocumentPaymentAlreadyReceipted
  ///
  /// In en, this message translates to:
  /// **'This payment already has a payment receipt.'**
  String get apiErrorFiscalDocumentPaymentAlreadyReceipted;

  /// spec 074: apiErrorFiscalDocumentPaymentOtherCustomer
  ///
  /// In en, this message translates to:
  /// **'The payment belongs to another customer.'**
  String get apiErrorFiscalDocumentPaymentOtherCustomer;

  /// spec 074: apiErrorFiscalDocumentReceiptNeedsPaymentData
  ///
  /// In en, this message translates to:
  /// **'Enter the payment date and amount before confirming.'**
  String get apiErrorFiscalDocumentReceiptNeedsPaymentData;

  /// spec 074: apiErrorFiscalDocumentReceiptPaysNoInvoice
  ///
  /// In en, this message translates to:
  /// **'Add at least one paid invoice before confirming.'**
  String get apiErrorFiscalDocumentReceiptPaysNoInvoice;

  /// spec 074: fiscalDocumentPaidInvoiceEditTooltip
  ///
  /// In en, this message translates to:
  /// **'Edit amount'**
  String get fiscalDocumentPaidInvoiceEditTooltip;

  /// spec 074: fiscalDocumentPaidInvoiceRemoveTooltip
  ///
  /// In en, this message translates to:
  /// **'Remove invoice'**
  String get fiscalDocumentPaidInvoiceRemoveTooltip;

  /// spec 074: fiscalDocumentHeaderOperationNumberTooLong
  ///
  /// In en, this message translates to:
  /// **'The operation number can have up to 50 characters.'**
  String get fiscalDocumentHeaderOperationNumberTooLong;

  /// spec 074: fiscalDocumentHeaderOrderingBankTooLong
  ///
  /// In en, this message translates to:
  /// **'The ordering bank can have up to 25 characters.'**
  String get fiscalDocumentHeaderOrderingBankTooLong;

  /// spec 075: API error message for `itinerary.not_open`
  ///
  /// In en, this message translates to:
  /// **'The itinerary is no longer open and can\'t be changed.'**
  String get apiErrorItineraryNotOpen;

  /// spec 075: API error message for `itinerary.not_departed`
  ///
  /// In en, this message translates to:
  /// **'The itinerary hasn\'t left yet.'**
  String get apiErrorItineraryNotDeparted;

  /// spec 075: API error message for `itinerary.cancelled`
  ///
  /// In en, this message translates to:
  /// **'The itinerary is cancelled.'**
  String get apiErrorItineraryCancelled;

  /// mbe-api#346: API error message for `itinerary.empty_stops` when the stop sequences are missing
  ///
  /// In en, this message translates to:
  /// **'Some stops have nothing loaded. Load or remove them before departing.'**
  String get apiErrorItineraryEmptyStops;

  /// mbe-api#346: API error message for `itinerary.empty_stops`; stops is a comma-separated list of stop numbers
  ///
  /// In en, this message translates to:
  /// **'These stops have nothing loaded: {stops}. Load or remove them before departing.'**
  String apiErrorItineraryEmptyStopsListed(String stops);

  /// spec 075: API error message for `itinerary.nothing_committed`
  ///
  /// In en, this message translates to:
  /// **'Nothing is loaded on this itinerary.'**
  String get apiErrorItineraryNothingCommitted;

  /// spec 075: API error message headline for `itinerary.lines_overcommitted`; the line ids follow, one per line
  ///
  /// In en, this message translates to:
  /// **'These lines are loaded beyond what\'s left to deliver'**
  String get apiErrorItineraryLinesOvercommitted;

  /// spec 075: API error message for `itinerary.stop_already_resolved`
  ///
  /// In en, this message translates to:
  /// **'This stop is already closed.'**
  String get apiErrorItineraryStopAlreadyResolved;

  /// spec 075: API error message for `itinerary.stop_lines_incomplete`
  ///
  /// In en, this message translates to:
  /// **'A line of the stop has no result.'**
  String get apiErrorItineraryStopLinesIncomplete;

  /// spec 075: API error message for `itinerary.stop_lines_malformed`
  ///
  /// In en, this message translates to:
  /// **'The lines\' results aren\'t valid.'**
  String get apiErrorItineraryStopLinesMalformed;

  /// spec 075: API error message for `itinerary.stop_delivered_exceeds_sent`
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {sent} were sent and {delivered} are recorded as delivered.'**
  String apiErrorItineraryStopDeliveredExceedsSent(
    String line,
    String sent,
    String delivered,
  );

  /// spec 075: API error message for `itinerary.stop_shortfall_needs_reason`
  ///
  /// In en, this message translates to:
  /// **'Line {line}: give a reason for what wasn\'t delivered.'**
  String apiErrorItineraryStopShortfallNeedsReason(String line);

  /// spec 075: API error message for `vehicle.open_itinerary_exists`
  ///
  /// In en, this message translates to:
  /// **'This vehicle already has itinerary {itinerary} open.'**
  String apiErrorVehicleOpenItineraryExists(String itinerary);

  /// spec 075: API error message for `delivery_order.not_in_preparation`
  ///
  /// In en, this message translates to:
  /// **'The delivery order is no longer in preparation; only orders in preparation can be loaded.'**
  String get apiErrorDeliveryOrderNotInPreparation;

  /// spec 075: API error message for `delivery_order.pickup_not_loadable`
  ///
  /// In en, this message translates to:
  /// **'A store-pickup order can\'t be loaded on an itinerary.'**
  String get apiErrorDeliveryOrderPickupNotLoadable;

  /// spec 075: API error message for `delivery_order_line.nothing_to_load`
  ///
  /// In en, this message translates to:
  /// **'This line has nothing left to load.'**
  String get apiErrorDeliveryOrderLineNothingToLoad;

  /// spec 075: API error message for `delivery_order_line.quantity_unavailable`
  ///
  /// In en, this message translates to:
  /// **'You asked to load {requested}, but only {available} are available.'**
  String apiErrorDeliveryOrderLineQuantityUnavailable(
    String requested,
    String available,
  );

  /// spec 075: record noun for `delivery_itinerary_stop`
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{stop} other{stops}}'**
  String apiResourceDeliveryItineraryStop(int count);

  /// spec 075: gender of the noun for `delivery_itinerary_stop`
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderDeliveryItineraryStop;

  /// spec 075: record noun for `delivery_itinerary_line`
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{itinerary line} other{itinerary lines}}'**
  String apiResourceDeliveryItineraryLine(int count);

  /// spec 075: gender of the noun for `delivery_itinerary_line`
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderDeliveryItineraryLine;

  /// spec 075: navDeliveryItineraries
  ///
  /// In en, this message translates to:
  /// **'Itineraries'**
  String get navDeliveryItineraries;

  /// spec 075: itineraryTitle
  ///
  /// In en, this message translates to:
  /// **'Itinerary {id}'**
  String itineraryTitle(int id);

  /// spec 075: itinerariesEmpty
  ///
  /// In en, this message translates to:
  /// **'There are no itineraries yet.'**
  String get itinerariesEmpty;

  /// spec 075: itineraryNotFoundBack
  ///
  /// In en, this message translates to:
  /// **'Back to Itineraries'**
  String get itineraryNotFoundBack;

  /// spec 075: itineraryActionUnknown
  ///
  /// In en, this message translates to:
  /// **'We can\'t tell whether it went through: the connection was lost. The itinerary was refreshed.'**
  String get itineraryActionUnknown;

  /// spec 075: itineraryColumnNumber
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get itineraryColumnNumber;

  /// spec 075: itineraryColumnDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get itineraryColumnDate;

  /// spec 075: itineraryColumnVehicle
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get itineraryColumnVehicle;

  /// spec 075: itineraryColumnOperator
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get itineraryColumnOperator;

  /// spec 075: itineraryColumnWarehouse
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get itineraryColumnWarehouse;

  /// spec 075: itineraryColumnStatus
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get itineraryColumnStatus;

  /// spec 075: itineraryColumnDeparture
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get itineraryColumnDeparture;

  /// spec 075: itineraryColumnReturn
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get itineraryColumnReturn;

  /// spec 075: itineraryDeparted
  ///
  /// In en, this message translates to:
  /// **'Departure {time}'**
  String itineraryDeparted(String time);

  /// spec 075: itineraryReturned
  ///
  /// In en, this message translates to:
  /// **'Return {time}'**
  String itineraryReturned(String time);

  /// spec 075: itineraryStatusOpen
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get itineraryStatusOpen;

  /// spec 075: itineraryStatusDeparted
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get itineraryStatusDeparted;

  /// spec 075: itineraryStatusClosed
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get itineraryStatusClosed;

  /// spec 075: itineraryStatusCancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get itineraryStatusCancelled;

  /// spec 075: itineraryStopOutcomePending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get itineraryStopOutcomePending;

  /// spec 075: itineraryStopOutcomeDelivered
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get itineraryStopOutcomeDelivered;

  /// spec 075: itineraryStopOutcomePartiallyDelivered
  ///
  /// In en, this message translates to:
  /// **'Partially delivered'**
  String get itineraryStopOutcomePartiallyDelivered;

  /// spec 075: itineraryStopOutcomeFailed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get itineraryStopOutcomeFailed;

  /// spec 075: itineraryReasonCustomerRefused
  ///
  /// In en, this message translates to:
  /// **'Customer refused'**
  String get itineraryReasonCustomerRefused;

  /// spec 075: itineraryReasonNobodyPresent
  ///
  /// In en, this message translates to:
  /// **'Nobody there'**
  String get itineraryReasonNobodyPresent;

  /// spec 075: itineraryReasonWrongAddress
  ///
  /// In en, this message translates to:
  /// **'Wrong address'**
  String get itineraryReasonWrongAddress;

  /// spec 075: itineraryReasonDamagedGoods
  ///
  /// In en, this message translates to:
  /// **'Damaged goods'**
  String get itineraryReasonDamagedGoods;

  /// spec 075: itineraryReasonOther
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get itineraryReasonOther;

  /// spec 075: itineraryFilterStatus
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get itineraryFilterStatus;

  /// spec 075: itineraryFilterStatusAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get itineraryFilterStatusAll;

  /// spec 075: itineraryFilterDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get itineraryFilterDate;

  /// spec 075: itineraryFilterVehicle
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get itineraryFilterVehicle;

  /// spec 075: itineraryFilterOperator
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get itineraryFilterOperator;

  /// spec 075: itineraryFilterWarehouse
  ///
  /// In en, this message translates to:
  /// **'Dispatch warehouse'**
  String get itineraryFilterWarehouse;

  /// spec 075: itineraryFilterAny
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get itineraryFilterAny;

  /// spec 075: itineraryHeaderComment
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get itineraryHeaderComment;

  /// spec 075: itineraryEditHeader
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get itineraryEditHeader;

  /// spec 075: itineraryNoOperator
  ///
  /// In en, this message translates to:
  /// **'No operator'**
  String get itineraryNoOperator;

  /// spec 075: itineraryNoneAssigned
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get itineraryNoneAssigned;

  /// spec 075: itineraryLicenseExpired
  ///
  /// In en, this message translates to:
  /// **'{operator}\'s licence expired on {date}.'**
  String itineraryLicenseExpired(String operator, String date);

  /// spec 075: itineraryActionNew
  ///
  /// In en, this message translates to:
  /// **'New itinerary'**
  String get itineraryActionNew;

  /// spec 075: itineraryActionAddStop
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get itineraryActionAddStop;

  /// spec 075: itineraryActionCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel itinerary'**
  String get itineraryActionCancel;

  /// spec 075: itineraryActionDepart
  ///
  /// In en, this message translates to:
  /// **'Depart'**
  String get itineraryActionDepart;

  /// spec 075: itineraryActionLoadAll
  ///
  /// In en, this message translates to:
  /// **'Load all'**
  String get itineraryActionLoadAll;

  /// spec 075: itineraryActionLoadLine
  ///
  /// In en, this message translates to:
  /// **'Load line'**
  String get itineraryActionLoadLine;

  /// spec 075: itineraryActionRemoveStop
  ///
  /// In en, this message translates to:
  /// **'Remove stop'**
  String get itineraryActionRemoveStop;

  /// spec 075: itineraryActionCloseStop
  ///
  /// In en, this message translates to:
  /// **'Close stop'**
  String get itineraryActionCloseStop;

  /// spec 075: itineraryActionPrintTicket
  ///
  /// In en, this message translates to:
  /// **'Print ticket'**
  String get itineraryActionPrintTicket;

  /// spec 075: itineraryActionPrintNotes
  ///
  /// In en, this message translates to:
  /// **'Print delivery notes'**
  String get itineraryActionPrintNotes;

  /// spec 075: itineraryDepartGuardNothing
  ///
  /// In en, this message translates to:
  /// **'Nothing is loaded yet.'**
  String get itineraryDepartGuardNothing;

  /// spec 075: itineraryDepartGuardEmptyStop
  ///
  /// In en, this message translates to:
  /// **'Stop {n} has nothing loaded.'**
  String itineraryDepartGuardEmptyStop(int n);

  /// spec 075: itineraryCancelledNote
  ///
  /// In en, this message translates to:
  /// **'This itinerary was cancelled before departure. What was loaded is pending again.'**
  String get itineraryCancelledNote;

  /// spec 075: itineraryStopTitle
  ///
  /// In en, this message translates to:
  /// **'Stop {n}'**
  String itineraryStopTitle(int n);

  /// spec 075: itineraryStopOrder
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String itineraryStopOrder(int id);

  /// spec 075: itineraryStopOrders
  ///
  /// In en, this message translates to:
  /// **'Orders {ids}'**
  String itineraryStopOrders(String ids);

  /// spec 075: itineraryStopEmpty
  ///
  /// In en, this message translates to:
  /// **'Nothing loaded yet.'**
  String get itineraryStopEmpty;

  /// spec 075: itineraryStopClosedAt
  ///
  /// In en, this message translates to:
  /// **'closed {time}'**
  String itineraryStopClosedAt(String time);

  /// spec 075: itineraryStopMenuTooltip
  ///
  /// In en, this message translates to:
  /// **'Stop actions'**
  String get itineraryStopMenuTooltip;

  /// spec 075: itineraryStopOrderLinkTooltip
  ///
  /// In en, this message translates to:
  /// **'Open the delivery order'**
  String get itineraryStopOrderLinkTooltip;

  /// spec 075: itineraryLineCode
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get itineraryLineCode;

  /// spec 075: itineraryLineProduct
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get itineraryLineProduct;

  /// spec 075: itineraryLineUnit
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get itineraryLineUnit;

  /// spec 075: itineraryLinePending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get itineraryLinePending;

  /// spec 075: itineraryLineLoaded
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get itineraryLineLoaded;

  /// spec 075: itineraryLineSent
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get itineraryLineSent;

  /// spec 075: itineraryLineDelivered
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get itineraryLineDelivered;

  /// spec 075: itineraryLineReturned
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get itineraryLineReturned;

  /// spec 075: itineraryLineReason
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get itineraryLineReason;

  /// spec 075: itineraryLineEditTooltip
  ///
  /// In en, this message translates to:
  /// **'Change the loaded quantity'**
  String get itineraryLineEditTooltip;

  /// spec 075: itineraryLineReleaseTooltip
  ///
  /// In en, this message translates to:
  /// **'Release the line'**
  String get itineraryLineReleaseTooltip;

  /// spec 075: itineraryNewTitle
  ///
  /// In en, this message translates to:
  /// **'New itinerary'**
  String get itineraryNewTitle;

  /// spec 075: itineraryFieldDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get itineraryFieldDate;

  /// spec 075: itineraryFieldVehicle
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get itineraryFieldVehicle;

  /// spec 075: itineraryFieldOperator
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get itineraryFieldOperator;

  /// spec 075: itineraryFieldWarehouse
  ///
  /// In en, this message translates to:
  /// **'Dispatch warehouse'**
  String get itineraryFieldWarehouse;

  /// spec 075: itineraryWarehouseHint
  ///
  /// In en, this message translates to:
  /// **'Empty uses your point of sale\'s warehouse.'**
  String get itineraryWarehouseHint;

  /// spec 075: itineraryFieldComment
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get itineraryFieldComment;

  /// spec 075: itineraryCreateButton
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get itineraryCreateButton;

  /// spec 075: itineraryHeaderTitle
  ///
  /// In en, this message translates to:
  /// **'Edit header · Itinerary {id}'**
  String itineraryHeaderTitle(int id);

  /// spec 075: itineraryAddStopTitle
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get itineraryAddStopTitle;

  /// spec 075: itineraryAddStopSearch
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get itineraryAddStopSearch;

  /// spec 075: itineraryAddStopEmpty
  ///
  /// In en, this message translates to:
  /// **'There are no orders in preparation.'**
  String get itineraryAddStopEmpty;

  /// spec 075: itineraryAddStopColumnFolio
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get itineraryAddStopColumnFolio;

  /// spec 075: itineraryAddStopColumnCustomer
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get itineraryAddStopColumnCustomer;

  /// spec 075: itineraryAddStopColumnAddress
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get itineraryAddStopColumnAddress;

  /// spec 075: itineraryAddStopColumnDate
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get itineraryAddStopColumnDate;

  /// spec 075: itineraryAddStopConfirm
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get itineraryAddStopConfirm;

  /// spec 075: itineraryPickOrderTitle
  ///
  /// In en, this message translates to:
  /// **'Choose the stop\'s order'**
  String get itineraryPickOrderTitle;

  /// spec 075: itineraryLoadLineTitle
  ///
  /// In en, this message translates to:
  /// **'Load line · Order {id}'**
  String itineraryLoadLineTitle(int id);

  /// spec 075: itineraryLoadLineEmpty
  ///
  /// In en, this message translates to:
  /// **'This order has no lines left to load.'**
  String get itineraryLoadLineEmpty;

  /// spec 075: itineraryLoadLinePending
  ///
  /// In en, this message translates to:
  /// **'{qty} pend.'**
  String itineraryLoadLinePending(String qty);

  /// spec 075: itineraryLoadLineConfirm
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get itineraryLoadLineConfirm;

  /// spec 075: itineraryQuantityLabel
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get itineraryQuantityLabel;

  /// spec 075: itineraryQuantityMax
  ///
  /// In en, this message translates to:
  /// **'Maximum {max}'**
  String itineraryQuantityMax(String max);

  /// spec 075: itineraryQuantityMaxBreakdown
  ///
  /// In en, this message translates to:
  /// **'Maximum {max} ({pending} pend. + {loaded} loaded)'**
  String itineraryQuantityMaxBreakdown(
    String max,
    String pending,
    String loaded,
  );

  /// spec 075: itineraryQuantityInvalid
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity above 0 and no more than the maximum.'**
  String get itineraryQuantityInvalid;

  /// spec 075: itineraryAdjustTitle
  ///
  /// In en, this message translates to:
  /// **'Loaded quantity · {code}'**
  String itineraryAdjustTitle(String code);

  /// spec 075: itineraryLoadAllTitle
  ///
  /// In en, this message translates to:
  /// **'Load all of order {id}?'**
  String itineraryLoadAllTitle(int id);

  /// spec 075: itineraryLoadAllBody
  ///
  /// In en, this message translates to:
  /// **'What is left to deliver of each line is loaded.'**
  String get itineraryLoadAllBody;

  /// spec 075: itineraryLoadAllConfirm
  ///
  /// In en, this message translates to:
  /// **'Load all'**
  String get itineraryLoadAllConfirm;

  /// spec 075: itineraryReleaseTitle
  ///
  /// In en, this message translates to:
  /// **'Release {code}?'**
  String itineraryReleaseTitle(String code);

  /// spec 075: itineraryReleaseBody
  ///
  /// In en, this message translates to:
  /// **'The loaded quantity is pending again on the order.'**
  String get itineraryReleaseBody;

  /// spec 075: itineraryReleaseConfirm
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get itineraryReleaseConfirm;

  /// spec 075: itineraryRemoveStopTitle
  ///
  /// In en, this message translates to:
  /// **'Remove stop {n}?'**
  String itineraryRemoveStopTitle(int n);

  /// spec 075: itineraryRemoveStopBody
  ///
  /// In en, this message translates to:
  /// **'What is loaded on this stop is released; the order is pending again.'**
  String get itineraryRemoveStopBody;

  /// spec 075: itineraryRemoveStopConfirm
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get itineraryRemoveStopConfirm;

  /// spec 075: itineraryCancelTitle
  ///
  /// In en, this message translates to:
  /// **'Cancel itinerary {id}?'**
  String itineraryCancelTitle(int id);

  /// spec 075: itineraryCancelBody
  ///
  /// In en, this message translates to:
  /// **'Everything loaded is released and the orders stay in preparation. This can\'t be undone.'**
  String get itineraryCancelBody;

  /// spec 075: itineraryCancelConfirm
  ///
  /// In en, this message translates to:
  /// **'Cancel itinerary'**
  String get itineraryCancelConfirm;

  /// spec 075: itineraryCancelDismiss
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get itineraryCancelDismiss;

  /// spec 075: itineraryDepartTitle
  ///
  /// In en, this message translates to:
  /// **'Depart itinerary {id}?'**
  String itineraryDepartTitle(int id);

  /// spec 075: itineraryDepartVehicleOperator
  ///
  /// In en, this message translates to:
  /// **'Vehicle {vehicle} · Operator {operator}'**
  String itineraryDepartVehicleOperator(String vehicle, String operator);

  /// spec 075: itineraryDepartCounts
  ///
  /// In en, this message translates to:
  /// **'{stops, plural, one{1 stop} other{{stops} stops}} · {lines, plural, one{1 line} other{{lines} lines}}'**
  String itineraryDepartCounts(int stops, int lines);

  /// spec 075: itineraryDepartWarning
  ///
  /// In en, this message translates to:
  /// **'Once it departs, what is loaded can\'t be changed.'**
  String get itineraryDepartWarning;

  /// spec 075: itineraryDepartConfirm
  ///
  /// In en, this message translates to:
  /// **'Depart'**
  String get itineraryDepartConfirm;

  /// spec 075: itineraryCloseTitle
  ///
  /// In en, this message translates to:
  /// **'Close stop {n}'**
  String itineraryCloseTitle(int n);

  /// spec 075: itineraryCloseSubtitle
  ///
  /// In en, this message translates to:
  /// **'{title} · Order {order} · {customer}'**
  String itineraryCloseSubtitle(String title, String order, String customer);

  /// spec 075: itineraryCloseReceiverSection
  ///
  /// In en, this message translates to:
  /// **'Who received'**
  String get itineraryCloseReceiverSection;

  /// spec 075: itineraryCloseReceiverName
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itineraryCloseReceiverName;

  /// spec 075: itineraryCloseReceiverId
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get itineraryCloseReceiverId;

  /// spec 075: itineraryCloseLinesSection
  ///
  /// In en, this message translates to:
  /// **'What they received'**
  String get itineraryCloseLinesSection;

  /// spec 075: itineraryCloseAllDelivered
  ///
  /// In en, this message translates to:
  /// **'All delivered'**
  String get itineraryCloseAllDelivered;

  /// spec 075: itineraryCloseNothingDelivered
  ///
  /// In en, this message translates to:
  /// **'Nothing delivered'**
  String get itineraryCloseNothingDelivered;

  /// spec 075: itineraryCloseSentLabel
  ///
  /// In en, this message translates to:
  /// **'Sent {qty}'**
  String itineraryCloseSentLabel(String qty);

  /// spec 075: itineraryCloseDeliveredField
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get itineraryCloseDeliveredField;

  /// spec 075: itineraryCloseReasonField
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get itineraryCloseReasonField;

  /// spec 075: itineraryCloseProofSection
  ///
  /// In en, this message translates to:
  /// **'Proof of delivery'**
  String get itineraryCloseProofSection;

  /// spec 075: itineraryCloseProofImage
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get itineraryCloseProofImage;

  /// spec 075: itineraryCloseProofSignature
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get itineraryCloseProofSignature;

  /// spec 075: itineraryCloseChooseImage
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get itineraryCloseChooseImage;

  /// spec 075: itineraryCloseRemoveImage
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get itineraryCloseRemoveImage;

  /// spec 075: itineraryCloseClearSignature
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get itineraryCloseClearSignature;

  /// spec 075: itineraryCloseSignatureHint
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get itineraryCloseSignatureHint;

  /// spec 075: itineraryCloseSignatureTooltip
  ///
  /// In en, this message translates to:
  /// **'Signature area'**
  String get itineraryCloseSignatureTooltip;

  /// spec 075: itineraryCloseImageTooLarge
  ///
  /// In en, this message translates to:
  /// **'The image is over 2 MB.'**
  String get itineraryCloseImageTooLarge;

  /// spec 075: itineraryCloseImageFormat
  ///
  /// In en, this message translates to:
  /// **'Choose a jpg or png image.'**
  String get itineraryCloseImageFormat;

  /// spec 075: itineraryCloseMissingTitle
  ///
  /// In en, this message translates to:
  /// **'Missing:'**
  String get itineraryCloseMissingTitle;

  /// spec 075: itineraryCloseMissingReceiver
  ///
  /// In en, this message translates to:
  /// **'the receiver\'s name'**
  String get itineraryCloseMissingReceiver;

  /// spec 075: itineraryCloseMissingId
  ///
  /// In en, this message translates to:
  /// **'the identification'**
  String get itineraryCloseMissingId;

  /// spec 075: itineraryCloseMissingProof
  ///
  /// In en, this message translates to:
  /// **'the proof of delivery'**
  String get itineraryCloseMissingProof;

  /// spec 075: itineraryCloseMissingReason
  ///
  /// In en, this message translates to:
  /// **'the reason for {product}'**
  String itineraryCloseMissingReason(String product);

  /// spec 075: itineraryCloseConfirm
  ///
  /// In en, this message translates to:
  /// **'Close stop'**
  String get itineraryCloseConfirm;

  /// spec 075: preview title of the trip ticket
  ///
  /// In en, this message translates to:
  /// **'Itinerary ticket · {id}'**
  String documentItineraryTicketTitle(String id);

  /// spec 075: preview title of the trip delivery notes
  ///
  /// In en, this message translates to:
  /// **'Delivery notes · itinerary {id}'**
  String documentItineraryNotesTitle(String id);

  /// No description provided for @apiErrorCommissionPeriodNotEnded.
  ///
  /// In en, this message translates to:
  /// **'{period} hasn\'t ended yet; it can\'t be closed.'**
  String apiErrorCommissionPeriodNotEnded(String period);

  /// No description provided for @apiErrorCommissionPeriodPreviousNotClosed.
  ///
  /// In en, this message translates to:
  /// **'To close {period}, the previous month must be closed first.'**
  String apiErrorCommissionPeriodPreviousNotClosed(String period);

  /// No description provided for @apiErrorCommissionPeriodLaterClosed.
  ///
  /// In en, this message translates to:
  /// **'A month after {period} is already closed.'**
  String apiErrorCommissionPeriodLaterClosed(String period);

  /// No description provided for @apiErrorCommissionPeriodAlreadyClosed.
  ///
  /// In en, this message translates to:
  /// **'The month of {period} is already closed.'**
  String apiErrorCommissionPeriodAlreadyClosed(String period);

  /// No description provided for @apiErrorCommissionPeriodAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'The month of {period} is already paid.'**
  String apiErrorCommissionPeriodAlreadyPaid(String period);

  /// No description provided for @apiErrorCommissionPeriodNotClosed.
  ///
  /// In en, this message translates to:
  /// **'The month of {period} is not closed.'**
  String apiErrorCommissionPeriodNotClosed(String period);

  /// No description provided for @apiErrorCommissionPeriodPaidCannotReopen.
  ///
  /// In en, this message translates to:
  /// **'The month of {period} is already paid and can\'t be reopened.'**
  String apiErrorCommissionPeriodPaidCannotReopen(String period);

  /// No description provided for @apiErrorCommissionAgentSalespersonNotAgent.
  ///
  /// In en, this message translates to:
  /// **'Employee #{salespersonId} is not a commission agent.'**
  String apiErrorCommissionAgentSalespersonNotAgent(String salespersonId);

  /// No description provided for @apiResourceCommission.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{commission label} other{commission labels}}'**
  String apiResourceCommission(int count);

  /// No description provided for @apiResourceGenderCommission.
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCommission;

  /// No description provided for @apiResourceCommissionAgent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{agent} other{agents}}'**
  String apiResourceCommissionAgent(int count);

  /// No description provided for @apiResourceGenderCommissionAgent.
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCommissionAgent;

  /// No description provided for @apiResourceCommissionParticipation.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{participation type} other{participation types}}'**
  String apiResourceCommissionParticipation(int count);

  /// No description provided for @apiResourceGenderCommissionParticipation.
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCommissionParticipation;

  /// No description provided for @apiResourceCommissionSalesperson.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{agent rate} other{agent rates}}'**
  String apiResourceCommissionSalesperson(int count);

  /// No description provided for @apiResourceGenderCommissionSalesperson.
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCommissionSalesperson;

  /// No description provided for @apiResourceCommissionProduct.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{product label} other{product labels}}'**
  String apiResourceCommissionProduct(int count);

  /// No description provided for @apiResourceGenderCommissionProduct.
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCommissionProduct;

  /// No description provided for @apiResourceCommissionPeriod.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{commission period} other{commission periods}}'**
  String apiResourceCommissionPeriod(int count);

  /// No description provided for @apiResourceGenderCommissionPeriod.
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderCommissionPeriod;

  /// No description provided for @apiResourceCommissionPeriodLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{commission line} other{commission lines}}'**
  String apiResourceCommissionPeriodLine(int count);

  /// No description provided for @apiResourceGenderCommissionPeriodLine.
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderCommissionPeriodLine;

  /// No description provided for @navCommissions.
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get navCommissions;

  /// No description provided for @commissionMonthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get commissionMonthsTitle;

  /// No description provided for @commissionColumnMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get commissionColumnMonth;

  /// No description provided for @commissionColumnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commissionColumnTotal;

  /// No description provided for @commissionColumnClosedAt.
  ///
  /// In en, this message translates to:
  /// **'Closed on'**
  String get commissionColumnClosedAt;

  /// No description provided for @commissionColumnPaidAt.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get commissionColumnPaidAt;

  /// No description provided for @commissionMonthsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No month has been closed yet.'**
  String get commissionMonthsEmptyTitle;

  /// No description provided for @commissionMonthsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You can review any month; the first one you close starts the history.'**
  String get commissionMonthsEmptyBody;

  /// No description provided for @commissionMonthsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the months.'**
  String get commissionMonthsLoadFailed;

  /// No description provided for @commissionOpenMonthAction.
  ///
  /// In en, this message translates to:
  /// **'Open month…'**
  String get commissionOpenMonthAction;

  /// No description provided for @commissionSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commissionSettingsAction;

  /// No description provided for @commissionViewMonthAction.
  ///
  /// In en, this message translates to:
  /// **'View {month}'**
  String commissionViewMonthAction(String month);

  /// No description provided for @commissionOpenMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Open month'**
  String get commissionOpenMonthTitle;

  /// No description provided for @commissionOpenMonthMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get commissionOpenMonthMonthLabel;

  /// No description provided for @commissionOpenMonthYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get commissionOpenMonthYearLabel;

  /// No description provided for @commissionOpenMonthConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commissionOpenMonthConfirm;

  /// No description provided for @commissionMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Commissions · {month}'**
  String commissionMonthTitle(String month);

  /// No description provided for @commissionMonthLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the month.'**
  String get commissionMonthLoadFailed;

  /// No description provided for @commissionPreviousMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get commissionPreviousMonthTooltip;

  /// No description provided for @commissionNextMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get commissionNextMonthTooltip;

  /// No description provided for @commissionAgentFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get commissionAgentFilterLabel;

  /// No description provided for @commissionClearAgentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear agent filter'**
  String get commissionClearAgentTooltip;

  /// No description provided for @commissionLiveNotice.
  ///
  /// In en, this message translates to:
  /// **'Live calculation, not final. Amounts can change until the month is closed.'**
  String get commissionLiveNotice;

  /// No description provided for @commissionMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Month total'**
  String get commissionMonthTotal;

  /// No description provided for @commissionAgentTotal.
  ///
  /// In en, this message translates to:
  /// **'Total for {agent}'**
  String commissionAgentTotal(String agent);

  /// No description provided for @commissionAgentFallback.
  ///
  /// In en, this message translates to:
  /// **'Agent #{id}'**
  String commissionAgentFallback(String id);

  /// No description provided for @commissionClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed on {date} by {employee}'**
  String commissionClosedOn(String date, String employee);

  /// No description provided for @commissionReopenedOn.
  ///
  /// In en, this message translates to:
  /// **'Reopened on {date} by {employee}'**
  String commissionReopenedOn(String date, String employee);

  /// No description provided for @commissionPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date} by {employee}'**
  String commissionPaidOn(String date, String employee);

  /// No description provided for @commissionColumnAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get commissionColumnAgent;

  /// No description provided for @commissionColumnScheme.
  ///
  /// In en, this message translates to:
  /// **'Scheme'**
  String get commissionColumnScheme;

  /// No description provided for @commissionColumnLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get commissionColumnLines;

  /// No description provided for @commissionColumnCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionColumnCommission;

  /// No description provided for @commissionColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get commissionColumnLabel;

  /// No description provided for @commissionColumnOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get commissionColumnOrder;

  /// No description provided for @commissionColumnPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commissionColumnPaid;

  /// No description provided for @commissionColumnCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get commissionColumnCustomer;

  /// No description provided for @commissionColumnProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commissionColumnProduct;

  /// No description provided for @commissionColumnParticipation.
  ///
  /// In en, this message translates to:
  /// **'Participation'**
  String get commissionColumnParticipation;

  /// No description provided for @commissionColumnRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get commissionColumnRate;

  /// No description provided for @commissionColumnAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commissionColumnAmount;

  /// No description provided for @commissionNoLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get commissionNoLabel;

  /// No description provided for @commissionRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get commissionRefund;

  /// No description provided for @commissionAssignAction.
  ///
  /// In en, this message translates to:
  /// **'Assign…'**
  String get commissionAssignAction;

  /// No description provided for @commissionMonthEmpty.
  ///
  /// In en, this message translates to:
  /// **'This month has no commissions.'**
  String get commissionMonthEmpty;

  /// No description provided for @commissionLinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'This agent has no lines this month.'**
  String get commissionLinesEmpty;

  /// No description provided for @commissionStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commissionStatusOpen;

  /// No description provided for @commissionStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get commissionStatusClosed;

  /// No description provided for @commissionStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commissionStatusPaid;

  /// No description provided for @commissionSchemeFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Full payment'**
  String get commissionSchemeFullyPaid;

  /// No description provided for @commissionSchemePartialPayments.
  ///
  /// In en, this message translates to:
  /// **'Partial payments'**
  String get commissionSchemePartialPayments;

  /// No description provided for @commissionActionClose.
  ///
  /// In en, this message translates to:
  /// **'Close month'**
  String get commissionActionClose;

  /// No description provided for @commissionActionReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get commissionActionReopen;

  /// No description provided for @commissionActionPay.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get commissionActionPay;

  /// No description provided for @commissionCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {month}'**
  String commissionCloseTitle(String month);

  /// No description provided for @commissionCloseBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} line will be saved for {total}.} other{{formatted} lines will be saved for {total}.}} From now on the month won\'t change, even if customers, rates or labels do.'**
  String commissionCloseBody(int count, String formatted, String total);

  /// No description provided for @commissionReopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reopen {month}'**
  String commissionReopenTitle(String month);

  /// No description provided for @commissionReopenBody.
  ///
  /// In en, this message translates to:
  /// **'The saved lines will be discarded. The month will be recalculated with current data and will have to be closed again.'**
  String get commissionReopenBody;

  /// No description provided for @commissionPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark {month} as paid'**
  String commissionPayTitle(String month);

  /// No description provided for @commissionPayBody.
  ///
  /// In en, this message translates to:
  /// **'Total {total}. A paid month is final: it can\'t be reopened or changed.'**
  String commissionPayBody(String total);

  /// No description provided for @commissionCloseBlockedNotEnded.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be closed: the month hasn\'t ended yet.'**
  String get commissionCloseBlockedNotEnded;

  /// No description provided for @commissionCloseBlockedPrevious.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be closed: {month} has to be closed first.'**
  String commissionCloseBlockedPrevious(String month);

  /// No description provided for @commissionCloseBlockedLater.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be closed: a later month is already closed.'**
  String get commissionCloseBlockedLater;

  /// No description provided for @commissionLineTitle.
  ///
  /// In en, this message translates to:
  /// **'Order line {n}'**
  String commissionLineTitle(String n);

  /// No description provided for @commissionLineFieldOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get commissionLineFieldOrderDate;

  /// No description provided for @commissionLineFieldPaidDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get commissionLineFieldPaidDate;

  /// No description provided for @commissionLineFieldCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get commissionLineFieldCustomer;

  /// No description provided for @commissionLineFieldProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commissionLineFieldProduct;

  /// No description provided for @commissionLineFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get commissionLineFieldLabel;

  /// No description provided for @commissionLineFieldLabelRate.
  ///
  /// In en, this message translates to:
  /// **'Label rate'**
  String get commissionLineFieldLabelRate;

  /// No description provided for @commissionLineFieldParticipation.
  ///
  /// In en, this message translates to:
  /// **'Participation'**
  String get commissionLineFieldParticipation;

  /// No description provided for @commissionLineFieldAgentShare.
  ///
  /// In en, this message translates to:
  /// **'Agent share'**
  String get commissionLineFieldAgentShare;

  /// No description provided for @commissionLineFieldEffectiveRate.
  ///
  /// In en, this message translates to:
  /// **'Effective rate'**
  String get commissionLineFieldEffectiveRate;

  /// No description provided for @commissionLineFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get commissionLineFieldPrice;

  /// No description provided for @commissionLineFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get commissionLineFieldQuantity;

  /// No description provided for @commissionLineFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commissionLineFieldAmount;

  /// No description provided for @commissionLineFieldFullCommission.
  ///
  /// In en, this message translates to:
  /// **'Full commission'**
  String get commissionLineFieldFullCommission;

  /// No description provided for @commissionLineFieldPaidPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent paid'**
  String get commissionLineFieldPaidPercent;

  /// No description provided for @commissionLineFieldMonthCommission.
  ///
  /// In en, this message translates to:
  /// **'Month commission'**
  String get commissionLineFieldMonthCommission;

  /// No description provided for @commissionLineFieldScheme.
  ///
  /// In en, this message translates to:
  /// **'Scheme'**
  String get commissionLineFieldScheme;

  /// No description provided for @commissionLineFieldOrderSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Order salesperson'**
  String get commissionLineFieldOrderSalesperson;

  /// No description provided for @commissionLineFieldCustomerSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Customer salesperson'**
  String get commissionLineFieldCustomerSalesperson;

  /// No description provided for @commissionLineFieldMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get commissionLineFieldMovement;

  /// No description provided for @commissionLineFieldSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get commissionLineFieldSale;

  /// No description provided for @commissionSectionLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get commissionSectionLabels;

  /// No description provided for @commissionSectionParticipations.
  ///
  /// In en, this message translates to:
  /// **'Participations'**
  String get commissionSectionParticipations;

  /// No description provided for @commissionSectionAgents.
  ///
  /// In en, this message translates to:
  /// **'Agents'**
  String get commissionSectionAgents;

  /// No description provided for @commissionSectionRates.
  ///
  /// In en, this message translates to:
  /// **'Agent rates'**
  String get commissionSectionRates;

  /// No description provided for @commissionSectionProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get commissionSectionProducts;

  /// No description provided for @commissionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission settings'**
  String get commissionSettingsTitle;

  /// No description provided for @commissionSettingsNote.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to open months and future calculations, never to closed months.'**
  String get commissionSettingsNote;

  /// No description provided for @commissionSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the settings.'**
  String get commissionSettingsLoadFailed;

  /// No description provided for @commissionSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commissionSearchLabel;

  /// No description provided for @commissionNewLabelAction.
  ///
  /// In en, this message translates to:
  /// **'+ New label'**
  String get commissionNewLabelAction;

  /// No description provided for @commissionNewParticipationAction.
  ///
  /// In en, this message translates to:
  /// **'+ New participation'**
  String get commissionNewParticipationAction;

  /// No description provided for @commissionNewAgentAction.
  ///
  /// In en, this message translates to:
  /// **'+ New agent'**
  String get commissionNewAgentAction;

  /// No description provided for @commissionViewRatesAction.
  ///
  /// In en, this message translates to:
  /// **'View rates'**
  String get commissionViewRatesAction;

  /// No description provided for @commissionAssignLabelAction.
  ///
  /// In en, this message translates to:
  /// **'+ Assign label'**
  String get commissionAssignLabelAction;

  /// No description provided for @commissionRemoveLabelAction.
  ///
  /// In en, this message translates to:
  /// **'Remove label'**
  String get commissionRemoveLabelAction;

  /// No description provided for @commissionLabelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no commission labels.'**
  String get commissionLabelsEmpty;

  /// No description provided for @commissionParticipationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no participation types.'**
  String get commissionParticipationsEmpty;

  /// No description provided for @commissionAgentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no commission agents.'**
  String get commissionAgentsEmpty;

  /// No description provided for @commissionProductLabelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no products with a commission label.'**
  String get commissionProductLabelsEmpty;

  /// No description provided for @commissionRatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose an agent to see their rates.'**
  String get commissionRatesEmpty;

  /// No description provided for @commissionRatesNoLabels.
  ///
  /// In en, this message translates to:
  /// **'Create labels and participation types first.'**
  String get commissionRatesNoLabels;

  /// No description provided for @commissionFieldRate.
  ///
  /// In en, this message translates to:
  /// **'Rate (%)'**
  String get commissionFieldRate;

  /// No description provided for @commissionFieldComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commissionFieldComment;

  /// No description provided for @commissionFieldEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get commissionFieldEmployee;

  /// No description provided for @commissionFieldScheme.
  ///
  /// In en, this message translates to:
  /// **'Scheme'**
  String get commissionFieldScheme;

  /// No description provided for @commissionSchemeChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the scheme applies to open months and future calculations, never to closed months.'**
  String get commissionSchemeChangeNote;

  /// No description provided for @commissionColumnRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get commissionColumnRateLabel;

  /// No description provided for @commissionNewLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'New commission label'**
  String get commissionNewLabelTitle;

  /// No description provided for @commissionEditLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit commission label'**
  String get commissionEditLabelTitle;

  /// No description provided for @commissionViewLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'View commission label'**
  String get commissionViewLabelTitle;

  /// No description provided for @commissionNewParticipationTitle.
  ///
  /// In en, this message translates to:
  /// **'New participation'**
  String get commissionNewParticipationTitle;

  /// No description provided for @commissionEditParticipationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit participation'**
  String get commissionEditParticipationTitle;

  /// No description provided for @commissionViewParticipationTitle.
  ///
  /// In en, this message translates to:
  /// **'View participation'**
  String get commissionViewParticipationTitle;

  /// No description provided for @commissionNewAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'New agent'**
  String get commissionNewAgentTitle;

  /// No description provided for @commissionEditAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit agent'**
  String get commissionEditAgentTitle;

  /// No description provided for @commissionViewAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'View agent'**
  String get commissionViewAgentTitle;

  /// No description provided for @commissionDeleteLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete label?'**
  String get commissionDeleteLabelTitle;

  /// No description provided for @commissionDeleteParticipationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete participation?'**
  String get commissionDeleteParticipationTitle;

  /// No description provided for @commissionDeleteAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete agent?'**
  String get commissionDeleteAgentTitle;

  /// No description provided for @commissionDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. This can\'t be undone.'**
  String commissionDeleteConfirmBody(String name);

  /// No description provided for @commissionRateClearNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to clear rates.'**
  String get commissionRateClearNotAllowed;

  /// No description provided for @commissionRateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commissionRateSaved;

  /// No description provided for @commissionRateSavedBefore.
  ///
  /// In en, this message translates to:
  /// **'Saved · was {previous}'**
  String commissionRateSavedBefore(String previous);

  /// No description provided for @commissionProductLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission label'**
  String get commissionProductLabelTitle;

  /// No description provided for @commissionProductLabelProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commissionProductLabelProduct;

  /// No description provided for @commissionProductLabelLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get commissionProductLabelLabel;

  /// No description provided for @commissionProductLabelAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get commissionProductLabelAssign;

  /// No description provided for @commissionProductFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commissionProductFilterLabel;

  /// No description provided for @commissionLabelFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get commissionLabelFilterLabel;

  /// No description provided for @commissionNameRequired.
  ///
  /// In en, this message translates to:
  /// **'The name is required.'**
  String get commissionNameRequired;

  /// No description provided for @commissionEmployeeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee.'**
  String get commissionEmployeeRequired;

  /// No description provided for @commissionPercentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, e.g. 2.5.'**
  String get commissionPercentInvalid;

  /// No description provided for @commissionPercentOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between 0 and 100.'**
  String get commissionPercentOutOfRange;

  /// No description provided for @commissionPercentTooPrecise.
  ///
  /// In en, this message translates to:
  /// **'At most 4 decimal places.'**
  String get commissionPercentTooPrecise;

  /// spec 079: navigation group
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get navPurchasesGroup;

  /// spec 079: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Purchase requests'**
  String get navPurchaseRequests;

  /// spec 079: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Request approval'**
  String get navPurchaseRequestApproval;

  /// spec 079: detail title with a folio
  ///
  /// In en, this message translates to:
  /// **'Request {folio}'**
  String purchaseRequestTitle(String folio);

  /// spec 079: detail title of an unnumbered draft
  ///
  /// In en, this message translates to:
  /// **'Request · Draft #{id}'**
  String purchaseRequestTitleDraft(String id);

  /// spec 079: status label
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get purchaseRequestStatusDraft;

  /// spec 079: status label
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get purchaseRequestStatusSubmitted;

  /// spec 079: status label
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get purchaseRequestStatusApproved;

  /// spec 079: status label
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get purchaseRequestStatusCancelled;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get purchaseRequestColFolio;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get purchaseRequestColFacility;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseRequestColWarehouse;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseRequestColStatus;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get purchaseRequestColCreator;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseRequestColDate;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get purchaseRequestColLines;

  /// spec 079: list column header
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseRequestColComment;

  /// spec 079: folio search box hint
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get purchaseRequestSearchHint;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get purchaseRequestFacetScope;

  /// spec 079: scope choice
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get purchaseRequestScopeMine;

  /// spec 079: scope choice
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get purchaseRequestScopeAll;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseRequestFacetStatus;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get purchaseRequestFacetFacility;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseRequestFacetWarehouse;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get purchaseRequestFacetCreator;

  /// spec 079: filter facet label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseRequestFacetDate;

  /// spec 079: empty list, own scope
  ///
  /// In en, this message translates to:
  /// **'You have no purchase requests.'**
  String get purchaseRequestEmptyMine;

  /// spec 079: empty list, all scope
  ///
  /// In en, this message translates to:
  /// **'There are no purchase requests.'**
  String get purchaseRequestEmptyAll;

  /// spec 079: empty list with filters
  ///
  /// In en, this message translates to:
  /// **'No request matches the filters.'**
  String get purchaseRequestFilteredEmpty;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseRequestFactStatus;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get purchaseRequestFactFolio;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseRequestFactWarehouse;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get purchaseRequestFactFacility;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseRequestFactComment;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get purchaseRequestFactCreator;

  /// spec 079: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Approved by'**
  String get purchaseRequestFactApprover;

  /// spec 079 / mbe-api#352: detail fact: the latest rejection
  ///
  /// In en, this message translates to:
  /// **'Last rejection'**
  String get purchaseRequestFactLastRejection;

  /// spec 079 / mbe-api#352: approval queue: tooltip on the icon of a request rejected before
  ///
  /// In en, this message translates to:
  /// **'Rejected before: {reason}'**
  String purchaseRequestRejectedTooltip(String reason);

  /// #408: marker on a compact queue row and title of the detail banner for a request that was rejected before
  ///
  /// In en, this message translates to:
  /// **'Rejected before'**
  String get purchaseRequestRejectedBefore;

  /// #408: hint above the compact approval queue when rows open the detail
  ///
  /// In en, this message translates to:
  /// **'Tap a request to review its lines and approve or reject it.'**
  String get purchaseRequestQueueHintOpen;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get purchaseRequestLineColCode;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get purchaseRequestLineColProduct;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseRequestLineColQuantity;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get purchaseRequestLineColDestination;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get purchaseRequestLineColToPurchase;

  /// spec 079: lines table header
  ///
  /// In en, this message translates to:
  /// **'Purchase order'**
  String get purchaseRequestLineColPurchaseOrder;

  /// spec 079: empty draft
  ///
  /// In en, this message translates to:
  /// **'Add the products you need.'**
  String get purchaseRequestLinesEmpty;

  /// spec 079: no facility note
  ///
  /// In en, this message translates to:
  /// **'Your user has no facility assigned.'**
  String get purchaseRequestNoFacility;

  /// spec 079: line edit icon
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get purchaseRequestLineEditTooltip;

  /// spec 079: line remove icon
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get purchaseRequestLineRemoveTooltip;

  /// spec 079: back link
  ///
  /// In en, this message translates to:
  /// **'Back to purchase requests'**
  String get purchaseRequestBackToList;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get purchaseRequestNewAction;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get purchaseRequestEditHeader;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get purchaseRequestAddProduct;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get purchaseRequestSubmit;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get purchaseRequestCancel;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get purchaseRequestApprove;

  /// spec 079: action
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get purchaseRequestReject;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get purchaseRequestNewTitle;

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get purchaseRequestNewSubmit;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get purchaseRequestEditHeaderTitle;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseRequestFieldWarehouse;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseRequestFieldComment;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get purchaseRequestFieldProduct;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get purchaseRequestFieldName;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseRequestFieldQuantity;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get purchaseRequestFieldDestination;

  /// spec 079: field label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get purchaseRequestFieldReason;

  /// spec 079: quantity helper
  ///
  /// In en, this message translates to:
  /// **'minimum {n}'**
  String purchaseRequestQuantityMinimum(String n);

  /// spec 079: quantity validation
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than 0, with at most 2 decimals.'**
  String get purchaseRequestQuantityInvalid;

  /// spec 079: header warehouse helper once numbered
  ///
  /// In en, this message translates to:
  /// **'only warehouses of {facility}'**
  String purchaseRequestWarehouseFacilityHelper(String facility);

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get purchaseRequestAddProductTitle;

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get purchaseRequestAddProductSubmit;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get purchaseRequestEditLineTitle;

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get purchaseRequestSaveButton;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get purchaseRequestRemoveTitle;

  /// spec 079: dialog body
  ///
  /// In en, this message translates to:
  /// **'Remove {code} from the request.'**
  String purchaseRequestRemoveBody(String code);

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get purchaseRequestRemoveAction;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get purchaseRequestSubmitTitle;

  /// spec 079: first submit prompt
  ///
  /// In en, this message translates to:
  /// **'Submitting gives it its folio and sends it for approval. It can\'t be edited afterwards.'**
  String get purchaseRequestSubmitFirstBody;

  /// spec 079: resubmit prompt
  ///
  /// In en, this message translates to:
  /// **'It goes back to approval with folio {serial}. It can\'t be edited afterwards.'**
  String purchaseRequestSubmitResubmitBody(String serial);

  /// spec 079: submit prompt heading for minimum warnings
  ///
  /// In en, this message translates to:
  /// **'Below the purchase minimum:'**
  String get purchaseRequestSubmitBelowMinimum;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Approve request {folio}?'**
  String purchaseRequestApproveTitle(String folio);

  /// spec 079: approve prompt summary
  ///
  /// In en, this message translates to:
  /// **'{facility} · {warehouse} · {lines, plural, =1{1 line} other{{lines} lines}}'**
  String purchaseRequestApproveSummary(
    String facility,
    String warehouse,
    int lines,
  );

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get purchaseRequestApproveAction;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Reject request {folio}'**
  String purchaseRequestRejectTitle(String folio);

  /// spec 079: reject dialog note
  ///
  /// In en, this message translates to:
  /// **'The request returns to draft and keeps its folio.'**
  String get purchaseRequestRejectNote;

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get purchaseRequestRejectAction;

  /// spec 079: dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get purchaseRequestCancelTitle;

  /// spec 079: cancel prompt for a numbered request
  ///
  /// In en, this message translates to:
  /// **'Cancel request {folio}: it becomes cancelled and can no longer be used.'**
  String purchaseRequestCancelBody(String folio);

  /// spec 079: cancel prompt for a draft
  ///
  /// In en, this message translates to:
  /// **'Cancel the draft.'**
  String get purchaseRequestCancelDraftBody;

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get purchaseRequestCancelAction;

  /// spec 079: dialog button that keeps the request
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get purchaseRequestBack;

  /// spec 079: queue bulk action
  ///
  /// In en, this message translates to:
  /// **'Approve selected ({n})'**
  String purchaseRequestApproveSelected(String n);

  /// spec 079: empty approval queue
  ///
  /// In en, this message translates to:
  /// **'There are no requests pending approval.'**
  String get purchaseRequestQueueEmpty;

  /// spec 079: single approve SnackBar
  ///
  /// In en, this message translates to:
  /// **'Request {folio} approved.'**
  String purchaseRequestApprovedSnack(String folio);

  /// spec 079: bulk approve SnackBar
  ///
  /// In en, this message translates to:
  /// **'{n} requests approved.'**
  String purchaseRequestBulkApprovedSnack(String n);

  /// spec 079: bulk result dialog title
  ///
  /// In en, this message translates to:
  /// **'Approval result'**
  String get purchaseRequestBulkResultTitle;

  /// spec 079: bulk result dialog summary
  ///
  /// In en, this message translates to:
  /// **'{approved} of {total} requests approved.'**
  String purchaseRequestBulkResultSummary(String approved, String total);

  /// spec 079: bulk result dialog heading
  ///
  /// In en, this message translates to:
  /// **'Not approved:'**
  String get purchaseRequestBulkResultRefused;

  /// spec 079: bulk result refused row
  ///
  /// In en, this message translates to:
  /// **'{folio} · {facility}: {reason}'**
  String purchaseRequestBulkResultRefusedItem(
    String folio,
    String facility,
    String reason,
  );

  /// spec 079: dialog button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get purchaseRequestResultClose;

  /// spec 079: minimum-quantity warning line
  ///
  /// In en, this message translates to:
  /// **'{code}: {quantity} is less than the purchase minimum ({minimum}).'**
  String purchaseRequestBelowMinimum(
    String code,
    String quantity,
    String minimum,
  );

  /// spec 079: names the order that blocks unmarking a line
  ///
  /// In en, this message translates to:
  /// **'Purchase order {n}'**
  String purchaseRequestRefusalOrder(String n);

  /// spec 079: mbe-api error code `purchase_request.not_draft`
  ///
  /// In en, this message translates to:
  /// **'Only a draft request can be changed or submitted.'**
  String get apiErrorPurchaseRequestNotDraft;

  /// spec 079: mbe-api error code `purchase_request.not_submitted`
  ///
  /// In en, this message translates to:
  /// **'The request is no longer submitted; someone else approved, rejected or cancelled it.'**
  String get apiErrorPurchaseRequestNotSubmitted;

  /// spec 079: mbe-api error code `purchase_request.no_lines`
  ///
  /// In en, this message translates to:
  /// **'The request has no lines.'**
  String get apiErrorPurchaseRequestNoLines;

  /// spec 079: mbe-api error code `purchase_request.line_without_quantity`
  ///
  /// In en, this message translates to:
  /// **'A line of the request has no quantity.'**
  String get apiErrorPurchaseRequestLineWithoutQuantity;

  /// spec 079: mbe-api error code `purchase_request.facility_locked`
  ///
  /// In en, this message translates to:
  /// **'A numbered request can only move to a warehouse of its own facility.'**
  String get apiErrorPurchaseRequestFacilityLocked;

  /// spec 079: mbe-api error code `purchase_request.warehouse_facility_changed`
  ///
  /// In en, this message translates to:
  /// **'The warehouse changed facility while saving. Try again.'**
  String get apiErrorPurchaseRequestWarehouseFacilityChanged;

  /// spec 079: mbe-api error code `purchase_request.already_cancelled`
  ///
  /// In en, this message translates to:
  /// **'The request is already cancelled.'**
  String get apiErrorPurchaseRequestAlreadyCancelled;

  /// spec 079: mbe-api error code `purchase_request.lines_not_markable`
  ///
  /// In en, this message translates to:
  /// **'Lines can be marked only on a submitted or approved request.'**
  String get apiErrorPurchaseRequestLinesNotMarkable;

  /// spec 079: mbe-api error code `purchase_request.line_on_live_order`
  ///
  /// In en, this message translates to:
  /// **'The line is on a live purchase order and can\'t be unmarked.'**
  String get apiErrorPurchaseRequestLineOnLiveOrder;

  /// spec 079: mbe-api error code `purchase_request.lines_on_live_order`
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One line of the request is} other{{count} lines of the request are}} on a live purchase order.'**
  String apiErrorPurchaseRequestLinesOnLiveOrder(int count);

  /// spec 079: mbe-api error code `product.not_purchasable`
  ///
  /// In en, this message translates to:
  /// **'Product {product} isn\'t purchasable.'**
  String apiErrorProductNotPurchasable(String product);

  /// spec 080: navigation destination
  ///
  /// In en, this message translates to:
  /// **'To purchase'**
  String get navToPurchase;

  /// spec 080: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get navPurchaseOrders;

  /// spec 080: detail title
  ///
  /// In en, this message translates to:
  /// **'Purchase order {id}'**
  String purchaseOrderTitle(String id);

  /// spec 080: Por comprar: name of the group without a supplier
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get toPurchaseNoSupplier;

  /// spec 080: line count of a group, a receipt or an order
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line} other{{n} lines}}'**
  String toPurchaseLineCount(int n);

  /// spec 080: Por comprar: estimated total of a group
  ///
  /// In en, this message translates to:
  /// **'est. {total}'**
  String toPurchaseEstimate(String total);

  /// #412: a group's line count while a search hides some of its lines
  ///
  /// In en, this message translates to:
  /// **'{shown, plural, =1{1 of {total} lines matches} other{{shown} of {total} lines match}}'**
  String toPurchaseLineCountMatching(int shown, int total);

  /// #412: second header line, the whole group's figures while a search is active
  ///
  /// In en, this message translates to:
  /// **'Whole group: {total, plural, =1{1 line} other{{total} lines}} · est. {amount}'**
  String toPurchaseWholeGroup(int total, String amount);

  /// spec 080: Por comprar: toolbar action over the selected group
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get toPurchaseCreateOrder;

  /// mbe-api#382: Por comprar: Crear orden while a search narrows the group, with how many lines it takes
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Create order with 1 line} other{Create order with {n} lines}}'**
  String toPurchaseCreateOrderWith(int n);

  /// spec 080: Por comprar: tooltip while no group is selected
  ///
  /// In en, this message translates to:
  /// **'Choose a group with a supplier to create the order.'**
  String get toPurchaseCreateOrderNoSelection;

  /// spec 080: Por comprar: reload action
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get toPurchaseRefresh;

  /// spec 080: Por comprar: note on a group without a supplier
  ///
  /// In en, this message translates to:
  /// **'Add them by hand to an order.'**
  String get toPurchaseNoSupplierHint;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get toPurchaseColRequest;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get toPurchaseColCode;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get toPurchaseColProduct;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get toPurchaseColQuantity;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get toPurchaseColWarehouse;

  /// spec 080: Por comprar column
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get toPurchaseColCost;

  /// spec 080: Por comprar: a line whose cost is 0
  ///
  /// In en, this message translates to:
  /// **'no cost'**
  String get toPurchaseNoCost;

  /// spec 080: Por comprar filter facet
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get toPurchaseFacetFacility;

  /// spec 080 / mbe-api#354: Por comprar filter facet
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get toPurchaseFacetSupplier;

  /// spec 080 / mbe-api#354: Por comprar search box
  ///
  /// In en, this message translates to:
  /// **'Product code or name'**
  String get toPurchaseSearchHint;

  /// spec 080: Por comprar: empty state
  ///
  /// In en, this message translates to:
  /// **'There are no lines pending purchase.'**
  String get toPurchaseEmpty;

  /// spec 080: Por comprar: the groups shown on this page, of all
  ///
  /// In en, this message translates to:
  /// **'{start}–{end} of {total} groups'**
  String toPurchasePaginationSummary(String start, String end, String total);

  /// spec 080: Por comprar: after Crear orden
  ///
  /// In en, this message translates to:
  /// **'Order {id} created with {n, plural, =1{1 line} other{{n} lines}}.'**
  String toPurchaseCreatedSnack(String id, int n);

  /// spec 080: sentence appended to a SnackBar when lines were left out
  ///
  /// In en, this message translates to:
  /// **' {k, plural, =1{1 line was} other{{k} lines were}} already on another order.'**
  String purchaseOrderLeftOutSnack(int k);

  /// spec 080 / mbe-api#353: sentence appended to a SnackBar: lines left out because their request is no longer approved
  ///
  /// In en, this message translates to:
  /// **' {k, plural, =1{1 line is from a request that is no longer approved.} other{{k} lines are from requests that are no longer approved.}}'**
  String purchaseOrderSkippedNotApprovedSnack(int k);

  /// spec 080 / mbe-api#353: sentence appended to a SnackBar: lines left out because they are no longer marked to purchase
  ///
  /// In en, this message translates to:
  /// **' {k, plural, =1{1 line is no longer marked to purchase.} other{{k} lines are no longer marked to purchase.}}'**
  String purchaseOrderSkippedNotMarkedSnack(int k);

  /// spec 080 / mbe-api#353: sentence appended to a SnackBar: lines left out for a reason this client does not know
  ///
  /// In en, this message translates to:
  /// **' {k, plural, =1{1 line was left out.} other{{k} lines were left out.}}'**
  String purchaseOrderSkippedOtherSnack(int k);

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get purchaseOrderColNumber;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseOrderColSupplier;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseOrderColStatus;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get purchaseOrderColDelivery;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get purchaseOrderColCreator;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseOrderColDate;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get purchaseOrderColLines;

  /// spec 080: list column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get purchaseOrderColTotal;

  /// spec 080: list number search hint
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get purchaseOrderSearchHint;

  /// spec 080: list facet
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get purchaseOrderFacetScope;

  /// spec 080: list scope option
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get purchaseOrderScopeMine;

  /// spec 080: list scope option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get purchaseOrderScopeAll;

  /// spec 080: list facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseOrderFacetStatus;

  /// spec 080: list facet
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseOrderFacetSupplier;

  /// spec 080: list facet
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get purchaseOrderFacetCreator;

  /// spec 080: list facet
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseOrderFacetDate;

  /// spec 080: list empty state, own orders
  ///
  /// In en, this message translates to:
  /// **'You have no purchase orders.'**
  String get purchaseOrderEmptyMine;

  /// spec 080: list empty state, all orders
  ///
  /// In en, this message translates to:
  /// **'There are no purchase orders.'**
  String get purchaseOrderEmptyAll;

  /// spec 080: list toolbar action
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get purchaseOrderNewAction;

  /// spec 080: detail fact
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get purchaseOrderFactStatus;

  /// spec 080: detail fact
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseOrderFactSupplier;

  /// spec 080: detail fact
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get purchaseOrderFactDelivery;

  /// spec 080: detail fact
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseOrderFactNotes;

  /// spec 080: detail fact
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get purchaseOrderFactCreator;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get purchaseOrderLineColCode;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get purchaseOrderLineColProduct;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseOrderLineColWarehouse;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseOrderLineColQuantity;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get purchaseOrderLineColPrice;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get purchaseOrderLineColTax;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get purchaseOrderLineColAmount;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get purchaseOrderLineColReceived;

  /// spec 080: detail lines column
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get purchaseOrderLineColPending;

  /// spec 080: request folio after a line's product name
  ///
  /// In en, this message translates to:
  /// **'Req. {serial}'**
  String purchaseOrderLineRequest(String serial);

  /// spec 080: draft line icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get purchaseOrderLineEditTooltip;

  /// spec 080: draft line icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get purchaseOrderLineRemoveTooltip;

  /// spec 080: totals band
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get purchaseOrderTotalSubtotal;

  /// spec 080: totals band
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get purchaseOrderTotalTax;

  /// spec 080: totals band
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get purchaseOrderTotalTotal;

  /// spec 080: empty draft
  ///
  /// In en, this message translates to:
  /// **'Add products or the lines of an approved request.'**
  String get purchaseOrderLinesEmpty;

  /// spec 080: detail receipts section
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get purchaseOrderReceiptsTitle;

  /// spec 080: detail receipts section row
  ///
  /// In en, this message translates to:
  /// **'Receipt {id}'**
  String purchaseOrderReceiptItem(String id);

  /// spec 080: detail receipts section row action
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get purchaseOrderReceiptOpen;

  /// spec 080: back link
  ///
  /// In en, this message translates to:
  /// **'Back to purchase orders'**
  String get purchaseOrderBackToList;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get purchaseOrderEditHeader;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get purchaseOrderAddProduct;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Add request'**
  String get purchaseOrderAddRequest;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get purchaseOrderConfirm;

  /// spec 080: Confirmar tooltip on a draft without lines
  ///
  /// In en, this message translates to:
  /// **'Add at least one line to confirm.'**
  String get purchaseOrderConfirmNoLinesTooltip;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get purchaseOrderCancelAction;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get purchaseOrderPrint;

  /// spec 080: detail action
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get purchaseOrderEmailAction;

  /// spec 080: remove-line prompt button
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get purchaseOrderRemoveAction;

  /// spec 080: prompt dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get purchaseOrderBack;

  /// spec 080: dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get purchaseOrderAddAction;

  /// spec 080: dialog submit
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get purchaseOrderCreateAction;

  /// spec 080: dialog title
  ///
  /// In en, this message translates to:
  /// **'New purchase order'**
  String get purchaseOrderNewTitle;

  /// spec 080: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit header'**
  String get purchaseOrderEditHeaderTitle;

  /// spec 080: dialog title
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get purchaseOrderAddProductTitle;

  /// spec 080: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get purchaseOrderEditLineTitle;

  /// spec 080: dialog title
  ///
  /// In en, this message translates to:
  /// **'Add lines from a request'**
  String get purchaseOrderAddRequestTitle;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseOrderFieldSupplier;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get purchaseOrderFieldDelivery;

  /// spec 080: tooltip of the delivery date field's clear button
  ///
  /// In en, this message translates to:
  /// **'Clear delivery date'**
  String get purchaseOrderClearDelivery;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseOrderFieldNotes;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get purchaseOrderFieldProduct;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseOrderFieldQuantity;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get purchaseOrderFieldWarehouse;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get purchaseOrderFieldPrice;

  /// spec 080: dialog field helper
  ///
  /// In en, this message translates to:
  /// **'before VAT'**
  String get purchaseOrderFieldPriceHelper;

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get purchaseOrderFieldTax;

  /// spec 080: tax-rate option label
  ///
  /// In en, this message translates to:
  /// **'{rate} %'**
  String purchaseOrderTaxRateOption(String rate);

  /// spec 080: dialog field
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get purchaseOrderFieldRequest;

  /// spec 080: dialog field helper
  ///
  /// In en, this message translates to:
  /// **'approved requests only'**
  String get purchaseOrderFieldRequestHelper;

  /// spec 080: approved-request option
  ///
  /// In en, this message translates to:
  /// **'{serial} · {facility} · {warehouse}'**
  String purchaseOrderRequestOption(
    String serial,
    String facility,
    String warehouse,
  );

  /// spec 080: quantity validation
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity above 0, with at most 4 decimals.'**
  String get purchaseOrderQuantityInvalid;

  /// spec 080: price validation
  ///
  /// In en, this message translates to:
  /// **'Enter a price of 0 or more, with at most 7 decimals.'**
  String get purchaseOrderPriceInvalid;

  /// spec 080: prompt title
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get purchaseOrderRemoveTitle;

  /// spec 080: prompt body
  ///
  /// In en, this message translates to:
  /// **'Remove {product} from the order.'**
  String purchaseOrderRemoveBody(String product);

  /// spec 080: prompt title
  ///
  /// In en, this message translates to:
  /// **'Confirm order {id}?'**
  String purchaseOrderConfirmTitle(String id);

  /// spec 080: confirm prompt summary; lines is the formatted line count
  ///
  /// In en, this message translates to:
  /// **'{supplier} · {lines} · Total {total}'**
  String purchaseOrderConfirmSummary(
    String supplier,
    String lines,
    String total,
  );

  /// spec 080: confirm prompt
  ///
  /// In en, this message translates to:
  /// **'Receipts will be created in {warehouses}.'**
  String purchaseOrderConfirmReceipts(String warehouses);

  /// spec 080: confirm prompt zero-price note
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line with price 0} other{{n} lines with price 0}}: {products}.'**
  String purchaseOrderConfirmZeroPrice(int n, String products);

  /// spec 080: confirm prompt
  ///
  /// In en, this message translates to:
  /// **'It can no longer be edited.'**
  String get purchaseOrderConfirmIrreversible;

  /// spec 080: SnackBar after confirm
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Order confirmed; 1 receipt created.} other{Order confirmed; {n} receipts created.}}'**
  String purchaseOrderConfirmedSnack(int n);

  /// spec 080: prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel order {id}'**
  String purchaseOrderCancelTitle(String id);

  /// spec 080: cancel prompt
  ///
  /// In en, this message translates to:
  /// **'The order is cancelled. Its request lines go back to Por comprar.'**
  String get purchaseOrderCancelBody;

  /// spec 080: SnackBar after adding a request's lines
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line added.} other{{n} lines added.}}'**
  String purchaseOrderAddRequestSnack(int n);

  /// spec 080: price-0 warning line
  ///
  /// In en, this message translates to:
  /// **'{code} {name}: price 0; it won\'t update the cost.'**
  String purchaseOrderZeroPriceWarning(String code, String name);

  /// spec 080 / mbe-api#353: warning line: the product added belongs to another supplier
  ///
  /// In en, this message translates to:
  /// **'{code}: its supplier is {supplier}, not the order\'s.'**
  String purchaseOrderSupplierMismatchWarning(String code, String supplier);

  /// spec 080 / mbe-api#353: warning line: the product added belongs to another supplier, whose name the server did not send
  ///
  /// In en, this message translates to:
  /// **'{code}: it belongs to another supplier, not the order\'s.'**
  String purchaseOrderSupplierMismatchWarningUnnamed(String code);

  /// spec 080: email dialog title
  ///
  /// In en, this message translates to:
  /// **'Send order {id} by email'**
  String purchaseOrderEmailTitle(String id);

  /// spec 080: email dialog field
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get purchaseOrderEmailRecipients;

  /// spec 080: email dialog field
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get purchaseOrderEmailMessage;

  /// spec 080: email message counter
  ///
  /// In en, this message translates to:
  /// **'{count} / 1000'**
  String purchaseOrderEmailMessageCounter(String count);

  /// spec 080: email dialog hint
  ///
  /// In en, this message translates to:
  /// **'Suggested from the supplier\'s contacts'**
  String get purchaseOrderEmailSuggestions;

  /// spec 080: email dialog hint when no suggestions
  ///
  /// In en, this message translates to:
  /// **'No suggested addresses; type one.'**
  String get purchaseOrderEmailNoSuggestions;

  /// spec 080: SnackBar after sending
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Order sent to 1 recipient.} other{Order sent to {n} recipients.}}'**
  String purchaseOrderEmailSentSnack(int n);

  /// ui#310: draft action: email the quotation request
  ///
  /// In en, this message translates to:
  /// **'Email quotation'**
  String get purchaseQuotationEmailAction;

  /// ui#310: draft action: preview and print the quotation request
  ///
  /// In en, this message translates to:
  /// **'Print quotation'**
  String get purchaseQuotationPrintAction;

  /// ui#310: tooltip on the quotation actions of a draft without lines
  ///
  /// In en, this message translates to:
  /// **'Add at least one line to request a quotation.'**
  String get purchaseQuotationNoLinesTooltip;

  /// ui#310: document preview title
  ///
  /// In en, this message translates to:
  /// **'Quotation request {id}'**
  String purchaseQuotationTitle(String id);

  /// ui#310: email dialog title for a quotation request
  ///
  /// In en, this message translates to:
  /// **'Email quotation request {id}'**
  String purchaseQuotationEmailTitle(String id);

  /// ui#310: SnackBar after sending a quotation request
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Quotation request sent to 1 recipient.} other{Quotation request sent to {n} recipients.}}'**
  String purchaseQuotationEmailSentSnack(int n);

  /// spec 080: mbe-api error code `purchase_order.no_supplier`
  ///
  /// In en, this message translates to:
  /// **'The order has no supplier.'**
  String get apiErrorPurchaseOrderNoSupplier;

  /// spec 080: mbe-api error code `purchase_order.no_lines`
  ///
  /// In en, this message translates to:
  /// **'The order has no lines.'**
  String get apiErrorPurchaseOrderNoLines;

  /// spec 080: mbe-api error code `purchase_order.line_without_quantity`
  ///
  /// In en, this message translates to:
  /// **'Every line must have a quantity above zero.'**
  String get apiErrorPurchaseOrderLineWithoutQuantity;

  /// spec 080: mbe-api error code `purchase_order.already_cancelled`
  ///
  /// In en, this message translates to:
  /// **'The order is already cancelled.'**
  String get apiErrorPurchaseOrderAlreadyCancelled;

  /// spec 080: mbe-api error code `purchase_order.confirmed_cannot_cancel`
  ///
  /// In en, this message translates to:
  /// **'A confirmed order cannot be cancelled.'**
  String get apiErrorPurchaseOrderConfirmedCannotCancel;

  /// spec 080: mbe-api error code `purchase_order.not_confirmed`
  ///
  /// In en, this message translates to:
  /// **'Only a confirmed order can be printed or emailed.'**
  String get apiErrorPurchaseOrderNotConfirmed;

  /// ui#310: mbe-api error code `purchase_order.not_draft`
  ///
  /// In en, this message translates to:
  /// **'Only a draft order can be sent as a quotation request.'**
  String get apiErrorPurchaseOrderNotDraft;

  /// spec 080: mbe-api error code `purchase_order.nothing_pending`
  ///
  /// In en, this message translates to:
  /// **'There are no pending lines to order for that supplier and facility.'**
  String get apiErrorPurchaseOrderNothingPending;

  /// mbe-api#382: error code `purchase_order.lines_not_in_group`
  ///
  /// In en, this message translates to:
  /// **'Some of those lines are no longer pending in this group. The list was reloaded; check it and try again.'**
  String get apiErrorPurchaseOrderLinesNotInGroup;

  /// spec 080: mbe-api error code `purchase_order.nothing_to_add`
  ///
  /// In en, this message translates to:
  /// **'The request has no pending lines to order.'**
  String get apiErrorPurchaseOrderNothingToAdd;

  /// spec 080: mbe-api error code `purchase_order.request_not_approved`
  ///
  /// In en, this message translates to:
  /// **'The request is not approved.'**
  String get apiErrorPurchaseOrderRequestNotApproved;

  /// spec 081: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Expense vouchers'**
  String get navExpenseVouchers;

  /// spec 081: detail title
  ///
  /// In en, this message translates to:
  /// **'Expense voucher {id}'**
  String expenseVoucherTitle(String id);

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get expenseVoucherColNumber;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseVoucherColDate;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get expenseVoucherColCreator;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get expenseVoucherColStatus;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get expenseVoucherColFacility;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get expenseVoucherColLines;

  /// spec 081: list column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get expenseVoucherColTotal;

  /// spec 081: list facet
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get expenseVoucherFacetScope;

  /// spec 081: list scope option
  ///
  /// In en, this message translates to:
  /// **'My vouchers'**
  String get expenseVoucherScopeMine;

  /// spec 081: list scope option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get expenseVoucherScopeAll;

  /// spec 081: list facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get expenseVoucherFacetStatus;

  /// spec 081: list status option: the server has one cancelled value for both
  ///
  /// In en, this message translates to:
  /// **'Cancelled/Voided'**
  String get expenseVoucherStatusFilterCancelled;

  /// spec 081: list facet
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get expenseVoucherFacetCreator;

  /// spec 081: list facet
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseVoucherFacetDate;

  /// spec 081: list facet, administrators only
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get expenseVoucherFacetFacility;

  /// spec 081: list toolbar action
  ///
  /// In en, this message translates to:
  /// **'New voucher'**
  String get expenseVoucherNewAction;

  /// spec 081: list empty state
  ///
  /// In en, this message translates to:
  /// **'There are no expense vouchers yet.'**
  String get expenseVoucherEmpty;

  /// spec 081: list filtered-empty state
  ///
  /// In en, this message translates to:
  /// **'No voucher matches the filters.'**
  String get expenseVoucherEmptyFiltered;

  /// spec 081: state label
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get expenseVoucherStatusDraft;

  /// spec 081: state label
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get expenseVoucherStatusConfirmed;

  /// spec 081: state label: a cancelled draft
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get expenseVoucherStatusCancelled;

  /// spec 081: state label: a confirmed voucher that was voided
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get expenseVoucherStatusVoided;

  /// spec 081: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get expenseVoucherFactStatus;

  /// spec 081: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get expenseVoucherFactCreator;

  /// spec 081: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseVoucherFactDate;

  /// spec 081: detail fact: cash session and its drawer
  ///
  /// In en, this message translates to:
  /// **'Session {id} · {drawer}'**
  String expenseVoucherFactSession(String id, String drawer);

  /// spec 081: detail fact: suffix when the voucher session is closed
  ///
  /// In en, this message translates to:
  /// **'(closed)'**
  String get expenseVoucherFactSessionClosed;

  /// spec 081: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseVoucherFactNotes;

  /// spec 081: detail fact label, administrators only
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get expenseVoucherFactFacility;

  /// spec 081: lines table header
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseVoucherLineColExpense;

  /// spec 081: lines table header
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get expenseVoucherLineColNote;

  /// spec 081: lines table header
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseVoucherLineColAmount;

  /// spec 081: line row icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseVoucherLineEditTooltip;

  /// spec 081: line row icon tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get expenseVoucherLineRemoveTooltip;

  /// spec 081: totals band label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get expenseVoucherTotalLabel;

  /// #422: empty lines on a voucher the viewer cannot add to (cancelled, voided, or someone else's draft)
  ///
  /// In en, this message translates to:
  /// **'No lines.'**
  String get expenseVoucherNoLines;

  /// spec 081: empty draft text
  ///
  /// In en, this message translates to:
  /// **'Add at least one expense to be able to confirm the voucher.'**
  String get expenseVoucherLinesEmpty;

  /// spec 081: list banner: no valid session
  ///
  /// In en, this message translates to:
  /// **'Open a cash session to record expense vouchers.'**
  String get expenseVoucherBannerNoSession;

  /// spec 081: list and detail banner: stale session
  ///
  /// In en, this message translates to:
  /// **'Your cash session {id} is from a previous day. Close it to record expense vouchers.'**
  String expenseVoucherBannerStaleSession(String id);

  /// spec 081: detail banner: own draft, stale session
  ///
  /// In en, this message translates to:
  /// **'Your cash session {id} is from a previous day. Close it to confirm this voucher.'**
  String expenseVoucherBannerDraftStaleSession(String id);

  /// spec 081: link in the stale-session banner
  ///
  /// In en, this message translates to:
  /// **'View session'**
  String get expenseVoucherBannerViewSession;

  /// spec 081: detail banner: own draft, no valid session
  ///
  /// In en, this message translates to:
  /// **'Open a cash session to confirm this voucher.'**
  String get expenseVoucherBannerDraftNoSession;

  /// spec 081: detail banner: draft from another session
  ///
  /// In en, this message translates to:
  /// **'When you confirm it, it moves to your current session {id}.'**
  String expenseVoucherBannerDraftMoves(String id);

  /// spec 081: detail action
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseVoucherAddAction;

  /// spec 081: reason Agregar gasto is disabled
  ///
  /// In en, this message translates to:
  /// **'There are no expenses in the catalog.'**
  String get expenseVoucherAddDisabledEmpty;

  /// spec 081: reason Agregar gasto is disabled
  ///
  /// In en, this message translates to:
  /// **'You have no access to the expenses catalog.'**
  String get expenseVoucherAddDisabledNoAccess;

  /// spec 081: detail action: edit the voucher notes
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseVoucherEditNotes;

  /// spec 081: detail action
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get expenseVoucherConfirmAction;

  /// spec 081: tooltip: Confirmar disabled while the total is 0
  ///
  /// In en, this message translates to:
  /// **'Add at least one expense with an amount above zero.'**
  String get expenseVoucherConfirmDisabledTooltip;

  /// spec 081: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel voucher'**
  String get expenseVoucherCancelAction;

  /// spec 081: detail action
  ///
  /// In en, this message translates to:
  /// **'Void voucher'**
  String get expenseVoucherVoidAction;

  /// spec 081: detail action
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get expenseVoucherPrintAction;

  /// spec 081: remove-line prompt confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get expenseVoucherRemoveAction;

  /// spec 081: dialog dismiss button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get expenseVoucherBackAction;

  /// spec 081: add-line dialog submit
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get expenseVoucherAddButton;

  /// spec 081: not-found state link
  ///
  /// In en, this message translates to:
  /// **'Back to expense vouchers'**
  String get expenseVoucherBackToList;

  /// spec 081: dialog title
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseVoucherAddTitle;

  /// spec 081: dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseVoucherEditTitle;

  /// spec 081: dialog title
  ///
  /// In en, this message translates to:
  /// **'Voucher notes'**
  String get expenseVoucherNotesTitle;

  /// spec 081: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseVoucherFieldExpense;

  /// spec 081: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseVoucherFieldAmount;

  /// spec 081: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get expenseVoucherFieldNote;

  /// spec 081: dialog field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseVoucherFieldNotes;

  /// spec 081: void dialog field label
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get expenseVoucherFieldReason;

  /// spec 081: line dialog amount error
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero, with up to 2 decimals.'**
  String get expenseVoucherAmountInvalid;

  /// spec 081: remove-line prompt title
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get expenseVoucherRemoveTitle;

  /// spec 081: remove-line prompt body
  ///
  /// In en, this message translates to:
  /// **'{expense} · {amount}'**
  String expenseVoucherRemoveBody(String expense, String amount);

  /// spec 081: confirm prompt title
  ///
  /// In en, this message translates to:
  /// **'Confirm voucher {id}?'**
  String expenseVoucherConfirmTitle(String id);

  /// spec 081: confirm prompt summary
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 expense} other{{n} expenses}} · Total {total}'**
  String expenseVoucherConfirmSummary(int n, String total);

  /// spec 081: confirm prompt: target session
  ///
  /// In en, this message translates to:
  /// **'It will be deducted from the expected cash of session {id}.'**
  String expenseVoucherConfirmSession(String id);

  /// spec 081: confirm prompt
  ///
  /// In en, this message translates to:
  /// **'It can no longer be edited.'**
  String get expenseVoucherConfirmIrreversible;

  /// spec 081: confirm prompt: draft from another session
  ///
  /// In en, this message translates to:
  /// **'It moves from session {from} to your current session {to}.'**
  String expenseVoucherConfirmMove(String from, String to);

  /// spec 081: SnackBar after confirm
  ///
  /// In en, this message translates to:
  /// **'Voucher confirmed'**
  String get expenseVoucherConfirmedSnack;

  /// spec 081: cancel prompt title
  ///
  /// In en, this message translates to:
  /// **'Cancel voucher {id}'**
  String expenseVoucherCancelTitle(String id);

  /// spec 081: cancel prompt body
  ///
  /// In en, this message translates to:
  /// **'The voucher is cancelled and does not count in the cash cut.'**
  String get expenseVoucherCancelBody;

  /// spec 081: void dialog title
  ///
  /// In en, this message translates to:
  /// **'Void voucher {id}'**
  String expenseVoucherVoidTitle(String id);

  /// spec 081: void dialog summary
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 expense} other{{n} expenses}} · Total {total} · Session {session}'**
  String expenseVoucherVoidSummary(int n, String total, String session);

  /// spec 081: void dialog body
  ///
  /// In en, this message translates to:
  /// **'The amount goes back to the expected cash.'**
  String get expenseVoucherVoidBody;

  /// spec 081: SnackBar after void
  ///
  /// In en, this message translates to:
  /// **'Voucher voided'**
  String get expenseVoucherVoidedSnack;

  /// spec 081: mbe-api error code `expense_voucher.not_cashier`
  ///
  /// In en, this message translates to:
  /// **'Only the cashier who made this expense voucher can change it.'**
  String get apiErrorExpenseVoucherNotCashier;

  /// spec 081: mbe-api error code `expense_voucher.not_confirmed`
  ///
  /// In en, this message translates to:
  /// **'The expense voucher is not confirmed.'**
  String get apiErrorExpenseVoucherNotConfirmed;

  /// spec 081: mbe-api error code `expense_voucher.total_not_positive`
  ///
  /// In en, this message translates to:
  /// **'The voucher total must be above zero.'**
  String get apiErrorExpenseVoucherTotalNotPositive;

  /// spec 081: mbe-api error code `expense_voucher.unknown_category`
  ///
  /// In en, this message translates to:
  /// **'The chosen expense category no longer exists.'**
  String get apiErrorExpenseVoucherUnknownCategory;

  /// spec 082: navigation destination
  ///
  /// In en, this message translates to:
  /// **'Supplier payments'**
  String get navSupplierPayments;

  /// spec 082: detail title
  ///
  /// In en, this message translates to:
  /// **'Supplier payment {id}'**
  String supplierPaymentTitle(String id);

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get supplierPaymentColNumber;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get supplierPaymentColDate;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierPaymentColSupplier;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get supplierPaymentColMethod;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Ref.'**
  String get supplierPaymentColReference;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get supplierPaymentColAmount;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get supplierPaymentColCredit;

  /// spec 082: list column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get supplierPaymentColStatus;

  /// spec 082: list facet
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierPaymentFacetSupplier;

  /// spec 082: list facet
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get supplierPaymentFacetDate;

  /// spec 082: list facet
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get supplierPaymentFacetMethod;

  /// spec 082: list facet
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get supplierPaymentFacetStatus;

  /// spec 082: list facet
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get supplierPaymentFacetFacility;

  /// spec 082: list facet option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get supplierPaymentFilterAll;

  /// spec 082: state label
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get supplierPaymentStatusActive;

  /// spec 082: state label
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get supplierPaymentStatusCancelled;

  /// spec 082: list toolbar action
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get supplierPaymentRecordAction;

  /// spec 082: list toolbar action at the compact tier
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get supplierPaymentRecordActionShort;

  /// spec 082: list empty state
  ///
  /// In en, this message translates to:
  /// **'There are no supplier payments yet.'**
  String get supplierPaymentEmpty;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get supplierPaymentFactAmount;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get supplierPaymentFactApplied;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get supplierPaymentFactCredit;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierPaymentFactSupplier;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get supplierPaymentFactMethod;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get supplierPaymentFactDate;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get supplierPaymentFactFacility;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get supplierPaymentFactSerial;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Ref.'**
  String get supplierPaymentFactReference;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get supplierPaymentFactNotes;

  /// spec 082: detail fact label
  ///
  /// In en, this message translates to:
  /// **'Cash register'**
  String get supplierPaymentFactCashSession;

  /// spec 082: detail cash session fact
  ///
  /// In en, this message translates to:
  /// **'Session {id}'**
  String supplierPaymentCashSessionLink(String id);

  /// spec 082: detail banner
  ///
  /// In en, this message translates to:
  /// **'Payment recorded in the previous system: no serial, and it can\'t be applied to orders.'**
  String get supplierPaymentLegacyBanner;

  /// spec 082: detail banner
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled. Its applications were reversed.'**
  String get supplierPaymentCancelledBanner;

  /// spec 082: detail note replacing Cancelar pago
  ///
  /// In en, this message translates to:
  /// **'This payment\'s cash session is closed; it can no longer be cancelled.'**
  String get supplierPaymentSessionClosedNote;

  /// spec 082: detail not-found state
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find the payment.'**
  String get supplierPaymentNotFound;

  /// spec 082: detail not-found action
  ///
  /// In en, this message translates to:
  /// **'Back to payments'**
  String get supplierPaymentNotFoundBack;

  /// spec 082: detail section
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get supplierPaymentApplicationsTitle;

  /// spec 082: detail empty applications
  ///
  /// In en, this message translates to:
  /// **'This payment has no applications.'**
  String get supplierPaymentApplicationsEmpty;

  /// spec 082: applications column
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get supplierPaymentColOrder;

  /// spec 082: applications column
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get supplierPaymentColApplied;

  /// spec 082: applications column
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get supplierPaymentColApplicationDate;

  /// spec 082: applications column
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get supplierPaymentColApplicationStatus;

  /// spec 082: application row action tooltip
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get supplierPaymentReverseAction;

  /// spec 082: detail action
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get supplierPaymentApplyAction;

  /// spec 082: detail action
  ///
  /// In en, this message translates to:
  /// **'Cancel payment'**
  String get supplierPaymentCancelAction;

  /// spec 082: dialog dismiss label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get supplierPaymentBack;

  /// spec 082: record dialog title
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get supplierPaymentRecordTitle;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierPaymentFieldSupplier;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get supplierPaymentFieldMethod;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get supplierPaymentFieldAmount;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get supplierPaymentFieldDate;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get supplierPaymentFieldReference;

  /// spec 082: record field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get supplierPaymentFieldNotes;

  /// spec 082: record field, administrators with no facility
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get supplierPaymentFieldFacility;

  /// spec 082: record dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get supplierPaymentRecordSubmit;

  /// spec 082: validation
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero, with at most two decimals.'**
  String get supplierPaymentAmountInvalid;

  /// spec 082: supplier balance figure
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get supplierPaymentBalanceOwed;

  /// spec 082: supplier balance figure
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get supplierPaymentBalanceCredit;

  /// spec 082: supplier balance figure
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get supplierPaymentBalanceNet;

  /// spec 082: orders block title
  ///
  /// In en, this message translates to:
  /// **'Apply to orders'**
  String get supplierPaymentOrdersTitle;

  /// spec 082: orders block fill action
  ///
  /// In en, this message translates to:
  /// **'Apply in order'**
  String get supplierPaymentOrdersFill;

  /// spec 082: orders block column
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get supplierPaymentColConfirmed;

  /// spec 082: orders block column
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get supplierPaymentColOrderTotal;

  /// spec 082: orders block column
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get supplierPaymentColOrderBalance;

  /// spec 082: orders block column
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get supplierPaymentColToPay;

  /// spec 082: row validation
  ///
  /// In en, this message translates to:
  /// **'It can\'t be more than the balance, {balance}.'**
  String supplierPaymentRowAboveBalance(String balance);

  /// spec 082: orders block footer
  ///
  /// In en, this message translates to:
  /// **'Applied {applied} · Left as credit {left}'**
  String supplierPaymentFooterNormal(String applied, String left);

  /// spec 082: orders block footer error (record)
  ///
  /// In en, this message translates to:
  /// **'What you\'re applying is more than the payment amount.'**
  String get supplierPaymentFooterAboveAmount;

  /// spec 082: orders block footer error (apply)
  ///
  /// In en, this message translates to:
  /// **'What you\'re applying is more than the available credit.'**
  String get supplierPaymentFooterAboveCredit;

  /// spec 082: orders block footer error
  ///
  /// In en, this message translates to:
  /// **'You can apply to at most 50 orders per payment.'**
  String get supplierPaymentFooterTooMany;

  /// spec 082: record, supplier with no open orders
  ///
  /// In en, this message translates to:
  /// **'This supplier has no orders to pay. The payment will stay as credit in their favor.'**
  String get supplierPaymentNoOpenOrders;

  /// spec 082: record, cutoff not set
  ///
  /// In en, this message translates to:
  /// **'There is no balance cutoff date yet, so no order accepts payments. The payment will stay as credit in the supplier\'s favor.'**
  String get supplierPaymentCutoffNotSet;

  /// spec 082: record, cash method with a valid session
  ///
  /// In en, this message translates to:
  /// **'It comes out of your cash register (session {id}) with the current date and time. For an expense with no purchase order, use an expense voucher.'**
  String supplierPaymentCashValid(String id);

  /// spec 082: record, network failure
  ///
  /// In en, this message translates to:
  /// **'We don\'t know whether the payment was recorded: the connection was lost. Look for it in Supplier payments before trying again.'**
  String get supplierPaymentUnknownResult;

  /// spec 082: apply dialog title
  ///
  /// In en, this message translates to:
  /// **'Apply payment'**
  String get supplierPaymentApplyTitle;

  /// spec 082: apply dialog line
  ///
  /// In en, this message translates to:
  /// **'Available credit: {credit}'**
  String supplierPaymentApplyAvailable(String credit);

  /// spec 082: apply dialog empty state
  ///
  /// In en, this message translates to:
  /// **'This supplier has no orders to pay.'**
  String get supplierPaymentApplyNoOrders;

  /// spec 082: apply dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get supplierPaymentApplySubmit;

  /// spec 082: cancel dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel payment'**
  String get supplierPaymentCancelTitle;

  /// spec 082: cancel dialog body with live applications
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 application ({sum}) will be reversed. The payment will be cancelled and this can\'t be undone.} other{{count} applications ({sum}) will be reversed. The payment will be cancelled and this can\'t be undone.}}'**
  String supplierPaymentCancelWithApplications(int count, String sum);

  /// spec 082: cancel dialog body
  ///
  /// In en, this message translates to:
  /// **'The payment will be cancelled and this can\'t be undone.'**
  String get supplierPaymentCancelNoApplications;

  /// spec 082: cancel dialog field
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get supplierPaymentCancelReason;

  /// spec 082: cancel dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Cancel payment'**
  String get supplierPaymentCancelConfirm;

  /// spec 082: reverse dialog target line
  ///
  /// In en, this message translates to:
  /// **'{amount} applied to purchase order #{orderId}.'**
  String supplierPaymentReverseTarget(String amount, String orderId);

  /// spec 082: apply-credit dialog title
  ///
  /// In en, this message translates to:
  /// **'Apply credit'**
  String get supplierPaymentApplyCreditTitle;

  /// spec 082: apply-credit dialog heading
  ///
  /// In en, this message translates to:
  /// **'Choose the payment'**
  String get supplierPaymentApplyCreditChoose;

  /// spec 082: apply-credit option
  ///
  /// In en, this message translates to:
  /// **'Payment {id} · credit {credit}'**
  String supplierPaymentApplyCreditOption(String id, String credit);

  /// spec 082: apply-credit dialog field
  ///
  /// In en, this message translates to:
  /// **'Amount to apply'**
  String get supplierPaymentApplyCreditAmount;

  /// spec 082: apply-credit dialog hint
  ///
  /// In en, this message translates to:
  /// **'Maximum {max}'**
  String supplierPaymentApplyCreditMax(String max);

  /// spec 082: purchase order section title
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get supplierPaymentOrderSectionTitle;

  /// spec 082: order section figure
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get supplierPaymentOrderTotal;

  /// spec 082: order section figure
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get supplierPaymentOrderPaid;

  /// spec 082: order section figure
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get supplierPaymentOrderBalance;

  /// spec 082: order section, order does not count
  ///
  /// In en, this message translates to:
  /// **'This order was confirmed before balances began; it carries no balance in the system.'**
  String get supplierPaymentOrderBeforeCutoff;

  /// #414: an order whose payments do not count, when the supplier balance (and so the reason) is unknown
  ///
  /// In en, this message translates to:
  /// **'This order carries no balance in the system.'**
  String get supplierPaymentOrderNoBalance;

  /// spec 082: order section, no cutoff
  ///
  /// In en, this message translates to:
  /// **'There is no balance cutoff date yet; this order carries no balance in the system.'**
  String get supplierPaymentOrderNoCutoff;

  /// spec 082: order section action
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get supplierPaymentOrderRecord;

  /// spec 082: order section action
  ///
  /// In en, this message translates to:
  /// **'Apply credit'**
  String get supplierPaymentOrderApplyCredit;

  /// spec 082: order section column
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get supplierPaymentColPayment;

  /// spec 082: order section empty applications
  ///
  /// In en, this message translates to:
  /// **'This order has no payments applied.'**
  String get supplierPaymentOrderNoApplications;

  /// spec 082: snackbar
  ///
  /// In en, this message translates to:
  /// **'Payment recorded.'**
  String get supplierPaymentSnackRecorded;

  /// spec 082: snackbar
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Payment applied to 1 order.} other{Payment applied to {count} orders.}}'**
  String supplierPaymentSnackApplied(int count);

  /// spec 082: snackbar
  ///
  /// In en, this message translates to:
  /// **'Application reversed.'**
  String get supplierPaymentSnackReversed;

  /// spec 082: snackbar
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled.'**
  String get supplierPaymentSnackCancelled;

  /// spec 082: supplier record action
  ///
  /// In en, this message translates to:
  /// **'View payments'**
  String get supplierViewPayments;

  /// spec 082: mbe-api error code `supplier_payment.already_cancelled`
  ///
  /// In en, this message translates to:
  /// **'This payment was already cancelled.'**
  String get apiErrorSupplierPaymentAlreadyCancelled;

  /// spec 082: mbe-api error code `supplier_payment.amount_exceeds_balance`
  ///
  /// In en, this message translates to:
  /// **'The amount is more than the purchase order\'s balance. Another payment may have been applied meanwhile.'**
  String get apiErrorSupplierPaymentAmountExceedsBalance;

  /// spec 082: mbe-api error code `supplier_payment.amounts_exceed_credit`
  ///
  /// In en, this message translates to:
  /// **'What you\'re applying is more than the payment\'s available credit.'**
  String get apiErrorSupplierPaymentAmountsExceedCredit;

  /// spec 082: mbe-api error code `supplier_payment.application_already_reversed`
  ///
  /// In en, this message translates to:
  /// **'This application was already reversed.'**
  String get apiErrorSupplierPaymentApplicationAlreadyReversed;

  /// spec 082: mbe-api error code `supplier_payment.cancelled`
  ///
  /// In en, this message translates to:
  /// **'The payment is cancelled and can no longer be applied.'**
  String get apiErrorSupplierPaymentCancelled;

  /// spec 082: mbe-api error code `supplier_payment.cutoff_not_set`
  ///
  /// In en, this message translates to:
  /// **'There is no balance cutoff date yet, so no order accepts payments.'**
  String get apiErrorSupplierPaymentCutoffNotSet;

  /// spec 082: mbe-api error code `supplier_payment.facility_not_nameable`
  ///
  /// In en, this message translates to:
  /// **'You can\'t choose this payment\'s facility.'**
  String get apiErrorSupplierPaymentFacilityNotNameable;

  /// spec 082: mbe-api error code `supplier_payment.legacy_not_applicable`
  ///
  /// In en, this message translates to:
  /// **'A payment from the previous system can\'t be applied to orders.'**
  String get apiErrorSupplierPaymentLegacyNotApplicable;

  /// spec 082: mbe-api error code `supplier_payment.order_before_cutoff`
  ///
  /// In en, this message translates to:
  /// **'The order was confirmed before the balance cutoff and accepts no payments.'**
  String get apiErrorSupplierPaymentOrderBeforeCutoff;

  /// spec 082: mbe-api error code `supplier_payment.order_other_supplier`
  ///
  /// In en, this message translates to:
  /// **'The purchase order belongs to another supplier.'**
  String get apiErrorSupplierPaymentOrderOtherSupplier;

  /// spec 082: `purchase_order.not_confirmed` in a supplier payment context (override of 080's print text)
  ///
  /// In en, this message translates to:
  /// **'The purchase order isn\'t confirmed, or is cancelled, so it accepts no payments.'**
  String get apiErrorSupplierPaymentOrderNotConfirmed;

  /// spec 082: record, cash method with no session
  ///
  /// In en, this message translates to:
  /// **'To pay in cash you need a cash session opened today.'**
  String get supplierPaymentCashNoSession;

  /// spec 082: record, link beside the no-session notice
  ///
  /// In en, this message translates to:
  /// **'Go to cash sessions'**
  String get supplierPaymentCashNoSessionLink;

  /// spec 082: record, cash method with a stale session
  ///
  /// In en, this message translates to:
  /// **'Your cash session {id} is from an earlier day. Close it to pay in cash.'**
  String supplierPaymentCashStale(String id);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Choose at least one contact or type an address.'**
  String get apiErrorEmailNoRecipients;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'You can send to at most {max} recipients.'**
  String apiErrorEmailTooManyRecipients(int max);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'One of the chosen contacts no longer belongs to this customer. Open the dialog again.'**
  String get apiErrorEmailContactNotOfParty;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'One of the chosen contacts no longer has an email address. Open the dialog again.'**
  String get apiErrorEmailContactNoAddress;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{receivable} other{receivables}}'**
  String apiResourceReceivable(int count);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderReceivable;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Accounts receivable'**
  String get receivablesMenuTitle;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Back to Accounts receivable'**
  String get receivablesBackToList;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Customer not found.'**
  String get receivableAccountNotFound;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'All facilities'**
  String get receivablesScopeAll;

  /// #565: what the receivables figures cover
  ///
  /// In en, this message translates to:
  /// **'Balances as of today for all facilities'**
  String get receivablesScopeTodayAll;

  /// #565: what the receivables figures cover
  ///
  /// In en, this message translates to:
  /// **'Balances as of today for facility {name}'**
  String receivablesScopeTodayFacility(String name);

  /// #565: what the receivables figures cover
  ///
  /// In en, this message translates to:
  /// **'Balances as of {date} for all facilities'**
  String receivablesScopeAsOfAll(String date);

  /// #565: what the receivables figures cover
  ///
  /// In en, this message translates to:
  /// **'Balances as of {date} for facility {name}'**
  String receivablesScopeAsOfFacility(String date, String name);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Utilization, available credit and the statement include every facility.'**
  String get receivablesScopeNoteScoped;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to that facility. Showing yours.'**
  String get receivablesFacilityRefused;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Your user has no facility assigned, so receivables can\'t be shown.'**
  String get receivablesNoFacility;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'There are no open receivables.'**
  String get receivablesEmpty;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'This customer has no open orders in your scope.'**
  String get receivablesNoOpenOrders;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'No payments to apply.'**
  String get receivablesNoPayments;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get receivablesFilterSort;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Highest owed'**
  String get receivablesSortOwed;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Highest overdue'**
  String get receivablesSortOverdue;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Oldest order'**
  String get receivablesSortOldest;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Overdue only'**
  String get receivablesFilterOverdueOnly;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get receivablesFilterCustomer;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get receivablesFilterAgent;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get receivablesFilterFacility;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get receivablesFilterEveryone;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get receivablesColCustomer;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get receivablesColOwed;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get receivablesColOverdue;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get receivablesColCurrent;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'1–30'**
  String get receivablesColBucket1;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'31–60'**
  String get receivablesColBucket2;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'61–90'**
  String get receivablesColBucket3;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'90+'**
  String get receivablesColBucket4;

  /// #446: the aging-bucket KPI card label
  ///
  /// In en, this message translates to:
  /// **'Overdue 1–30 days'**
  String get receivablesTileBucket1;

  /// #446: the aging-bucket KPI card label
  ///
  /// In en, this message translates to:
  /// **'Overdue 31–60 days'**
  String get receivablesTileBucket2;

  /// #446: the aging-bucket KPI card label
  ///
  /// In en, this message translates to:
  /// **'Overdue 61–90 days'**
  String get receivablesTileBucket3;

  /// #446: the aging-bucket KPI card label
  ///
  /// In en, this message translates to:
  /// **'Overdue 90+ days'**
  String get receivablesTileBucket4;

  /// #446: position in a paged KPI card (shown / screen-reader label)
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String kpiGroupPosition(int current, int total);

  /// #446: position in a paged KPI card (shown / screen-reader label)
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String kpiGroupPositionLabel(int current, int total);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get receivablesColNet;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get receivablesColUtilization;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get receivablesColAgent;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get receivablesNoLimit;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Over the limit'**
  String get receivablesOverLimit;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Available {amount}'**
  String receivablesAvailableTooltip(String amount);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get receivableCredit;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get receivableCreditLimit;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Credit days'**
  String get receivableCreditDays;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get receivableAvailable;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get receivableOldest;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get receivableMoreDetails;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Fewer details'**
  String get receivableLessDetails;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Open orders'**
  String get receivableOrdersTitle;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Payments to apply'**
  String get receivablePaymentsTitle;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get receivableColFolio;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get receivableColDate;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get receivableColDue;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get receivableColDays;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Fac.'**
  String get receivableColFacility;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get receivableColSalesperson;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get receivableColInvoices;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receivableColTotal;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get receivableColDeductions;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get receivableColApplied;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get receivableColBalance;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get receivableColPayment;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get receivableColMethod;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get receivableColCurrency;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get receivableColAmount;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'To apply'**
  String get receivableColUnapplied;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'{days} ({bucket})'**
  String receivableDaysCell(int days, String bucket);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Apply payment'**
  String get receivableApplyPayment;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Apply payment to {folio}'**
  String receivableApplyTitle(String folio);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Order balance {amount}'**
  String receivableApplyOrderBalance(String amount);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'#{id} · {date} · {method} · to apply {unapplied}'**
  String receivableApplyPaymentOption(
    String id,
    String date,
    String method,
    String unapplied,
  );

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get receivableApplyAmount;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'max {amount}'**
  String receivableApplyMax(String amount);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get receivableApplySubmit;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Payment applied'**
  String get receivableApplied;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'There\'s no payment in the order\'s currency with anything left to apply.'**
  String get receivableApplyNoPayments;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get receivableApplyAmountEmpty;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'The amount must be more than zero.'**
  String get receivableApplyAmountNotPositive;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Use at most two decimals.'**
  String get receivableApplyAmountDecimals;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'It can\'t exceed the order\'s balance ({balance}).'**
  String receivableApplyAmountAboveBalance(String balance);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'It can\'t exceed what is left of the payment ({unapplied}).'**
  String receivableApplyAmountAboveUnapplied(String unapplied);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get receivableStatement;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Statement · {name}'**
  String receivableStatementTitle(String name);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get receivableEmailAction;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Send statement'**
  String get statementEmailTitle;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'This customer has no contacts with an email address.'**
  String get statementEmailNoContacts;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'You can\'t see the customer\'s contacts; type the address.'**
  String get statementEmailContactsUnavailable;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Sent to {recipients} · {time}'**
  String statementEmailSent(String recipients, String time);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get emailRecipientsContacts;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Other recipients'**
  String get emailRecipientsTyped;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'type an address…'**
  String get emailRecipientsTypedHint;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get emailRecipientsAdd;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} recipients'**
  String emailRecipientsCount(int count, int max);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get emailRecipientsSend;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Choose at least one recipient.'**
  String get emailRecipientsNone;

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'At most {max} recipients.'**
  String emailRecipientsTooMany(int max);

  /// spec 083: accounts receivable
  ///
  /// In en, this message translates to:
  /// **'Not a valid address.'**
  String get emailRecipientsInvalid;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Accounts payable'**
  String get payablesMenuTitle;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed to suppliers.'**
  String get payablesEmpty;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Supplier balances start at go-live. There are none yet.'**
  String get payablesCutoffNotSet;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Balances since {date}.'**
  String payablesCutoffSince(String date);

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get payablesColSupplier;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get payablesColOrder;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get payablesColReceipts;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'No receipt'**
  String get payablesNoReceipt;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get payablesFilterSupplier;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Oldest order'**
  String get payablesSortOldest;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Open orders'**
  String get payableAccountOrdersTitle;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Payments with credit'**
  String get payableAccountPaymentsTitle;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'No payments with credit.'**
  String get payableAccountNoPayments;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'This supplier has no open orders.'**
  String get payableAccountNothingOpen;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Supplier not found.'**
  String get payableAccountNotFound;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Back to Accounts payable'**
  String get payableAccountBackToList;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'Order balance {amount}'**
  String payableApplyOrderBalance(String amount);

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'No payment has credit left to apply.'**
  String get payableApplyNoPayments;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'It can\'t exceed the order\'s balance ({balance}).'**
  String payableApplyAmountAboveBalance(String balance);

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'The supplier has no contacts with an email. Type an address.'**
  String get payableStatementEmailNoContacts;

  /// spec 084: accounts payable
  ///
  /// In en, this message translates to:
  /// **'The supplier\'s contacts aren\'t available. Type an address.'**
  String get payableStatementEmailContactsUnavailable;

  /// #428: global crash panel title
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get crashPanelTitle;

  /// #428: global crash panel message
  ///
  /// In en, this message translates to:
  /// **'This screen hit an unexpected error. Go to home to keep working.'**
  String get crashPanelMessage;

  /// #428: global crash panel action
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get crashPanelGoHome;

  /// #428: global crash panel action, web only
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get crashPanelReload;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalyticsGroup;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get analyticsDashboardTitle;

  /// Tooltip of the Tablero reload button (spec 085)
  ///
  /// In en, this message translates to:
  /// **'Refresh the figures'**
  String get analyticsReload;

  /// Tablero message for a branch-scoped user with no facility (spec 085)
  ///
  /// In en, this message translates to:
  /// **'Your user has no facility assigned, so the dashboard figures can\'t be shown.'**
  String get analyticsNoFacility;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get analyticsPeriodToday;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get analyticsPeriodThisWeek;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get analyticsPeriodThisMonth;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get analyticsPeriodLastMonth;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get analyticsPeriodThisYear;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get analyticsPeriodCustom;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get analyticsCompareWith;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get analyticsComparePrevious;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Same period last year'**
  String get analyticsCompareLastYear;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get analyticsBranch;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'All facilities'**
  String get analyticsAllBranches;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'{period} vs {comparison} · {branch} · As of {asOf}'**
  String analyticsScopeLine(
    String period,
    String comparison,
    String branch,
    String asOf,
  );

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'The end date is before the start date.'**
  String get analyticsPeriodEndBeforeStart;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'The period can\'t be longer than five years.'**
  String get analyticsPeriodTooLong;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get analyticsAlertsTitle;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'No alerts for this period.'**
  String get analyticsNoAlerts;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'No analytics data for this period.'**
  String get analyticsNoData;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Stock history starts on {date}.'**
  String analyticsNoDataStockHistory(String date);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load {section}.'**
  String analyticsSectionFailed(String section);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get analyticsFamilySales;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get analyticsFamilyPayments;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get analyticsFamilyInventory;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get analyticsFamilyReceivables;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Payables'**
  String get analyticsFamilyPayables;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal'**
  String get analyticsFamilyFiscal;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Net sales'**
  String get analyticsKpiNetSales;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get analyticsKpiMarginPct;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Cost coverage'**
  String get analyticsKpiCostCoverage;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get analyticsKpiOrders;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Average ticket'**
  String get analyticsKpiAverageTicket;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get analyticsKpiRefunds;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get analyticsKpiCollected;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Collected today'**
  String get analyticsKpiCollectedToday;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get analyticsKpiStockValue;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Overdue receivables'**
  String get analyticsKpiReceivableOverdue;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Days sales outstanding'**
  String get analyticsKpiDso;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Uninvoiced sales'**
  String get analyticsKpiUninvoicedSales;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sales over time'**
  String get analyticsSeriesSalesOverTime;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sales by facility'**
  String get analyticsSeriesSalesByFacility;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sales by label'**
  String get analyticsSeriesSalesByLabel;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sales by brand'**
  String get analyticsSeriesSalesByBrand;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get analyticsSeriesTopProducts;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Top customers'**
  String get analyticsSeriesTopCustomers;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Payment mix'**
  String get analyticsSeriesPaymentMix;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Orders by day and hour'**
  String get analyticsSeriesHeatmap;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Value by facility'**
  String get analyticsSeriesStockValueByFacility;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Overdue trend'**
  String get analyticsSeriesReceivableOverdueTrend;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Top debtors'**
  String get analyticsSeriesTopDebtors;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Collected vs. overdue'**
  String get analyticsSeriesCollectedVsDue;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Invoice coverage'**
  String get analyticsSeriesInvoiceCoverage;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Overdue credit orders'**
  String get analyticsAlertOverdueCreditOrders;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Lines below cost'**
  String get analyticsAlertLinesBelowCost;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Lines without cost'**
  String get analyticsAlertLinesWithoutCost;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Refunds in {branch}'**
  String analyticsAlertRefundRate(String branch);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get analyticsAlertStockOuts;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Below reorder point'**
  String get analyticsAlertBelowReorder;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Dead stock'**
  String get analyticsAlertDeadStock;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Stock without cost'**
  String get analyticsAlertUncostedStock;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Payables overdue'**
  String get analyticsAlertPayablesOverdue;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'{value} pts'**
  String analyticsChangePoints(String value);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String analyticsDays(String value);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get analyticsOthers;

  /// Analytics drill-down, what the count card counts
  ///
  /// In en, this message translates to:
  /// **'{noun, select, orders{Orders} lines{Lines} refunds{Refunds} products{Products} movements{Movements} payments{Payments} records{Records} other{Documents}}'**
  String analyticsDetailRows(String noun);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get analyticsDetailAmount;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get analyticsDetailBalance;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get analyticsDetailQuantity;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get analyticsDetailDiscount;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get analyticsDetailCost;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get analyticsDetailMargin;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get analyticsDetailKindOrders;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get analyticsDetailKindLines;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get analyticsDetailKindRefunds;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get analyticsDetailKindStock;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'{period} · {branch} · {vat}'**
  String analyticsDetailScope(String period, String branch, String vat);

  /// Analytics drill-down of overdue orders, a balance with no VAT treatment
  ///
  /// In en, this message translates to:
  /// **'As of {date} · {branch}'**
  String analyticsDetailAsOfBalance(String date, String branch);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Excl. VAT'**
  String get analyticsVatExcluded;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Incl. VAT'**
  String get analyticsVatIncluded;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'No documents for this period and filters.'**
  String get analyticsDetailEmpty;

  /// #530: an "as of" drill-down list (receivables, overdue) with no rows
  ///
  /// In en, this message translates to:
  /// **'No documents at this date with these filters.'**
  String get analyticsDetailEmptyAsOf;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get analyticsSortBy;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Date (newest)'**
  String get analyticsSortDateDesc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Date (oldest)'**
  String get analyticsSortDateAsc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Amount (highest)'**
  String get analyticsSortAmountDesc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Amount (lowest)'**
  String get analyticsSortAmountAsc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Document (desc.)'**
  String get analyticsSortDocumentDesc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Document (asc.)'**
  String get analyticsSortDocumentAsc;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get analyticsColStockOnHand;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Reorder point'**
  String get analyticsColStockReorderPoint;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get analyticsColStockSuggested;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Last movement'**
  String get analyticsColStockLastMovement;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get analyticsColStockValue;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get analyticsColFolio;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get analyticsColDate;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get analyticsColCustomer;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get analyticsColSalesperson;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get analyticsColProduct;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get analyticsColWarehouse;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'This detail was not found. The link is incomplete or not valid.'**
  String get analyticsDetailNotFound;

  /// spec 085: analytics drill-down
  ///
  /// In en, this message translates to:
  /// **'Back to the dashboard'**
  String get analyticsDetailBackToDashboard;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get analyticsExport;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Export “{title}”'**
  String analyticsExportTitle(String title);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get analyticsExportFormat;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'A PDF holds up to {max} rows; this list has {rows}. Use Excel or CSV.'**
  String analyticsExportPdfLimit(String rows, String max);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Preparing {format} file…'**
  String analyticsExportPreparing(String format);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'You can close this window; we\'ll let you know when it\'s ready.'**
  String get analyticsExportPreparingHint;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'File ready · {rows} rows'**
  String analyticsExportReady(String rows);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Available until {date}'**
  String analyticsExportAvailableUntil(String date);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be generated.'**
  String get analyticsExportFailed;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Export again'**
  String get analyticsExportAgain;

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'File ready: “{title}”'**
  String analyticsExportNoticeReady(String title);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t generate “{title}”'**
  String analyticsExportNoticeFailed(String title);

  /// spec 085: analytics
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get analyticsExportDownload;

  /// spec 085: analytics export, the SnackBar once the file is saved
  ///
  /// In en, this message translates to:
  /// **'File saved.'**
  String get analyticsExportSaved;

  /// spec 085: analytics export dialog, the list's row count and the drill-down's scope line
  ///
  /// In en, this message translates to:
  /// **'{count} {noun, select, orders{orders} lines{lines} refunds{refunds} products{products} movements{movements} payments{payments} records{records} other{documents}} · {scope}'**
  String analyticsExportSummary(String count, String noun, String scope);

  /// spec 086: analytics export dialog for an Explorar result, its row count and scope line
  ///
  /// In en, this message translates to:
  /// **'{count} rows · {scope}'**
  String analyticsExportQuerySummary(String count, String scope);

  /// spec 085: analytics export format chip
  ///
  /// In en, this message translates to:
  /// **'Excel (XLSX)'**
  String get analyticsExportFormatXlsx;

  /// spec 085: analytics export format chip
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get analyticsExportFormatPdf;

  /// spec 085: analytics export format chip
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get analyticsExportFormatCsv;

  /// mbe-api error code `analytics.period_invalid`
  ///
  /// In en, this message translates to:
  /// **'The period isn\'t valid: the end date must be after the start date and span at most {maxDays} days.'**
  String apiErrorAnalyticsPeriodInvalid(String maxDays);

  /// mbe-api error code `analytics.before_history`; history is pre-translated
  ///
  /// In en, this message translates to:
  /// **'There is no {history} history before {earliest}.'**
  String apiErrorAnalyticsBeforeHistory(String history, String earliest);

  /// mbe-api error code `analytics.pdf_too_large`
  ///
  /// In en, this message translates to:
  /// **'A PDF holds up to {maxRows} rows and this list has {rows}. Export to Excel or CSV.'**
  String apiErrorAnalyticsPdfTooLarge(String rows, String maxRows);

  /// mbe-api error code `analytics.export_not_ready`
  ///
  /// In en, this message translates to:
  /// **'The file isn\'t ready yet.'**
  String get apiErrorAnalyticsExportNotReady;

  /// mbe-api error code `analytics.export_expired`
  ///
  /// In en, this message translates to:
  /// **'The file expired on {expiryTime}. Export again.'**
  String apiErrorAnalyticsExportExpired(String expiryTime);

  /// mbe-api error code `analytics.export_source_invalid`
  ///
  /// In en, this message translates to:
  /// **'The export couldn\'t be prepared.'**
  String get apiErrorAnalyticsExportSourceInvalid;

  /// Record noun for the API resource name `analytics_export` (spec 085)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{export} other{exports}}'**
  String apiResourceAnalyticsExport(int count);

  /// Grammatical gender of the noun for `analytics_export` in Spanish: `feminine` or `masculine` (spec 085)
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderAnalyticsExport;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Gross sales'**
  String get analyticsMeasureGrossSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get analyticsMeasureDiscounts;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get analyticsMeasureRefunds;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Credit notes'**
  String get analyticsMeasureCreditNotes;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Net sales'**
  String get analyticsMeasureNetSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Net sales with cost'**
  String get analyticsMeasureCostedNetSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cost coverage'**
  String get analyticsMeasureCostCoverage;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cost of sales'**
  String get analyticsMeasureCostOfSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get analyticsMeasureGrossMargin;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Margin %'**
  String get analyticsMeasureMarginPct;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get analyticsMeasureUnitsSold;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Units refunded'**
  String get analyticsMeasureUnitsRefunded;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Net units'**
  String get analyticsMeasureUnits;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get analyticsMeasureOrders;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Average ticket'**
  String get analyticsMeasureAverageTicket;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get analyticsMeasureCollected;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Refunds paid out'**
  String get analyticsMeasureRefundsPaidOut;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Store credit issued'**
  String get analyticsMeasureStoreCreditIssued;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get analyticsMeasurePayments;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get analyticsMeasureOnHand;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get analyticsMeasureReserved;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get analyticsMeasureAvailable;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get analyticsMeasureInTransit;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get analyticsMeasureStockValue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Stock cost coverage'**
  String get analyticsMeasureStockCostCoverage;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Uncosted quantity'**
  String get analyticsMeasureUncostedQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Units in'**
  String get analyticsMeasureUnitsIn;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Units out'**
  String get analyticsMeasureUnitsOut;

  /// mbe-api#387: units in at current cost
  ///
  /// In en, this message translates to:
  /// **'Units in value'**
  String get analyticsMeasureUnitsInValue;

  /// mbe-api#387: units out at current cost
  ///
  /// In en, this message translates to:
  /// **'Units out value'**
  String get analyticsMeasureUnitsOutValue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Movement documents'**
  String get analyticsMeasureMovementDocuments;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales velocity'**
  String get analyticsMeasureSalesVelocity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Days of cover'**
  String get analyticsMeasureDaysOfCover;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Stock-out pairs'**
  String get analyticsMeasureStockOutPairs;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Pairs below reorder point'**
  String get analyticsMeasureBelowReorderPairs;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Suggested quantity'**
  String get analyticsMeasureSuggestedQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Dead stock quantity'**
  String get analyticsMeasureDeadStockQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Dead stock value'**
  String get analyticsMeasureDeadStockValue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Slow stock quantity'**
  String get analyticsMeasureSlowStockQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Slow stock value'**
  String get analyticsMeasureSlowStockValue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Turnover'**
  String get analyticsMeasureTurnover;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Days of inventory'**
  String get analyticsMeasureDaysOfInventory;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get analyticsMeasureReceivable;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Current receivable'**
  String get analyticsMeasureReceivableCurrent;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Overdue receivable'**
  String get analyticsMeasureReceivableOverdue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Open orders'**
  String get analyticsMeasureOpenOrders;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Credit sales'**
  String get analyticsMeasureCreditSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Collected on credit'**
  String get analyticsMeasureCollectedOnCredit;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Due in period'**
  String get analyticsMeasureDueInPeriod;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Due collected'**
  String get analyticsMeasureDueCollected;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Days sales outstanding (DSO)'**
  String get analyticsMeasureDso;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Collection effectiveness (CEI)'**
  String get analyticsMeasureCei;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get analyticsMeasureCreditLimit;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Credit utilization'**
  String get analyticsMeasureCreditUtilization;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get analyticsMeasurePayable;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Current payable'**
  String get analyticsMeasurePayableCurrent;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Overdue payable'**
  String get analyticsMeasurePayableOverdue;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Open purchase orders'**
  String get analyticsMeasureOpenPurchaseOrders;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get analyticsMeasureCommission;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commission base'**
  String get analyticsMeasureCommissionBase;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commission lines'**
  String get analyticsMeasureCommissionLines;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get analyticsMeasureInvoiced;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get analyticsMeasureInvoices;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Standalone invoiced'**
  String get analyticsMeasureStandaloneInvoiced;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Payment receipts'**
  String get analyticsMeasurePaymentReceipts;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Output VAT'**
  String get analyticsMeasureOutputVat;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Invoiced sales'**
  String get analyticsMeasureInvoicedSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Uninvoiced sales'**
  String get analyticsMeasureUninvoicedSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Invoice coverage'**
  String get analyticsMeasureInvoiceCoverage;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Invoicing lag'**
  String get analyticsMeasureInvoicingLag;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Fiscal documents'**
  String get analyticsMeasureFiscalDocuments;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Credited'**
  String get analyticsMeasureCredited;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get analyticsMeasurePurchases;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchased quantity'**
  String get analyticsMeasurePurchaseQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Received quantity'**
  String get analyticsMeasureReceivedQuantity;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get analyticsMeasurePurchaseOrders;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Average purchase price'**
  String get analyticsMeasureAveragePurchasePrice;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Average sale price'**
  String get analyticsMeasureAverageSalePrice;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchase-sale spread'**
  String get analyticsMeasurePurchaseSaleSpread;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchase-sale spread %'**
  String get analyticsMeasurePurchaseSaleSpreadPct;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get analyticsDimensionDate;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get analyticsDimensionWeekday;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get analyticsDimensionHour;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get analyticsDimensionFacility;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Point of sale'**
  String get analyticsDimensionPointOfSale;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get analyticsDimensionSalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cash session'**
  String get analyticsDimensionCashSession;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get analyticsDimensionCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Customer type'**
  String get analyticsDimensionCustomerType;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get analyticsDimensionProduct;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get analyticsDimensionBrand;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get analyticsDimensionModel;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get analyticsDimensionLabel;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get analyticsDimensionPaymentTerms;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get analyticsDimensionPaymentMethod;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get analyticsDimensionWarehouse;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Movement type'**
  String get analyticsDimensionMovementType;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get analyticsDimensionSupplier;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Aging bucket'**
  String get analyticsDimensionAgingBucket;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Due bucket'**
  String get analyticsDimensionDueBucket;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales agent'**
  String get analyticsDimensionSalesAgent;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commission participation'**
  String get analyticsDimensionCommissionParticipation;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commission status'**
  String get analyticsDimensionCommissionStatus;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get analyticsDimensionIssuer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Document status'**
  String get analyticsDimensionDocumentStatus;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get analyticsDimensionDocumentType;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get analyticsGrainDay;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get analyticsGrainWeek;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get analyticsGrainMonth;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get analyticsGrainQuarter;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get analyticsGrainYear;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get analyticsReportsTitle;

  /// Dashboard chart card action (mbe-ui#511)
  ///
  /// In en, this message translates to:
  /// **'Open in Explore'**
  String get analyticsOpenInExplore;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get analyticsExploreTitle;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get analyticsPeriodLabel;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get analyticsExploreComparison;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'No comparison'**
  String get analyticsExploreNoComparison;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Measures'**
  String get analyticsExploreMeasures;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Search measures'**
  String get analyticsExploreSearchMeasures;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Up to 12 measures'**
  String get analyticsExploreMaxMeasures;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get analyticsExploreGroupBy;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Up to 3 dimensions'**
  String get analyticsExploreMaxDimensions;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'\"{measure}\" can\'t be grouped by \"{dimension}\"'**
  String analyticsExploreDimensionDisabled(String measure, String dimension);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Date grouping'**
  String get analyticsExploreGrain;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get analyticsExploreFilters;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get analyticsExploreAddFilter;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get analyticsExploreSortBy;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get analyticsExploreSortDefault;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'{name} (ascending)'**
  String analyticsExploreSortAscending(String name);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'{name} (descending)'**
  String analyticsExploreSortDescending(String name);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get analyticsExploreShow;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get analyticsExploreTop;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'All rows'**
  String get analyticsExploreTopHint;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Group the rest into \"Others\"'**
  String get analyticsExploreOthers;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get analyticsExploreAmounts;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Inventory options'**
  String get analyticsExploreStockOptions;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Days for sales velocity'**
  String get analyticsExploreStockVelocityDays;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Days without movement'**
  String get analyticsExploreStockDeadDays;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Slow-moving cover days'**
  String get analyticsExploreStockSlowCoverDays;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Lead time days'**
  String get analyticsExploreStockLeadDays;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cover days'**
  String get analyticsExploreStockCoverDays;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get analyticsExploreStockDefault;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}; empty uses the default'**
  String analyticsExploreBoundsHint(int min, int max);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Enter a number between {min} and {max}.'**
  String analyticsExploreBoundsError(int min, int max);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cost and margin'**
  String get analyticsFamilyCost;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get analyticsFamilyCommissions;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get analyticsFamilyPurchases;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get analyticsExploreSummary;

  /// #562: the row limit in the definition window
  ///
  /// In en, this message translates to:
  /// **'First {count}'**
  String analyticsExploreDefinitionTop(int count);

  /// #562: the row limit in the definition window
  ///
  /// In en, this message translates to:
  /// **'First {count} + Others'**
  String analyticsExploreDefinitionTopOthers(int count);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'{measures} by {dimensions}'**
  String analyticsExploreSummaryBy(String measures, String dimensions);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get analyticsExploreApply;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get analyticsExploreClear;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Chart and table'**
  String get analyticsExploreViewChartTable;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Table only'**
  String get analyticsExploreViewTable;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get analyticsExploreViewHeatmap;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'No chart fits this combination.'**
  String get analyticsExploreNoChart;

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'The heatmap needs a single measure.'**
  String get analyticsExploreHeatmapOneMeasure;

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'Current period'**
  String get analyticsExploreBarCurrent;

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get analyticsExploreBarPrevious;

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'Same period last year'**
  String get analyticsExploreBarLastYear;

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'Showing the {shown} largest bars of {total}. The table has every row.'**
  String analyticsExploreBarsLargest(int shown, int total);

  /// Explorar's charts
  ///
  /// In en, this message translates to:
  /// **'Showing the first {shown} rows of {total}, in the table\'s order.'**
  String analyticsExploreBarsFirst(int shown, int total);

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get analyticsWeekdayMonday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get analyticsWeekdayTuesday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get analyticsWeekdayWednesday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get analyticsWeekdayThursday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get analyticsWeekdayFriday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get analyticsWeekdaySaturday;

  /// Explorar's Day of week values
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get analyticsWeekdaySunday;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Computed {date}'**
  String analyticsExploreScopeComputed(String date);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get analyticsExploreTotal;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'No value'**
  String get analyticsExploreNoValue;

  /// Explorar's table: a column's full name, e.g. Ventas netas · comparación
  ///
  /// In en, this message translates to:
  /// **'{measure} · {part}'**
  String analyticsExploreColumnPart(String measure, String part);

  /// Explorar's table: which of a measure's figures a column is; second line of its heading (#521)
  ///
  /// In en, this message translates to:
  /// **'% of total'**
  String get analyticsExploreColumnShare;

  /// Explorar's table: which of a measure's figures a column is; second line of its heading (#521)
  ///
  /// In en, this message translates to:
  /// **'comparison'**
  String get analyticsExploreColumnComparison;

  /// Explorar's table: which of a measure's figures a column is; second line of its heading (#521)
  ///
  /// In en, this message translates to:
  /// **'change'**
  String get analyticsExploreColumnChange;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Removed from the definition what you can\'t see or no longer exists: {items}.'**
  String analyticsExploreNoteDropped(String items);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'The period was adjusted to the allowed range.'**
  String get analyticsExploreNoteClamped;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'One document counts in several rows, so the rows can add up to more than the total.'**
  String get analyticsExploreNoteOverlap;

  /// Drill-down note (mbe-ui#543)
  ///
  /// In en, this message translates to:
  /// **'Cost and margin cover {coverage} of the amount: the rest has no recorded cost.'**
  String analyticsDetailCostCoverage(String coverage);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Cost coverage: {coverage}.'**
  String analyticsExploreNoteCoverage(String coverage);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'View lines without cost'**
  String get analyticsExploreNoteCoverageLink;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Commissions are calculated by month; the monthly answer is shown.'**
  String get analyticsExploreNoteGrain;

  /// spec 086: Explorar and Reportes, an item of the dropped note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measure} other{{count} measures}}'**
  String analyticsExploreDroppedMeasures(int count);

  /// spec 086: Explorar and Reportes, an item of the dropped note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 grouping} other{{count} groupings}}'**
  String analyticsExploreDroppedDimensions(int count);

  /// Explorar, an item of the dropped note
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 filter} other{{count} filters}}'**
  String analyticsExploreDroppedFilters(int count);

  /// Explorar's scope line: the VAT treatment and the only measures it changes
  ///
  /// In en, this message translates to:
  /// **'{vat} ({measures})'**
  String analyticsExploreScopeVatOf(String vat, String measures);

  /// spec 086: Explorar and Reportes, the comparison period in the scope line
  ///
  /// In en, this message translates to:
  /// **'vs {period}'**
  String analyticsExploreScopeComparison(String period);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Choose at least one measure'**
  String get analyticsExploreEmptyDefinition;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'This report needs {choice}'**
  String analyticsExploreNeedsChoice(String choice);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'a customer'**
  String get analyticsExploreNeedCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'a salesperson'**
  String get analyticsExploreNeedSalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'No data in the period'**
  String get analyticsExploreEmptyResult;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'You have no measures available'**
  String get analyticsExploreNoMeasures;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get analyticsExploreRetry;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Export…'**
  String get analyticsExploreExport;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get analyticsReportsGroupSales;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by product'**
  String get analyticsReportsGroupProducts;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Profit and best sellers'**
  String get analyticsReportsGroupProfit;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Search reports'**
  String get analyticsReportsSearchHint;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'No report matches \"{query}\"'**
  String analyticsReportsNoMatch(String query);

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'You have no reports available'**
  String get analyticsReportsNone;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales summary by day'**
  String get analyticsReportSalesByDay;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales summary by month'**
  String get analyticsReportSalesByMonth;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by customer'**
  String get analyticsReportSalesByCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by salesperson'**
  String get analyticsReportSalesBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales and refunds by salesperson'**
  String get analyticsReportSalesRefundsBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Orders of a customer or salesperson'**
  String get analyticsReportOrdersOfCustomerOrSalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Lines sold'**
  String get analyticsReportLinesSold;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by product'**
  String get analyticsReportSalesByProduct;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by brand'**
  String get analyticsReportSalesByBrand;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by model'**
  String get analyticsReportSalesByModel;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Sales by label'**
  String get analyticsReportSalesByLabel;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Products by salesperson'**
  String get analyticsReportProductsBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Labels by salesperson'**
  String get analyticsReportLabelsBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Brands by salesperson'**
  String get analyticsReportBrandsBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Models by salesperson'**
  String get analyticsReportModelsBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Units sold, refunded and net'**
  String get analyticsReportUnitsSoldRefundedNet;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Profit by customer'**
  String get analyticsReportProfitByCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Profit by salesperson'**
  String get analyticsReportProfitBySalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Profit by product'**
  String get analyticsReportProfitByProduct;

  /// Reportes: sorted by profit, lowest first
  ///
  /// In en, this message translates to:
  /// **'Customers with the lowest profit'**
  String get analyticsReportLowestProfitCustomers;

  /// Reportes: sorted by profit, lowest first
  ///
  /// In en, this message translates to:
  /// **'Products with the lowest profit'**
  String get analyticsReportLowestProfitProducts;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Best sellers of a customer'**
  String get analyticsReportBestSellersOfCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Best sellers of a salesperson'**
  String get analyticsReportBestSellersOfSalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Orders of a customer or salesperson'**
  String get analyticsReportsChoiceTitle;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get analyticsReportsChoiceCustomer;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get analyticsReportsChoiceSalesperson;

  /// spec 086: Explorar and Reportes
  ///
  /// In en, this message translates to:
  /// **'View orders'**
  String get analyticsReportsChoiceConfirm;

  /// mbe-api error code
  ///
  /// In en, this message translates to:
  /// **'You can group by at most {max} dimensions.'**
  String apiErrorAnalyticsTooManyDimensions(String max, String given);

  /// mbe-api error code
  ///
  /// In en, this message translates to:
  /// **'\"{measure}\" can\'t be grouped or filtered by \"{dimension}\".'**
  String apiErrorAnalyticsDimensionNotApplicable(
    String measure,
    String dimension,
  );

  /// mbe-api error code
  ///
  /// In en, this message translates to:
  /// **'Can\'t sort by \"{sort}\".'**
  String apiErrorAnalyticsSortInvalid(String sort);

  /// mbe-api error code
  ///
  /// In en, this message translates to:
  /// **'This measure needs a period from the 1st to a month end or today.'**
  String get apiErrorAnalyticsPeriodNotMonthEnd;

  /// mbe-api error code
  ///
  /// In en, this message translates to:
  /// **'The inventory options aren\'t valid.'**
  String get apiErrorAnalyticsStockOptionsInvalid;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get inventoryStockColumnCoverage;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'All warehouses'**
  String get inventoryStockWarehouseAll;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get inventoryStockFilterAsOf;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get inventoryStockFilterProduct;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryStockViewAll;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'To restock'**
  String get inventoryStockViewReorder;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get inventoryStockViewStockOut;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'No movement'**
  String get inventoryStockViewDead;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get inventoryStockViewSlow;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get inventoryStockViewUncosted;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'{label} {count}'**
  String inventoryStockViewWithCount(String label, String count);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Value at cost'**
  String get inventoryStockKpiValue;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get inventoryStockKpiUncosted;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'{n} products'**
  String inventoryStockKpiUncostedCount(String n);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Turnover (annual)'**
  String get inventoryStockKpiTurnover;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'As of {date} · values at current cost'**
  String inventoryStockScope(String date);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Total · {n} products'**
  String inventoryStockTotalRow(String n);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'{n} to order'**
  String inventoryStockToReorder(String n);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String inventoryStockCoverDays(String n);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get inventoryStockCoverStockOut;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'{n} days · slow'**
  String inventoryStockCoverSlow(String n);

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'No cost'**
  String get inventoryStockNoCost;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'There are no products in this view.'**
  String get inventoryStockViewEmpty;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Parameters (velocity, cover, delivery)…'**
  String get inventoryStockParameters;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Current unit cost'**
  String get inventoryKardexSummaryUnitCost;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Balance value'**
  String get inventoryKardexColumnBalanceValue;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get analyticsReportsGroupInventory;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Valued stock'**
  String get analyticsReportStockValued;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'To restock'**
  String get analyticsReportStockReorder;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get analyticsReportStockOut;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'No movement'**
  String get analyticsReportStockDead;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Slow movers'**
  String get analyticsReportStockSlow;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Inventory turnover'**
  String get analyticsReportInventoryTurnover;

  /// spec 087: stock and kardex analytics
  ///
  /// In en, this message translates to:
  /// **'Movements summary'**
  String get analyticsReportMovementsSummary;

  /// spec 087: what a screen reader says for a kardex row's document number
  ///
  /// In en, this message translates to:
  /// **'{type} {number}'**
  String inventoryKardexDocumentRef(String type, String number);

  /// spec 087: the drill-down title of an Explorar movements cell
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get analyticsDetailKindMovements;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Collection period'**
  String get receivablesCollectionPeriod;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Last month ({mes})'**
  String receivablesCollectionLastMonth(String mes);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'This month (to {fecha})'**
  String receivablesCollectionThisMonth(String fecha);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Last {n} months'**
  String receivablesCollectionLastN(int n);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'DSO · {periodo}'**
  String receivablesKpiDso(String periodo);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'CEI · {periodo}'**
  String receivablesKpiCei(String periodo);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due in the period'**
  String get receivablesKpiDue;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Collected of what was due'**
  String get receivablesKpiDueCollected;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Credit sales'**
  String get receivablesKpiCreditSales;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String receivablesKpiDays(int n);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{n} days vs previous period'**
  String receivablesKpiDaysChange(String n);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{n} pts vs previous period'**
  String receivablesKpiPointsChange(String n);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'No credit sales in the period'**
  String get receivablesKpiDsoNull;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Could not load. Tap to retry.'**
  String get receivablesKpiRetry;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{desde} – {hasta}. Average days a credit sale takes to be collected.'**
  String receivablesKpiDsoTooltip(String desde, String hasta);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{desde} – {hasta}. Share collected of what could be collected in the period: the opening balance plus credit sales, less what is not due yet.'**
  String receivablesKpiCeiTooltip(String desde, String hasta);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get receivablesBalance;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'1–30 days'**
  String get receivablesRange30;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'31–60 days'**
  String get receivablesRange60;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'61–90 days'**
  String get receivablesRange90;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Over 90 days'**
  String get receivablesRangeOver90;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due in 1–7 days'**
  String get receivablesDue7;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due in 8–30 days'**
  String get receivablesDue30;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due in 31–60 days'**
  String get receivablesDue60;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due in over 60 days'**
  String get receivablesDueOver60;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'No agent'**
  String get analyticsNoAgent;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Open receivables at {fecha}'**
  String receivablesDetailTitle(String fecha);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get receivablesDetailColDueDate;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Days overdue'**
  String get receivablesDetailColDaysOverdue;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get receivablesDetailColRange;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Customer 360'**
  String get customer360Title;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'View analysis'**
  String get customer360ViewAnalytics;

  /// Cliente 360: an amount's change
  ///
  /// In en, this message translates to:
  /// **'{amount} vs previous period'**
  String customer360AmountChange(String amount);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'View customer\'s receivables'**
  String get customer360OpenAccount;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{codigo} · Credit {n} days'**
  String customer360Subline(String codigo, int n);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'{desde} – {hasta}'**
  String customer360ScopeLine(String desde, String hasta);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get customer360KpiCollected;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get customer360KpiMargin;

  /// Cliente 360: the share of the net sales the margin covers, shown below 100 % (#577)
  ///
  /// In en, this message translates to:
  /// **'On {coverage} of sales'**
  String customer360MarginCoverage(String coverage);

  /// Cliente 360: why the margin covers only part of the sales (#577)
  ///
  /// In en, this message translates to:
  /// **'Only counts sales with a recorded cost.'**
  String get customer360MarginCoverageTooltip;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Last purchase'**
  String get customer360KpiLastPurchase;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Orders per month'**
  String get customer360KpiOrdersPerMonth;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get customer360NoPurchases;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'No purchases in the period'**
  String get customer360TopEmpty;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Balance aging (today)'**
  String get customer360Aging;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Most purchased products'**
  String get customer360TopProducts;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get customer360Credit;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Balance as of today'**
  String get customer360BalanceToday;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Limit and use across the whole company'**
  String get customer360CompanyWide;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Customer not found'**
  String get customer360NotFound;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get customer360PeriodLast12;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Customers and collections'**
  String get analyticsReportsGroupCobranza;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Receivables by aging'**
  String get analyticsReportReceivablesAging;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Collection performance'**
  String get analyticsReportCollectionPerformance;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Receivables at month end'**
  String get analyticsReportReceivablesMonthEnd;

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'Credit sales and collections by month'**
  String get analyticsReportCreditCollectionByMonth;

  /// mbe-api#414: receivable month-ends never recorded
  ///
  /// In en, this message translates to:
  /// **'No balances were recorded at the close of {dates}. What depends on them is empty because data is missing, not because nothing is owed.'**
  String analyticsHistoryMissing(String dates);

  /// spec 088: receivables analytics and Cliente 360
  ///
  /// In en, this message translates to:
  /// **'2025 closings may understate the balance'**
  String get analyticsExploreReceivables2025Note;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Summary by'**
  String get paymentsSummaryBy;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentsSummaryByMethod;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get paymentsSummaryByFacility;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Refunds paid out'**
  String get paymentsKpiRefundsPaidOut;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'{count} payments'**
  String paymentsSummaryRowCount(String count);

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get paymentsSummaryOthers;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'No value'**
  String get paymentsSummaryNoValue;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Choose a period to see the summary'**
  String get paymentsSummaryNeedsPeriod;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Counts the money received, as the cash cut does.'**
  String get paymentsSummaryCaption;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Not applied: {filters}.'**
  String paymentsSummaryNotApplied(String filters);

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get paymentsSummaryFilterVerified;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'search'**
  String get paymentsSummaryFilterSearch;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Your facility only.'**
  String get paymentsSummaryBranchOnly;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Could not load the summary.'**
  String get paymentsSummaryFailed;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get analyticsDetailKindPayments;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payments collected'**
  String get analyticsDetailKindPaymentsCollected;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Refunds paid out'**
  String get analyticsDetailKindRefundsPaidOut;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Store credit issued'**
  String get analyticsDetailKindStoreCredit;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'CSV downloads'**
  String get analyticsDownloadsMenu;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Complete data for accounting or BI.'**
  String get analyticsDownloadsSubtitle;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get analyticsDownloadsPeriod;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get analyticsDownloadsSales;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get analyticsDownloadsPayments;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get analyticsDownloadsPurchases;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Sales lines: order, date, facility, customer, salesperson, product, quantity and amount.'**
  String get analyticsDownloadsSalesHint;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Customer payments: number, date, facility, customer, salesperson, payment method and amount.'**
  String get analyticsDownloadsPaymentsHint;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Purchase order lines: date, facility, warehouse, product, quantity and amount.'**
  String get analyticsDownloadsPurchasesHint;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Download CSV'**
  String get analyticsDownloadsButton;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Being prepared; it will appear under Recent exports.'**
  String get analyticsDownloadsPreparing;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Up to {rows} rows downloads at once. Larger: prepared in the background (24 hours, only for you).'**
  String analyticsDownloadsNote(String rows);

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Recent exports'**
  String get analyticsDownloadsRecent;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get analyticsDownloadsColFile;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get analyticsDownloadsColRows;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get analyticsDownloadsColStatus;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Available until'**
  String get analyticsDownloadsColUntil;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get analyticsExportStatusPreparing;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get analyticsExportStatusReady;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get analyticsExportStatusExpired;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get analyticsExportStatusFailed;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get analyticsDownloadsRepeat;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Kept for 24 hours, only for you. Showing this session\'s exports.'**
  String get analyticsDownloadsRecentCaption;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'No exports in this session yet.'**
  String get analyticsDownloadsRecentEmpty;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to any file.'**
  String get analyticsDownloadsNoFiles;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get analyticsReportsGroupPayments;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get analyticsReportsGroupDownloads;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get analyticsReportPaymentsReceived;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Summary by payment method and facility'**
  String get analyticsReportPaymentsSummary;

  /// spec 089: payments analytics and CSV downloads
  ///
  /// In en, this message translates to:
  /// **'Sales, payments and purchases as CSV'**
  String get analyticsReportCsvDownloads;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get commissionProvisional;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get commissionGroupBy;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get commissionColumnBase;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get commissionColumnItems;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Only agents of your facility.'**
  String get commissionBranchOnly;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get commissionSeriesTitle;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Light = provisional.'**
  String get commissionSeriesLegend;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'No lines'**
  String get commissionSeriesNoLines;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Open in Explore'**
  String get commissionSeriesOpenExplore;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String commissionExportScope(String start, String end);

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'My commissions'**
  String get navMyCommissions;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'My commissions'**
  String get myCommissionsTitle;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commission lines'**
  String get analyticsDetailKindCommissionLines;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get analyticsDetailCommissionAgent;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get analyticsDownloadsCommissions;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commission lines of the period: order, product, label, participation, base and commission.'**
  String get analyticsDownloadsCommissionsHint;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commissions'**
  String get analyticsReportsGroupCommissions;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Month commissions by agent'**
  String get analyticsReportCommissionsByAgent;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commissions by label'**
  String get analyticsReportCommissionsByLabel;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commissions by participation'**
  String get analyticsReportCommissionsByParticipation;

  /// spec 090: commissions analytics
  ///
  /// In en, this message translates to:
  /// **'Commissions of the last 6 months'**
  String get analyticsReportCommissionsLastSix;

  /// mbe-api#387: kardex values
  ///
  /// In en, this message translates to:
  /// **'Opening value'**
  String get inventoryKardexSummaryOpeningValue;

  /// mbe-api#387: kardex values
  ///
  /// In en, this message translates to:
  /// **'Closing value'**
  String get inventoryKardexSummaryClosingValue;

  /// mbe-api#387: kardex values
  ///
  /// In en, this message translates to:
  /// **'Movement value'**
  String get inventoryKardexColumnMovementValue;

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Balance aging'**
  String get customer360AgingPast;

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Balance at {date}'**
  String customer360BalanceAt(String date);

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Days between orders'**
  String get customer360KpiDaysBetweenOrders;

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Balance across the company'**
  String get customer360OwedCompany;

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Balance across the company {amount}'**
  String receivablesOwedCompanyTooltip(String amount);

  /// mbe-api#388: Cliente 360 and receivables
  ///
  /// In en, this message translates to:
  /// **'Balance as of'**
  String get receivablesFilterAsOf;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal and suppliers'**
  String get fiscalSuppliersTitle;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Invoicing'**
  String get fiscalInvoicingTitle;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Purchases by supplier'**
  String get fiscalPurchasesTitle;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String fiscalScopeLine(String start, String end);

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Your facility only'**
  String get fiscalBranchOnly;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get fiscalFilterBranch;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fiscalFilterIssuer;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'All issuers'**
  String get fiscalFilterAllIssuers;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Average lag'**
  String get fiscalKpiLag;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String fiscalDays(String value);

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Uninvoiced sales, coverage and lag cover every issuer; they are not split by issuer.'**
  String get fiscalIssuerCaption;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fiscalTypeColumn;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Stamped'**
  String get fiscalStatusStamped;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get fiscalStatusCancelled;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get fiscalStatusPending;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fiscalTotalColumn;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get fiscalTypeInvoice;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get fiscalTypeCreditNote;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get fiscalTypePaymentReceipt;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get fiscalGroupMonth;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get fiscalColPurchases;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get fiscalColOrders;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get fiscalColOrdered;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get fiscalColReceived;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Avg. purchase price'**
  String get fiscalColAvgPurchase;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Avg. sale price'**
  String get fiscalColAvgSale;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get fiscalColSpread;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fiscalPurchasesTotal;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Prices before tax. Zero-price lines do not count in the average price.'**
  String get fiscalPurchasesNote;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'No purchases in the period'**
  String get fiscalPurchasesEmpty;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get fiscalFilterProduct;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get fiscalFilterSupplier;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Could not load invoicing.'**
  String get fiscalErrorInvoicing;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Could not load purchases.'**
  String get fiscalErrorPurchases;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get analyticsDownloadsInvoices;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal documents: folio, date, issuer, type, status, UUID, customer, subtotal, VAT and total.'**
  String get analyticsDownloadsInvoicesHint;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal documents'**
  String get analyticsDetailKindInvoices;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Uninvoiced sales'**
  String get analyticsDetailKindUninvoicedLines;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Purchase lines'**
  String get analyticsDetailKindPurchases;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get analyticsColVat;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get analyticsColSold;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get analyticsColInvoicedQuantity;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get analyticsColDaysToInvoice;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get analyticsColUnitPrice;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Previous price'**
  String get analyticsColPreviousPrice;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get analyticsColPriceChange;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Stamped'**
  String get fiscalRowStamped;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get fiscalRowCancelled;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get fiscalRowPending;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Open in Explore'**
  String get fiscalOpenExplore;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal and suppliers'**
  String get analyticsReportsGroupFiscal;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Products by supplier'**
  String get analyticsReportProductsBySupplier;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'a supplier'**
  String get analyticsExploreNeedSupplier;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'View products'**
  String get fiscalViewProducts;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Invoicing for the month'**
  String get analyticsReportFiscalMonth;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Fiscal documents'**
  String get analyticsReportFiscalDocuments;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Uninvoiced sales'**
  String get analyticsReportUninvoicedSales;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Purchases by supplier'**
  String get analyticsReportPurchasesBySupplier;

  /// spec 091: fiscal and supplier analytics
  ///
  /// In en, this message translates to:
  /// **'Purchase price history'**
  String get analyticsReportPurchasePriceHistory;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Saved views'**
  String get savedViewsTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Scheduled sends'**
  String get schedulesTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Save view'**
  String get savedViewSaveButton;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Edit view'**
  String get savedViewEditTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get savedViewCopyTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String savedViewCopyName(String name);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'You already have a view with that name'**
  String get savedViewNameTaken;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get savedViewPeriodLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get savedViewDaysLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to {max} days.'**
  String savedViewDaysInvalid(String max);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get savedViewRangeLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Choose the dates.'**
  String get savedViewRangeRequired;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get savedViewShareLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Search for a user'**
  String get savedViewShareHint;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'View saved'**
  String get savedViewSaved;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'View updated'**
  String get savedViewUpdated;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'View deleted'**
  String get savedViewDeleted;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get savedViewSeeAction;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get savedViewPeriodYesterday;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get savedViewPeriodThisQuarter;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get savedViewPeriodLastWeek;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get savedViewPeriodLastQuarter;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get savedViewPeriodLastYear;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Last N days'**
  String get savedViewPeriodLastNDays;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String savedViewPeriodLastNDaysValue(String days);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Fixed dates'**
  String get savedViewPeriodFixed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String savedViewPeriodFixedValue(String start, String end);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get savedViewKindReport;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get savedViewKindDashboard;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get savedViewKindDetail;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get savedViewKindCustomer;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get savedViewsColumnPeriod;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get savedViewsColumnOwner;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get savedViewsOwnerMe;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get savedViewsSharedChip;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get savedViewsOwnerFacet;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get savedViewsOwnerAll;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get savedViewsOwnerMine;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get savedViewsOwnerShared;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'You have no saved views yet. Use Save view in Explore, the Dashboard, the detail or Customer 360.'**
  String get savedViewsEmpty;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'No view matches the filter.'**
  String get savedViewsFilteredEmpty;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Schedule a send'**
  String get savedViewActionSchedule;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get savedViewActionCopy;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Delete view'**
  String get savedViewDeleteTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? Its scheduled sends will be deleted too.'**
  String savedViewDeleteBody(String name);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? {count, plural, one{Its scheduled send} other{Its {count} scheduled sends}} will be deleted too.'**
  String savedViewDeleteBodyCount(String name, int count);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Opening “{name}”…'**
  String savedViewOpening(String name);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Opening view…'**
  String get savedViewOpeningGeneric;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Back to Saved views'**
  String get savedViewBackToList;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The view no longer exists'**
  String get savedViewGone;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get schedulesColumnView;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get schedulesColumnWhen;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get schedulesColumnFormat;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get schedulesColumnRecipients;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Next send'**
  String get schedulesColumnNextRun;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'To share it, save it first, then edit it in Saved views.'**
  String get savedViewShareLater;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'Only users with access to this view\'s data are listed.'**
  String get savedViewUsersHint;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'Users could not be searched.'**
  String get savedViewUserSearchFailed;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'This view no longer opens: its period is not valid.'**
  String get savedViewProblemPeriod;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'This view no longer opens: it uses data that changed or no longer exists.'**
  String get savedViewProblemDefinition;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'Last send'**
  String get schedulesColumnLastSend;

  /// mbe-api#400: saved views and schedules
  ///
  /// In en, this message translates to:
  /// **'No recipients: only the owner ({owner}) receives it.'**
  String schedulesRecipientsOwner(String owner);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get schedulesColumnActive;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Daily · {time}'**
  String schedulesWhenDaily(String time);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{days} · {time}'**
  String schedulesWhenWeekly(String days, String time);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Monthly · day {day} · {time}'**
  String schedulesWhenMonthly(String day, String time);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{front} and {last}'**
  String schedulesListAnd(String front, String last);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get schedulesWeekdayMon;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get schedulesWeekdayTue;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get schedulesWeekdayWed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get schedulesWeekdayThu;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get schedulesWeekdayFri;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get schedulesWeekdaySat;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get schedulesWeekdaySun;

  /// spec 092: one schedule's state
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scheduleStateOn;

  /// spec 092: one schedule's state
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get scheduleStateOff;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get schedulesActiveFacet;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get schedulesActiveAll;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get schedulesActiveOn;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get schedulesActiveOff;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'There are no scheduled sends yet. Schedule one from Saved views.'**
  String get schedulesEmpty;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'No send matches the filter.'**
  String get schedulesFilteredEmpty;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Schedule a send'**
  String get scheduleCreateTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Edit send'**
  String get scheduleEditTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get scheduleCadenceLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get scheduleCadenceDaily;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get scheduleCadenceWeekly;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get scheduleCadenceMonthly;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get scheduleWeekdaysLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get scheduleWeekdayRequired;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get scheduleMonthDayLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Choose a day from 1 to 31.'**
  String get scheduleMonthDayInvalid;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'If the month is shorter, it is sent on the last day'**
  String get scheduleMonthDayCaption;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get scheduleTimeLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get scheduleFormatLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get scheduleSubjectLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Enter a subject.'**
  String get scheduleSubjectRequired;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get scheduleRecipientsLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Without recipients, only you receive it.'**
  String get scheduleRecipientsNone;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scheduleEnabledLabel;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Send scheduled'**
  String get scheduleCreated;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Send updated'**
  String get scheduleUpdated;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Send deleted'**
  String get scheduleDeleted;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The scheduled send no longer exists'**
  String get scheduleGone;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Delete send'**
  String get scheduleDeleteTitle;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Delete the send of “{view}”? Its history is deleted too.'**
  String scheduleDeleteBody(String view);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scheduleHistoryColumnDate;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get scheduleHistoryColumnOutcome;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Sent to'**
  String get scheduleHistoryColumnSentTo;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get scheduleHistoryColumnDropped;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get scheduleHistoryColumnSize;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get scheduleHistoryColumnRows;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get scheduleHistoryColumnReason;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get scheduleOutcomeSent;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get scheduleOutcomeFailed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get scheduleOutcomeSkipped;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get scheduleOutcomeRunning;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'This send has not run yet'**
  String get scheduleHistoryEmpty;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'There were no recipients.'**
  String get scheduleReasonNoRecipients;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'Too many recipients.'**
  String get scheduleReasonTooManyRecipients;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The send failed.'**
  String get scheduleReasonUnknown;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String fileSizeKb(String value);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String fileSizeMb(String value);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The view is no longer valid: {field}.'**
  String apiErrorAnalyticsViewInvalid(String field);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'its definition'**
  String get analyticsViewFieldGeneric;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'measures'**
  String get analyticsViewFieldMeasures;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'dimensions'**
  String get analyticsViewFieldDimensions;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'filters'**
  String get analyticsViewFieldFilters;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'comparison'**
  String get analyticsViewFieldComparison;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'customer'**
  String get analyticsViewFieldCustomer;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'kind'**
  String get analyticsViewFieldKind;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{user} has no access to {family}.'**
  String apiErrorAnalyticsRecipientIneligible(String user, String family);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The file is over the limit for sending by email.'**
  String get apiErrorAnalyticsAttachmentTooLarge;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{view} other{views}}'**
  String apiResourceAnalyticsView(int count);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get apiResourceGenderAnalyticsView;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{scheduled send} other{scheduled sends}}'**
  String apiResourceAnalyticsSchedule(int count);

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get apiResourceGenderAnalyticsSchedule;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The view could not be saved.'**
  String get savedViewSaveFailed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The view could not be deleted.'**
  String get savedViewDeleteFailed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The send could not be saved.'**
  String get scheduleSaveFailed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The send could not be deleted.'**
  String get scheduleDeleteFailed;

  /// spec 092: saved views and scheduled sends
  ///
  /// In en, this message translates to:
  /// **'The view could not be opened.'**
  String get savedViewOpenFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
