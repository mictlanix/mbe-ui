import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';

import 'problem_test_env.dart';

/// Spec 083 contracts/error-messages.md: the four statement-email codes and the
/// `receivable` resource a facility refusal names.
void main() {
  late ProblemEnv env;

  setUpAll(() async => env = await ProblemEnv.load());

  String? es(api.ErrorCode code, [Map<String, Object?> params = const {}]) =>
      localizeProblem(
        ApiProblem(codeName: code.name, code: code, params: params),
        env.es,
        env.fmtEs,
      );
  String? en(api.ErrorCode code, [Map<String, Object?> params = const {}]) =>
      localizeProblem(
        ApiProblem(codeName: code.name, code: code, params: params),
        env.en,
        env.fmtEn,
      );

  test('the statement email refusals read in both languages', () {
    expect(
      es(api.ErrorCode.emailPeriodNoRecipients),
      'Elige al menos un contacto o escribe un correo.',
    );
    expect(
      en(api.ErrorCode.emailPeriodNoRecipients),
      'Choose at least one contact or type an address.',
    );
    expect(
      es(api.ErrorCode.emailPeriodTooManyRecipients, {'max': 10}),
      'Puedes enviar a 10 destinatarios como máximo.',
    );
    expect(
      en(api.ErrorCode.emailPeriodTooManyRecipients, {'max': 10}),
      'You can send to at most 10 recipients.',
    );
  });

  test('a missing max has no message', () {
    expect(es(api.ErrorCode.emailPeriodTooManyRecipients), isNull);
  });

  test('a contact refusal never shows the contact id', () {
    for (final code in [
      api.ErrorCode.emailPeriodContactNotOfParty,
      api.ErrorCode.emailPeriodContactNoAddress,
    ]) {
      final text = es(code, {'contact_id': 4711});
      expect(text, isNotNull);
      expect(text, isNot(contains('4711')));
      expect(en(code, {'contact_id': 4711}), isNot(contains('4711')));
    }
  });

  test('a receivable refusal names the record with its gender', () {
    expect(
      es(api.ErrorCode.facilityPeriodOtherFacility, {'resource': 'receivable'}),
      'Esta cuenta por cobrar pertenece a otra sucursal, y no tienes acceso a '
      'otras sucursales.',
    );
    expect(
      en(api.ErrorCode.facilityPeriodOtherFacility, {'resource': 'receivable'}),
      "This receivable belongs to another facility, and you don't have access "
      'to other facilities.',
    );
  });
}
