import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart';

part 'quote_email.freezed.dart';

/// What mbe-api confirms after emailing a quote (spec 053 data-model.md),
/// mapped from `QuoteEmailResponse`. [recipients] are as the server
/// normalised them (trimmed, deduplicated); [sentAt] is the Mexico City wall
/// time the send was recorded, not displayed in this spec.
@freezed
abstract class QuoteEmailReceipt with _$QuoteEmailReceipt {
  const factory QuoteEmailReceipt({
    required List<String> recipients,
    required DateTime sentAt,
  }) = _QuoteEmailReceipt;

  factory QuoteEmailReceipt.fromResponse(QuoteEmailResponse r) =>
      QuoteEmailReceipt(recipients: r.recipients.toList(), sentAt: r.sentAt);
}
