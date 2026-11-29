import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_availability.dart';

import 'supplier_payment_fixtures.dart';

const _create = 1;
const _read = 2;
const _update = 4;
const _delete = 8;

AccessControlService _access(Map<SystemObject, int> grants) =>
    AccessControlService(
      AuthState.authenticated(
        token: 't',
        user: User(
          userId: 'u',
          email: 'u@example.com',
          administrator: false,
          status: EntityStatus.active,
          sessionVersion: 1,
          privileges: [
            for (final e in grants.entries)
              Privilege(systemObject: e.key, rawValue: e.value),
          ],
        ),
      ),
    );

const _all = {
  SystemObject.supplierPayment: _read | _create | _update | _delete,
  SystemObject.purchasesOrders: _read,
  SystemObject.pos: _read,
};

Map<SystemObject, int> _without(SystemObject object, int bit) => {
  ..._all,
  object: _all[object]! & ~bit,
};

SupplierPaymentAvailability _for(
  SupplierPayment p, {
  Map<SystemObject, int> grants = _all,
  bool? sessionClosed,
}) => SupplierPaymentAvailability(
  access: _access(grants),
  payment: p.head,
  sessionClosed: sessionClosed,
);

void main() {
  group('a live payment with credit and every right', () {
    final a = _for(payment());

    test('offers every action', () {
      expect(a.canRead, isTrue);
      expect(a.canRecord, isTrue);
      expect(a.canApply, isTrue);
      expect(a.canCancel, isTrue);
      expect(a.canReverse(application()), isTrue);
      expect(a.hasRowActions, isTrue);
      expect(a.canOpenOrder, isTrue);
    });
  });

  group('rights', () {
    test('Create without Update records but does not apply (Q1)', () {
      final a = _for(
        payment(),
        grants: _without(SystemObject.supplierPayment, _update),
      );
      expect(a.canRecord, isTrue);
      expect(a.canApply, isFalse);
    });

    test('no Delete hides reverse, the row actions and cancel', () {
      final a = _for(
        payment(),
        grants: _without(SystemObject.supplierPayment, _delete),
      );
      expect(a.canReverse(application()), isFalse);
      expect(a.hasRowActions, isFalse);
      expect(a.canCancel, isFalse);
    });

    test('Read only offers nothing to write', () {
      final a = _for(payment(), grants: {SystemObject.supplierPayment: _read});
      expect(a.canRead, isTrue);
      expect(a.canRecord, isFalse);
      expect(a.canApply, isFalse);
      expect(a.canCancel, isFalse);
    });

    test('no Read on orders makes the order link plain text', () {
      final a = _for(
        payment(),
        grants: _without(SystemObject.purchasesOrders, _read),
      );
      expect(a.canOpenOrder, isFalse);
    });

    test('no Read on 21 hides the section and the supplier link', () {
      final a = _for(
        payment(),
        grants: _without(SystemObject.supplierPayment, _read),
      );
      expect(a.canRead, isFalse);
      expect(a.canSeeOrderSection, isFalse);
      expect(a.canViewFromSupplier, isFalse);
    });
  });

  group('apply', () {
    test('is absent with no credit, cancelled, or legacy', () {
      expect(
        _for(payment(head: paymentSummary(credit: '0.00'))).canApply,
        isFalse,
      );
      expect(
        _for(payment(head: paymentSummary(credit: '0.01'))).canApply,
        isFalse,
        reason: '0.01 or less counts as paid',
      );
      expect(_for(cancelledPayment()).canApply, isFalse);
      expect(_for(legacyPayment()).canApply, isFalse);
    });
  });

  group('reverse and cancel', () {
    test('a reversed application has no ↶', () {
      expect(_for(payment()).canReverse(application(reversed: true)), isFalse);
    });

    test('a cancelled payment offers neither', () {
      final a = _for(cancelledPayment());
      expect(a.canCancel, isFalse);
      expect(a.canReverse(application()), isFalse);
      expect(a.hasRowActions, isFalse);
    });

    test('a legacy payment can still be cancelled', () {
      expect(_for(legacyPayment()).canCancel, isTrue);
    });
  });

  group('cash payments', () {
    test('a closed session replaces cancel with the note', () {
      final a = _for(cashPayment(), sessionClosed: true);
      expect(a.canCancel, isFalse);
      expect(a.showSessionClosedNote, isTrue);
    });

    test('an open session keeps cancel', () {
      final a = _for(cashPayment(), sessionClosed: false);
      expect(a.canCancel, isTrue);
      expect(a.showSessionClosedNote, isFalse);
    });

    test('an unknown session keeps cancel; the server refuses', () {
      final a = _for(cashPayment());
      expect(a.canCancel, isTrue);
      expect(a.showSessionClosedNote, isFalse);
    });

    test('a non-cash payment ignores the session state', () {
      expect(_for(payment(), sessionClosed: true).canCancel, isTrue);
    });

    test('the session link needs Read on POS', () {
      expect(_for(cashPayment()).canOpenSession, isTrue);
      expect(
        _for(
          cashPayment(),
          grants: _without(SystemObject.pos, _read),
        ).canOpenSession,
        isFalse,
      );
      expect(_for(payment()).canOpenSession, isFalse);
    });
  });

  group('order section actions', () {
    final a = SupplierPaymentAvailability(access: _access(_all));

    test('both show for a counting order with a balance and credit', () {
      final order = orderPayments();
      expect(a.canRecordFromOrder(order), isTrue);
      expect(a.canApplyCreditToOrder(order, supplierHasCredit: true), isTrue);
    });

    test('neither shows for an order that does not count', () {
      final order = orderPayments(counts: false);
      expect(a.canRecordFromOrder(order), isFalse);
      expect(a.canApplyCreditToOrder(order, supplierHasCredit: true), isFalse);
    });

    test('neither shows for a fully paid order', () {
      final order = orderPayments(balance: '0.00');
      expect(a.canRecordFromOrder(order), isFalse);
      expect(a.canApplyCreditToOrder(order, supplierHasCredit: true), isFalse);
    });

    test('apply credit needs the supplier to hold credit', () {
      expect(
        a.canApplyCreditToOrder(orderPayments(), supplierHasCredit: false),
        isFalse,
      );
    });

    test('Create alone records but does not apply credit', () {
      final b = SupplierPaymentAvailability(
        access: _access(_without(SystemObject.supplierPayment, _update)),
      );
      expect(b.canRecordFromOrder(orderPayments()), isTrue);
      expect(
        b.canApplyCreditToOrder(orderPayments(), supplierHasCredit: true),
        isFalse,
      );
    });
  });
}
