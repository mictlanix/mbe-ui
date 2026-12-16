import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

enum ExportFormat { xlsx, pdf, csv }

/// Named apart from the generated `api.ExportStatus`.
enum ExportJobStatus { pending, running, ready, failed }

/// An export this session started (research R14).
class ExportJob {
  const ExportJob({
    required this.id,
    required this.format,
    required this.status,
    this.rowCount,
    this.expiryTime,
    required this.title,
    required this.filename,
    this.downloaded = false,
  });

  final int id;
  final ExportFormat format;
  final ExportJobStatus status;
  final int? rowCount;
  final DateTime? expiryTime;

  /// The alert's label, for notices and the file name.
  final String title;
  final String filename;
  final bool downloaded;

  ExportJob copyWith({
    ExportJobStatus? status,
    String? title,
    String? filename,
    int? rowCount,
    DateTime? expiryTime,
    bool? downloaded,
  }) => ExportJob(
    id: id,
    format: format,
    status: status ?? this.status,
    rowCount: rowCount ?? this.rowCount,
    expiryTime: expiryTime ?? this.expiryTime,
    title: title ?? this.title,
    filename: filename ?? this.filename,
    downloaded: downloaded ?? this.downloaded,
  );
}

const _accents = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// `<title-slug>_<from>_<to>.<ext>`: the server names files by id, so the app
/// names them (research R14). Lowercase, accent-free, anything else a dash.
String exportFileName({
  required String title,
  required DateTime start,
  required DateTime end,
  required ExportFormat format,
}) {
  final plain = title
      .toLowerCase()
      .split('')
      .map((c) => _accents[c] ?? c)
      .join();
  final slug = plain
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return '${slug}_${formatIsoDate(start)}_${formatIsoDate(end)}.${format.name}';
}
