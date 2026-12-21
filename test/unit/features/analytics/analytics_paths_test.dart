import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

void main() {
  test('the saved views and schedules addresses', () {
    expect(analyticsViewsPath, '/analytics/views');
    expect(analyticsViewPath(7), '/analytics/views/7');
    expect(analyticsSchedulesPath, '/analytics/schedules');
    expect(analyticsSchedulePath(3), '/analytics/schedules/3');
  });
}
