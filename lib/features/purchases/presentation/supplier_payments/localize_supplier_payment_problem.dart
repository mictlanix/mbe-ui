import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The error to show in a supplier-payment dialog (spec 082 contracts/
/// error-messages.md, "Contextual override").
///
/// `purchase_order.not_confirmed` is already mapped by spec 080 to a message
/// about printing or sending an order ("Solo se puede imprimir o enviar una
/// orden confirmada."), which is wrong when a payment is refused. In this
/// context it becomes the payment wording. Every other error is returned
/// unchanged, so it renders through the shared catalog; 080's text stays as
/// it is.
AppError localizeSupplierPaymentProblem(AppError error, AppLocalizations l10n) {
  if (error.problem?.code != api.ErrorCode.purchaseOrderPeriodNotConfirmed) {
    return error;
  }
  return AppError.validation([
    FieldError(
      loc: const [],
      msg: l10n.apiErrorSupplierPaymentOrderNotConfirmed,
      type: 'error',
    ),
  ]);
}
