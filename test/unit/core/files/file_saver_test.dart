import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/files/file_saver_impl.dart';

void main() {
  final bytes = Uint8List.fromList([1, 2, 3, 250]);

  ({
    FileSaverImpl saver,
    List<({String name, Uint8List? bytes})> asked,
    List<(String, Uint8List)> written,
  })
  build({
    bool web = false,
    TargetPlatform platform = TargetPlatform.android,
    String? answer = '/saved/a.xml',
  }) {
    final asked = <({String name, Uint8List? bytes})>[];
    final written = <(String, Uint8List)>[];
    final saver = FileSaverImpl(
      isWeb: web,
      platform: platform,
      saveDialog: ({required fileName, bytes}) async {
        asked.add((name: fileName, bytes: bytes));
        return answer;
      },
      writeFile: (path, data) async => written.add((path, data)),
    );
    return (saver: saver, asked: asked, written: written);
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test(
      '$platform hands the bytes to the picker and writes nothing',
      () async {
        final t = build(platform: platform);

        final saved = await t.saver.save(bytes: bytes, filename: 'a.xml');

        expect(saved, isTrue);
        expect(t.asked.single.name, 'a.xml');
        expect(t.asked.single.bytes, bytes);
        expect(t.written, isEmpty);
      },
    );

    test('$platform cancelled is not saved', () async {
      final t = build(platform: platform, answer: null);
      expect(await t.saver.save(bytes: bytes, filename: 'a.xml'), isFalse);
    });
  }

  test('web downloads through the browser with the bytes, name and MIME, '
      'never asks the picker, and counts as saved', () async {
    final downloads = <({Uint8List bytes, String filename, String mime})>[];
    var asked = 0;
    final saver = FileSaverImpl(
      isWeb: true,
      saveDialog: ({required fileName, bytes}) async {
        asked++;
        return null;
      },
      writeFile: (_, _) async => fail('web must not write a file'),
      webDownload:
          ({required bytes, required filename, required mimeType}) async =>
              downloads.add((bytes: bytes, filename: filename, mime: mimeType)),
    );

    expect(await saver.save(bytes: bytes, filename: 'ventas.xlsx'), isTrue);
    expect(asked, 0);
    expect(downloads.single.bytes, bytes);
    expect(downloads.single.filename, 'ventas.xlsx');
    expect(
      downloads.single.mime,
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  });

  test('mimeTypeFor maps each export extension, case-insensitively', () {
    expect(
      mimeTypeFor('a.XLSX'),
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    expect(mimeTypeFor('a.csv'), 'text/csv');
    expect(mimeTypeFor('a.pdf'), 'application/pdf');
    expect(mimeTypeFor('factura.A-1.xml'), 'application/xml');
    expect(mimeTypeFor('noext'), 'application/octet-stream');
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    test(
      '$platform asks for a path only and writes the bytes itself',
      () async {
        final t = build(platform: platform, answer: '/home/u/a.xml');

        final saved = await t.saver.save(bytes: bytes, filename: 'a.xml');

        expect(saved, isTrue);
        expect(t.asked.single.bytes, isNull);
        expect(t.written.single.$1, '/home/u/a.xml');
        expect(t.written.single.$2, bytes);
      },
    );

    test('$platform cancelled writes nothing', () async {
      final t = build(platform: platform, answer: null);

      expect(await t.saver.save(bytes: bytes, filename: 'a.xml'), isFalse);
      expect(t.written, isEmpty);
    });
  }

  test('the default writer puts the bytes in the file', () async {
    final dir = await Directory.systemTemp.createTemp('file_saver_test');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/out.xml';
    final saver = FileSaverImpl(
      platform: TargetPlatform.macOS,
      isWeb: false,
      saveDialog: ({required fileName, bytes}) async => path,
    );

    expect(await saver.save(bytes: bytes, filename: 'out.xml'), isTrue);
    expect(File(path).readAsBytesSync(), bytes);
  });
}
