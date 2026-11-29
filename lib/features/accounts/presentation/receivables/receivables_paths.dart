/// Routes of the accounts receivable screens (spec 083
/// contracts/ui-contract.md).
///
/// Kept apart from the router so any screen can link to them without
/// importing another screen.
const receivablesPath = '/sales/receivables';

/// One customer's account.
String receivableAccountPath(int customerId) => '$receivablesPath/$customerId';
