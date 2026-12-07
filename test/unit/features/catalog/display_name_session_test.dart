import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';

class _MockFacilityRepository extends Mock implements FacilityRepository {}

class _FakeFacility extends Fake implements Facility {
  @override
  String get name => 'CASA MAESTRA ZUMPANGO';
}

/// Stands in for the signed-in session, so the test can switch users.
class _Session extends Notifier<String?> {
  @override
  String? build() => 'token-of-user-a';

  void signInAs(String? token) => state = token;
}

final _session = NotifierProvider<_Session, String?>(_Session.new);

/// #339: a name lookup cached for one user must not carry over to the next.
void main() {
  late _MockFacilityRepository facilities;
  late ProviderContainer container;

  setUp(() {
    facilities = _MockFacilityRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        facilityRepositoryProvider.overrideWithValue(facilities),
        sessionKeyProvider.overrideWith((ref) => ref.watch(_session)),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<String?> lookUp() async {
    // Keep the family alive between reads, as a mounted screen does.
    final sub = container.listen(facilityDisplayNameProvider(51), (_, _) {});
    addTearDown(sub.close);
    return container.read(facilityDisplayNameProvider(51).future);
  }

  test('a refusal cached for one user is retried for the next', () async {
    when(() => facilities.get(facilityId: 51)).thenThrow(const AppError.auth());
    expect(await lookUp(), isNull);

    when(
      () => facilities.get(facilityId: 51),
    ).thenAnswer((_) async => _FakeFacility());
    container.read(_session.notifier).signInAs('token-of-user-b');

    expect(await lookUp(), 'CASA MAESTRA ZUMPANGO');
  });

  test('a name one user could read is not shown to the next', () async {
    when(
      () => facilities.get(facilityId: 51),
    ).thenAnswer((_) async => _FakeFacility());
    expect(await lookUp(), 'CASA MAESTRA ZUMPANGO');

    when(() => facilities.get(facilityId: 51)).thenThrow(const AppError.auth());
    container.read(_session.notifier).signInAs('token-of-user-b');

    expect(await lookUp(), isNull);
  });

  test('the same session reuses the cached name', () async {
    when(
      () => facilities.get(facilityId: 51),
    ).thenAnswer((_) async => _FakeFacility());
    await lookUp();
    await lookUp();

    verify(() => facilities.get(facilityId: 51)).called(1);
  });
}
