import 'dart:typed_data';

/// Off the web there is no browser download; `FileSaverImpl` only calls this
/// on web.
Future<void> downloadBytes({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
}) => throw UnsupportedError('Browser downloads are only available on web');
