/// Which side of the books a shared accounts screen is showing (spec 084
/// research R1): the customer side (receivables, spec 083) or the supplier
/// side (payables). It only chooses wording, such as "pedido" or "orden":
/// the rules are the same.
enum AccountSide { customer, supplier }
