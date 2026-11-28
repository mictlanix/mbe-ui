import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_availability.dart';

const _create = 1;
const _read = 2;
const _update = 4;
const _delete = 8;

const _me = 7;

AccessControlService _access(
  Map<SystemObject, int> grants, {
  bool administrator = false,
}) => AccessControlService(
  AuthState.authenticated(
    token: 't',
    user: User(
      userId: 'u',
      email: 'u@example.com',
      administrator: administrator,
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
  SystemObject.expenseTicket: _create | _read | _update | _delete,
  SystemObject.expenses: _read,
};

Map<SystemObject, int> _without(SystemObject object, int bit) => {
  ..._all,
  object: _all[object]! & ~bit,
};

ExpenseVoucher _voucher(
  ExpenseVoucherState state, {
  int creatorId = _me,
  int cashSessionId = 10,
}) => ExpenseVoucher(
  id: 1,
  state: state,
  facilityId: 1,
  cashSessionId: cashSessionId,
  creatorId: creatorId,
  date: DateTime(2026, 11, 28),
  total: Decimal.parse('10'),
  lineCount: 1,
  lines: const [],
);

CashSession _cash(int id, {DateTime? end}) => CashSession(
  cashSessionId: id,
  cashDrawerId: 1,
  cashDrawerName: 'Caja',
  cashDrawerCode: 'C1',
  cashierId: _me,
  cashierName: 'N',
  start: DateTime(2026, 11, 28),
  end: end,
  openingAmount: '0',
);

CurrentSession? _session(SessionState state, {int id = 10}) =>
    state == SessionState.none
    ? const CurrentSession(state: SessionState.none)
    : CurrentSession(state: state, session: _cash(id));

ExpenseVoucherAvailability _of(
  ExpenseVoucherState state, {
  Map<SystemObject, int> grants = _all,
  bool administrator = false,
  int? employeeId = _me,
  int creatorId = _me,
  int cashSessionId = 10,
  CurrentSession? caller,
  CashSession? voucherSession,
}) => ExpenseVoucherAvailability.of(
  voucher: _voucher(state, creatorId: creatorId, cashSessionId: cashSessionId),
  access: _access(grants, administrator: administrator),
  employeeId: employeeId,
  callerSession: caller,
  voucherSession: voucherSession,
);

void main() {
  const draft = ExpenseVoucherState.draft;
  const confirmed = ExpenseVoucherState.confirmed;
  final open = _session(SessionState.open);
  final stale = _session(SessionState.stale);
  final none = _session(SessionState.none);

  group('own draft with every right', () {
    test('everything but void and print, with a valid session', () {
      final a = _of(draft, caller: open);
      expect(a.canEditDraft, isTrue);
      expect(a.canAddLine, isTrue);
      expect(a.canConfirm, isTrue);
      expect(a.canCancel, isTrue);
      expect(a.canVoid, isFalse);
      expect(a.canPrint, isFalse);
      expect(a.isReadOnly, isFalse);
      expect(a.confirmBlockedReason, isNull);
      expect(a.moveNotice, isNull);
    });

    test('a stale caller session blocks confirm but not edit or cancel', () {
      final a = _of(draft, caller: stale);
      expect(a.canConfirm, isFalse);
      expect(a.confirmBlockedReason, ExpenseVoucherConfirmBlock.staleSession);
      expect(a.canEditDraft, isTrue);
      expect(a.canAddLine, isTrue);
      expect(a.canCancel, isTrue);
      expect(a.moveNotice, isNull);
    });

    for (final caller in [none, null]) {
      test('no caller session ($caller) blocks confirm only', () {
        final a = _of(draft, caller: caller);
        expect(a.canConfirm, isFalse);
        expect(a.confirmBlockedReason, ExpenseVoucherConfirmBlock.noSession);
        expect(a.canEditDraft, isTrue);
        expect(a.canCancel, isTrue);
      });
    }

    test('a draft in a closed or unknown voucher session is unaffected', () {
      for (final s in [
        _cash(10, end: DateTime(2026, 11, 27)),
        _cash(10),
        null,
      ]) {
        final a = _of(draft, caller: open, voucherSession: s);
        expect(a.canEditDraft, isTrue);
        expect(a.canConfirm, isTrue);
        expect(a.canCancel, isTrue);
      }
    });

    test('moveNotice when the caller session differs from the draft\'s', () {
      final a = _of(draft, caller: _session(SessionState.open, id: 11));
      expect(a.moveNotice, (from: 10, to: 11));
      expect(a.canConfirm, isTrue);
    });

    test('no moveNotice with a stale session, even a different one', () {
      final a = _of(draft, caller: _session(SessionState.stale, id: 11));
      expect(a.moveNotice, isNull);
    });
  });

  group('draft rights', () {
    test('without Update on 82 nothing is offered and no block is shown', () {
      final a = _of(
        draft,
        grants: _without(SystemObject.expenseTicket, _update),
        caller: open,
      );
      expect(a.canEditDraft, isFalse);
      expect(a.canAddLine, isFalse);
      expect(a.canConfirm, isFalse);
      expect(a.canCancel, isFalse);
      expect(a.confirmBlockedReason, isNull);
      expect(a.moveNotice, isNull);
      expect(a.isReadOnly, isTrue);
    });

    test('without Read on 81 only Agregar gasto goes', () {
      final a = _of(
        draft,
        grants: _without(SystemObject.expenses, _read),
        caller: open,
      );
      expect(a.canAddLine, isFalse);
      expect(a.canEditDraft, isTrue);
      expect(a.canConfirm, isTrue);
      expect(a.canCancel, isTrue);
    });

    test('Create, Read or Delete on 82 do not matter for a draft', () {
      for (final bit in [_create, _read, _delete]) {
        final a = _of(
          draft,
          grants: _without(SystemObject.expenseTicket, bit),
          caller: open,
        );
        expect(a.canEditDraft, isTrue, reason: 'bit $bit');
        expect(a.canConfirm, isTrue, reason: 'bit $bit');
        expect(a.canCancel, isTrue, reason: 'bit $bit');
        expect(a.canPrint, isFalse);
        expect(a.canVoid, isFalse);
      }
    });
  });

  group('someone else\'s draft', () {
    for (final caller in [open, stale, none]) {
      test('has no actions (caller ${caller?.state})', () {
        final a = _of(draft, creatorId: 99, caller: caller);
        expect(a.canEditDraft, isFalse);
        expect(a.canAddLine, isFalse);
        expect(a.canConfirm, isFalse);
        expect(a.canCancel, isFalse);
        expect(a.canVoid, isFalse);
        expect(a.canPrint, isFalse);
        expect(a.confirmBlockedReason, isNull);
        expect(a.moveNotice, isNull);
        expect(a.isReadOnly, isTrue);
      });
    }

    test('a null employeeId is never the creator', () {
      final a = _of(draft, employeeId: null, caller: open);
      expect(a.canEditDraft, isFalse);
      expect(a.canCancel, isFalse);
    });

    test('the creator rule applies to administrators', () {
      final a = _of(
        draft,
        grants: const {},
        administrator: true,
        creatorId: 99,
        caller: open,
      );
      expect(a.canEditDraft, isFalse);
      expect(a.canConfirm, isFalse);
      expect(a.canCancel, isFalse);
    });

    test('an administrator on their own draft needs no grants', () {
      final a = _of(draft, grants: const {}, administrator: true, caller: open);
      expect(a.canEditDraft, isTrue);
      expect(a.canAddLine, isTrue);
      expect(a.canConfirm, isTrue);
      expect(a.canCancel, isTrue);
    });
  });

  group('confirmed', () {
    test('void and print with every right, session open', () {
      final a = _of(confirmed, voucherSession: _cash(10));
      expect(a.canVoid, isTrue);
      expect(a.canPrint, isTrue);
      expect(a.canEditDraft, isFalse);
      expect(a.canAddLine, isFalse);
      expect(a.canConfirm, isFalse);
      expect(a.canCancel, isFalse);
      expect(a.isReadOnly, isTrue);
      expect(a.confirmBlockedReason, isNull);
      expect(a.moveNotice, isNull);
    });

    test('an unknown voucher session counts as open', () {
      expect(_of(confirmed).canVoid, isTrue);
    });

    test('a closed voucher session blocks void and every edit, not print', () {
      final a = _of(
        confirmed,
        caller: open,
        voucherSession: _cash(10, end: DateTime(2026, 11, 28, 20)),
      );
      expect(a.canVoid, isFalse);
      expect(a.canEditDraft, isFalse);
      expect(a.canAddLine, isFalse);
      expect(a.canConfirm, isFalse);
      expect(a.canCancel, isFalse);
      expect(a.canPrint, isTrue);
    });

    test('a stale caller session still allows void', () {
      // The caller's session is not an input to void at all: it is the
      // voucher's session that decides, and stale counts as open.
      final a = _of(confirmed, caller: stale, voucherSession: _cash(10));
      expect(a.canVoid, isTrue);
      expect(_of(confirmed, caller: none).canVoid, isTrue);
    });

    test('void needs Delete on 82 and print needs Read on 82', () {
      final noDelete = _of(
        confirmed,
        grants: _without(SystemObject.expenseTicket, _delete),
      );
      expect(noDelete.canVoid, isFalse);
      expect(noDelete.canPrint, isTrue);
      final noRead = _of(
        confirmed,
        grants: _without(SystemObject.expenseTicket, _read),
      );
      expect(noRead.canVoid, isTrue);
      expect(noRead.canPrint, isFalse);
    });

    test('void and print do not depend on the creator, Update or Read 81', () {
      for (final grants in [
        _without(SystemObject.expenseTicket, _update),
        _without(SystemObject.expenses, _read),
        _without(SystemObject.expenseTicket, _create),
      ]) {
        final a = _of(confirmed, grants: grants, creatorId: 99);
        expect(a.canVoid, isTrue);
        expect(a.canPrint, isTrue);
      }
    });

    test('an administrator may void and print without grants', () {
      final a = _of(confirmed, grants: const {}, administrator: true);
      expect(a.canVoid, isTrue);
      expect(a.canPrint, isTrue);
    });
  });

  for (final state in [
    ExpenseVoucherState.cancelled,
    ExpenseVoucherState.voided,
  ]) {
    test('$state has no actions at all', () {
      for (final session in [_cash(10), _cash(10, end: DateTime(2026)), null]) {
        final a = _of(state, caller: open, voucherSession: session);
        expect(a.canEditDraft, isFalse);
        expect(a.canAddLine, isFalse);
        expect(a.canConfirm, isFalse);
        expect(a.canCancel, isFalse);
        expect(a.canVoid, isFalse);
        expect(a.canPrint, isFalse);
        expect(a.isReadOnly, isTrue);
        expect(a.confirmBlockedReason, isNull);
        expect(a.moveNotice, isNull);
      }
    });
  }

  group('canCreateVoucher', () {
    test('Create on 82 and a valid session: enabled', () {
      expect(
        canCreateVoucher(_access(_all), open),
        CreateVoucherAvailability.enabled,
      );
    });

    test('no Create right: absent whatever the session', () {
      final access = _access(_without(SystemObject.expenseTicket, _create));
      for (final s in [open, stale, none, null]) {
        expect(canCreateVoucher(access, s), CreateVoucherAvailability.absent);
      }
    });

    test('no session or a missing read: disabled, noSession', () {
      expect(
        canCreateVoucher(_access(_all), none),
        CreateVoucherAvailability.noSession,
      );
      expect(
        canCreateVoucher(_access(_all), null),
        CreateVoucherAvailability.noSession,
      );
    });

    test('stale session: disabled, staleSession', () {
      expect(
        canCreateVoucher(_access(_all), stale),
        CreateVoucherAvailability.staleSession,
      );
    });

    test('an administrator needs no grants', () {
      expect(
        canCreateVoucher(_access(const {}, administrator: true), open),
        CreateVoucherAvailability.enabled,
      );
    });
  });
}
