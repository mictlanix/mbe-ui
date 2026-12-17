import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Downloads [bytes] as [filename] through a `Blob` and a temporary
/// `<a download>` (spec 085 research R15): file_picker 8.3.7 has no web
/// `saveFile`.
Future<void> downloadBytes({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
}) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body!.append(anchor);
  anchor.click();
  anchor.remove();
  // Some browsers read the URL after `click` returns, so it is revoked a
  // moment later rather than at once.
  Timer(const Duration(seconds: 1), () => web.URL.revokeObjectURL(url));
}
