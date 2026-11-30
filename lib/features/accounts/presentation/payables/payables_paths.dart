/// Routes of the accounts payable screens (spec 084
/// contracts/ui-contract.md).
///
/// Kept apart from the router so any screen can link to them without
/// importing another screen.
const payablesPath = '/purchases/payables';

/// One supplier's account.
String payableAccountPath(int supplierId) => '$payablesPath/$supplierId';
