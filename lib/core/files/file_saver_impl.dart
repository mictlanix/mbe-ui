import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/files/file_saver_stub.dart'
    if (dart.library.js_interop) 'package:mbe_ui/core/files/file_saver_web.dart'
    as browser;

/// Asks the picker where to save: on Android and iOS it is given the bytes,
/// on desktop only the name, and answers the chosen path.
typedef SaveDialog =
    Future<String?> Function({required String fileName, Uint8List? bytes});

typedef WriteFile = Future<void> Function(String path, Uint8List bytes);

/// Hands [bytes] to the browser as a download named [filename].
typedef WebDownload =
    Future<void> Function({
      required Uint8List bytes,
      required String filename,
      required String mimeType,
    });

/// The MIME type for [filename] by its extension (spec 085 research R15).
String mimeTypeFor(String filename) {
  final dot = filename.lastIndexOf('.');
  final ext = dot < 0 ? '' : filename.substring(dot + 1).toLowerCase();
  return switch (ext) {
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'csv' => 'text/csv',
    'pdf' => 'application/pdf',
    'xml' => 'application/xml',
    _ => 'application/octet-stream',
  };
}

/// `FileSaver` over `file_picker`'s `saveFile`.
///
/// file_picker 8.3.7 saves the bytes itself on Android and iOS, but on macOS
/// it throws `UnsupportedError` when given bytes, on Windows and Linux it
/// only returns a path, and on web it has no `saveFile` at all. So desktop
/// asks for a path and writes the bytes with `dart:io` (the macOS app isn't
/// sandboxed), and web downloads through a `Blob` (spec 085 research R15).
/// The platform and the I/O calls are constructor seams, so each branch is
/// testable.
class FileSaverImpl implements FileSaver {
  FileSaverImpl({
    bool? isWeb,
    TargetPlatform? platform,
    SaveDialog? saveDialog,
    WriteFile? writeFile,
    WebDownload? webDownload,
  }) : _isWeb = isWeb ?? kIsWeb,
       _platform = platform ?? defaultTargetPlatform,
       _saveDialog = saveDialog ?? _pickerSaveDialog,
       _writeFile = writeFile ?? _ioWriteFile,
       _webDownload = webDownload ?? browser.downloadBytes;

  final bool _isWeb;
  final TargetPlatform _platform;
  final SaveDialog _saveDialog;
  final WriteFile _writeFile;
  final WebDownload _webDownload;

  bool get _desktop =>
      !_isWeb &&
      (_platform == TargetPlatform.macOS ||
          _platform == TargetPlatform.windows ||
          _platform == TargetPlatform.linux);

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (_isWeb) {
      await _webDownload(
        bytes: bytes,
        filename: filename,
        mimeType: mimeTypeFor(filename),
      );
      // The browser gives no way to tell whether the user cancelled, so a
      // download counts as saved.
      return true;
    }
    if (_desktop) {
      final path = await _saveDialog(fileName: filename);
      if (path == null) return false;
      await _writeFile(path, bytes);
      return true;
    }
    final path = await _saveDialog(fileName: filename, bytes: bytes);
    return path != null;
  }
}

Future<String?> _pickerSaveDialog({
  required String fileName,
  Uint8List? bytes,
}) => FilePicker.platform.saveFile(fileName: fileName, bytes: bytes);

Future<void> _ioWriteFile(String path, Uint8List bytes) =>
    File(path).writeAsBytes(bytes, flush: true);
