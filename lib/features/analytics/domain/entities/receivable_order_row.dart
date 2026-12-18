import 'package:flutter/foundation.dart';

import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

/// One open credit order of the `receivables` drill-down (spec 088
/// data-model "ReceivableOrderRow"). [balance] is the server's decimal
/// string; [dueDate], [daysPastDue] and the ranges come from the item's
/// `figures`. A missing or unreadable figure is null, never zero.
@immutable
class ReceivableOrderRow {
  const ReceivableOrderRow({
    required this.id,
    this.documentId,
    this.folio,
    this.date,
    this.facility,
    this.customer,
    this.customerName,
    this.salesperson,
    this.balance,
    this.dueDate,
    this.daysPastDue,
    this.bucket,
    this.dueBucket,
  });

  final int id;

  /// The sales order (7) the row opens.
  final int? documentId;
  final String? folio;
  final DateTime? date;
  final int? facility;
  final int? customer;
  final String? customerName;
  final int? salesperson;
  final String? balance;
  final DateTime? dueDate;
  final int? daysPastDue;
  final AgingBucket? bucket;
  final DueBucket? dueBucket;

  @override
  bool operator ==(Object other) =>
      other is ReceivableOrderRow &&
      other.id == id &&
      other.documentId == documentId &&
      other.folio == folio &&
      other.date == date &&
      other.facility == facility &&
      other.customer == customer &&
      other.customerName == customerName &&
      other.salesperson == salesperson &&
      other.balance == balance &&
      other.dueDate == dueDate &&
      other.daysPastDue == daysPastDue &&
      other.bucket == bucket &&
      other.dueBucket == dueBucket;

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    folio,
    date,
    facility,
    customer,
    customerName,
    salesperson,
    balance,
    dueDate,
    daysPastDue,
    bucket,
    dueBucket,
  );
}
