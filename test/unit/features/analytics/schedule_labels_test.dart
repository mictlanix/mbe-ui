import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_labels.dart';
import 'package:mbe_ui/l10n/app_localizations_en.dart';
import 'package:mbe_ui/l10n/app_localizations_es.dart';

import 'saved_views_fixtures.dart';

void main() {
  test('the days of a weekly send keep their capitals in English (#645)', () {
    final s = aSchedule(weekdays: const [4, 1]);
    expect(scheduleWhenLabel(AppLocalizationsEn(), s), 'Mon and Thu · 08:00');
    expect(scheduleWhenLabel(AppLocalizationsEs(), s), 'Lun y jue · 08:00');
  });
}
