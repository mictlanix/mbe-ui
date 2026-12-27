import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every dropdown says its value's text style (#380, #515): left alone it
/// takes `titleMedium`, which some brands draw in a heading face. A form
/// dropdown takes `Theme.of(context).dropdownValue`, a bare one inside a
/// `CompactField` `typeRoles.fieldInput`.
void main() {
  final call = RegExp(r'\bDropdownButton(FormField)?(<[^(]*>)?\(');

  /// The argument names of the call whose "(" ends at [start].
  Set<String> argumentsAt(String source, int start) {
    var depth = 1;
    final own = StringBuffer();
    for (var i = start; i < source.length && depth > 0; i++) {
      final c = source[i];
      if ('([{'.contains(c)) depth++;
      if (')]}'.contains(c)) depth--;
      if (depth == 1) own.write(c);
    }
    return {for (final m in RegExp(r'(\w+):').allMatches('$own')) m.group(1)!};
  }

  test('every dropdown sets its style', () {
    final missing = <String>[];
    var calls = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.startsWith('lib/generated/')) continue;
      final source = file.readAsStringSync();
      for (final m in call.allMatches(source)) {
        calls++;
        if (argumentsAt(source, m.end).contains('style')) continue;
        final line = '\n'.allMatches(source.substring(0, m.start)).length + 1;
        missing.add('${file.path}:$line');
      }
    }
    expect(calls, greaterThan(30), reason: 'the scan is not vacuous');
    expect(missing, isEmpty, reason: missing.join('\n'));
  });
}
