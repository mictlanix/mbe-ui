/// Routes of the supplier payments screens (spec 082 contracts/ui-contract.md).
///
/// Kept apart from the router so the catalog's supplier record can link to the
/// list without importing a screen.
const supplierPaymentsPath = '/purchases/supplier-payments';

/// One payment's detail.
String supplierPaymentPath(int id) => '$supplierPaymentsPath/$id';
