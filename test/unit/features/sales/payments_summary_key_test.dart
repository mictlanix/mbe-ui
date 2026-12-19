import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_provider.dart';

/// Spec 089 T004/T008: the summary's key, what it leaves out, and who may see
/// or span it.
void main() {
  AccessControlService access({
    bool admin = false,
    Map<SystemObject, int> rights = const {},
  }) => AccessControlService(
    AuthState.authenticated(
      token: 't',
      user: User(
        userId: 'u',
        email: 'u@example.com',
        administrator: admin,
        status: EntityStatus.active,
        sessionVersion: 1,
        privileges: [
          for (final e in rights.entries)
            Privilege(systemObject: e.key, rawValue: e.value),
        ],
      ),
    ),
  );

  final from = DateTime(2026, 11, 1);
  final to = DateTime(2026, 11, 30);

  PaymentsFilter filter({
    PaymentsScope scope = PaymentsScope.facility,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? customerId,
    int? methodCode,
    int? cashSessionId,
    bool? verified,
    String? reference,
    String? customerSearch,
    SummaryBy by = SummaryBy.method,
  }) => PaymentsFilter(
    scope: scope,
    dateFrom: dateFrom,
    dateTo: dateTo,
    customerId: customerId,
    methodCode: methodCode,
    cashSessionId: cashSessionId,
    verified: verified,
    reference: reference,
    customerSearch: customerSearch,
    summaryBy: by,
  );

  group('paymentsSummaryKey', () {
    test('no period gives no key, even with one end', () {
      expect(
        paymentsSummaryKey(filter(), spansBranches: false, userFacilityId: 51),
        isNull,
      );
      expect(
        paymentsSummaryKey(
          filter(dateFrom: from),
          spansBranches: false,
          userFacilityId: 51,
        ),
        isNull,
      );
    });

    test('the facility scope asks for the user\'s own facility', () {
      final key = paymentsSummaryKey(
        filter(dateFrom: from, dateTo: to),
        spansBranches: false,
        userFacilityId: 51,
      );
      expect(key, PaymentsSummaryKey(start: from, end: to, facilityId: 51));
    });

    test('the all-facilities scope asks for every branch', () {
      final key = paymentsSummaryKey(
        filter(scope: PaymentsScope.allFacilities, dateFrom: from, dateTo: to),
        spansBranches: true,
        userFacilityId: 51,
      );
      expect(key!.facilityId, isNull);
    });

    test('a user who cannot span branches still sends no facility in the '
        'all-facilities scope (the server forces theirs)', () {
      final key = paymentsSummaryKey(
        filter(scope: PaymentsScope.allFacilities, dateFrom: from, dateTo: to),
        spansBranches: false,
        userFacilityId: 51,
      );
      expect(key!.facilityId, isNull);
    });

    test('customer, method and cash session are carried in the facility '
        'scope', () {
      final key = paymentsSummaryKey(
        filter(
          dateFrom: from,
          dateTo: to,
          customerId: 7,
          methodCode: 4,
          cashSessionId: 77,
        ),
        spansBranches: false,
        userFacilityId: 51,
      );
      expect(key!.customerId, 7);
      expect(key.methodCode, 4);
      expect(key.cashSessionId, 77);
    });

    test('in the all-facilities scope method and cash session are dropped '
        'and the customer is kept (spec 055 FR-012)', () {
      final decoded = PaymentsFilter.fromQuery(
        ListQuery.fromUri(
          Uri.parse(
            '/sales/payments?scope=all&customer=7&method=4&cash-session=77'
            '&date-from=2026-11-01&date-to=2026-11-30',
          ),
        ),
        canSearchAllFacilities: true,
      );
      final key = paymentsSummaryKey(
        decoded,
        spansBranches: true,
        userFacilityId: 51,
      );
      expect(key!.customerId, 7);
      expect(key.methodCode, isNull);
      expect(key.cashSessionId, isNull);
    });

    test('summaryBy facility is honoured when branches can be spanned', () {
      final key = paymentsSummaryKey(
        filter(
          scope: PaymentsScope.allFacilities,
          dateFrom: from,
          dateTo: to,
          by: SummaryBy.facility,
        ),
        spansBranches: true,
        userFacilityId: 51,
      );
      expect(key!.by, SummaryBy.facility);
    });

    test('summaryBy facility without spansBranches reads as por método '
        '(T008 downgrade)', () {
      final key = paymentsSummaryKey(
        filter(dateFrom: from, dateTo: to, by: SummaryBy.facility),
        spansBranches: false,
        userFacilityId: 51,
      );
      expect(key!.by, SummaryBy.method);
    });

    test('equal inputs give equal keys, a different facility does not', () {
      PaymentsSummaryKey? k(int facility) => paymentsSummaryKey(
        filter(dateFrom: from, dateTo: to),
        spansBranches: false,
        userFacilityId: facility,
      );
      expect(k(51), k(51));
      expect(k(51).hashCode, k(51).hashCode);
      expect(k(51), isNot(k(52)));
    });

    test('paging, verification and search do not change the key', () {
      PaymentsSummaryKey? k(PaymentsFilter f) =>
          paymentsSummaryKey(f, spansBranches: false, userFacilityId: 51);
      final base = k(filter(dateFrom: from, dateTo: to));
      expect(
        k(
          filter(
            dateFrom: from,
            dateTo: to,
            verified: true,
            customerSearch: 'ace',
          ),
        ),
        base,
      );
    });
  });

  group('unappliedFilters', () {
    test('none', () {
      expect(unappliedFilters(filter(dateFrom: from, dateTo: to)), isEmpty);
    });

    test('verified, true or false', () {
      expect(unappliedFilters(filter(verified: true)), [
        UnappliedFilter.verified,
      ]);
      expect(unappliedFilters(filter(verified: false)), [
        UnappliedFilter.verified,
      ]);
    });

    test('the customer-name search', () {
      expect(unappliedFilters(filter(customerSearch: 'ace')), [
        UnappliedFilter.search,
      ]);
    });

    test('the reference search', () {
      expect(
        unappliedFilters(
          filter(scope: PaymentsScope.allFacilities, reference: 'REF-1'),
        ),
        [UnappliedFilter.search],
      );
    });

    test('verified and search together, in that order', () {
      expect(unappliedFilters(filter(verified: false, customerSearch: 'ace')), [
        UnappliedFilter.verified,
        UnappliedFilter.search,
      ]);
    });

    test('facets the key carries are not unapplied', () {
      expect(
        unappliedFilters(
          filter(customerId: 7, methodCode: 4, cashSessionId: 77),
        ),
        isEmpty,
      );
    });
  });

  group('canSeePaymentsSummary', () {
    test('Received payments (33) or its summary (109) at read', () {
      expect(
        canSeePaymentsSummary(
          access(rights: {SystemObject.receivedPayments: 2}),
        ),
        isTrue,
      );
      expect(
        canSeePaymentsSummary(
          access(rights: {SystemObject.receivedPaymentsSummary: 2}),
        ),
        isTrue,
      );
    });

    test('an administrator sees it', () {
      expect(canSeePaymentsSummary(access(admin: true)), isTrue);
    });

    test('Customer Payments (8) alone, or no rights, does not', () {
      expect(
        canSeePaymentsSummary(
          access(rights: {SystemObject.customerPayments: 2}),
        ),
        isFalse,
      );
      expect(canSeePaymentsSummary(access()), isFalse);
    });

    test('a right without read does not', () {
      expect(
        canSeePaymentsSummary(
          access(rights: {SystemObject.receivedPayments: 1}),
        ),
        isFalse,
      );
    });
  });

  group('paymentsSummarySpansBranches', () {
    final all = filter(scope: PaymentsScope.allFacilities);

    test('an administrator, all-facilities scope', () {
      expect(paymentsSummarySpansBranches(access(admin: true), all), isTrue);
    });

    test('a holder of 101 (read), all-facilities scope', () {
      expect(
        paymentsSummarySpansBranches(
          access(rights: {SystemObject.searchCreditsFromAllStores: 2}),
          all,
        ),
        isTrue,
      );
    });

    test('the facility scope never spans', () {
      expect(
        paymentsSummarySpansBranches(access(admin: true), filter()),
        isFalse,
      );
      expect(
        paymentsSummarySpansBranches(
          access(rights: {SystemObject.searchCreditsFromAllStores: 2}),
          filter(),
        ),
        isFalse,
      );
    });

    test('neither admin nor 101 does not span, whatever the scope', () {
      expect(
        paymentsSummarySpansBranches(
          access(rights: {SystemObject.receivedPayments: 2}),
          all,
        ),
        isFalse,
      );
    });
  });
}
