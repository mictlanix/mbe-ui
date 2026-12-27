import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';

enum ExportFormat { xlsx, pdf, csv }

/// What an export holds (086 research R15). The tracker keys jobs by it, so
/// both cases have value equality.
sealed class ExportSource {
  const ExportSource();

  /// The body of `POST /analytics/exports`.
  api.AnalyticsExportRequest toRequest(ExportFormat format);

  /// The file's name. [title] names a drill-down's file and a query's, which
  /// also carries [today], the day it is made.
  String fileName({
    required String title,
    required ExportFormat format,
    required DateTime today,
  });
}

/// A drill-down's list. Every page exports the same list, so the source is
/// the first page's query.
final class DetailExportSource extends ExportSource {
  DetailExportSource(DetailQuery query) : query = query.copyWith(pageIndex: 0);

  final DetailQuery query;

  @override
  api.AnalyticsExportRequest toRequest(ExportFormat format) =>
      api.AnalyticsExportRequest(
        (b) => b
          ..format = api.ExportFormat.valueOf(format.name)
          ..detail = query.toRequest().toBuilder(),
      );

  @override
  String fileName({
    required String title,
    required ExportFormat format,
    required DateTime today,
  }) {
    final asOf = query.asOfDate(today);
    return exportFileName(
      title: title,
      start: asOf ?? query.start,
      end: asOf ?? query.end,
      format: format,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DetailExportSource && other.query == query;

  @override
  int get hashCode => query.hashCode;
}

/// An Explorar result: the resolved query request.
final class QueryExportSource extends ExportSource {
  const QueryExportSource(this.request);

  final api.AnalyticsQueryRequest request;

  @override
  api.AnalyticsExportRequest toRequest(ExportFormat format) =>
      api.AnalyticsExportRequest(
        (b) => b
          ..format = api.ExportFormat.valueOf(format.name)
          ..query = request.toBuilder(),
      );

  @override
  String fileName({
    required String title,
    required ExportFormat format,
    required DateTime today,
  }) => queryExportFileName(title: title, today: today, format: format);

  @override
  bool operator ==(Object other) =>
      other is QueryExportSource && other.request == request;

  @override
  int get hashCode => request.hashCode;
}

/// A kardex (spec 087): one product's movements in one warehouse over a
/// range. The request carries the product's id only, so [productCode] names
/// the file.
final class KardexExportSource extends ExportSource {
  const KardexExportSource(this.request, {required this.productCode});

  final api.AnalyticsKardexRequest request;
  final String productCode;

  @override
  api.AnalyticsExportRequest toRequest(ExportFormat format) =>
      api.AnalyticsExportRequest(
        (b) => b
          ..format = api.ExportFormat.valueOf(format.name)
          ..kardex = request.toBuilder(),
      );

  @override
  String fileName({
    required String title,
    required ExportFormat format,
    required DateTime today,
  }) => kardexExportFileName(
    productCode: productCode,
    start: request.start.toDateTime(),
    end: request.end.toDateTime(),
    format: format,
  );

  @override
  bool operator ==(Object other) =>
      other is KardexExportSource &&
      other.request == request &&
      other.productCode == productCode;

  @override
  int get hashCode => Object.hash(request, productCode);
}

/// A Cliente 360 (spec 088): one customer's figures over a range. The request
/// carries the customer's id only, so [customerCode] (or the id, when there is
/// no code) names the file, after [noun], "customer" in the app's language.
final class CustomerExportSource extends ExportSource {
  const CustomerExportSource(
    this.request, {
    required this.noun,
    this.customerCode,
  });

  final api.AnalyticsCustomerRequest request;
  final String noun;
  final String? customerCode;

  @override
  api.AnalyticsExportRequest toRequest(ExportFormat format) =>
      api.AnalyticsExportRequest(
        (b) => b
          ..format = api.ExportFormat.valueOf(format.name)
          ..customer = request.toBuilder(),
      );

  @override
  String fileName({
    required String title,
    required ExportFormat format,
    required DateTime today,
  }) => customerExportFileName(
    noun: noun,
    customerCode: customerCode,
    customerId: request.customer,
    start: request.start.toDateTime(),
    end: request.end.toDateTime(),
    format: format,
  );

  @override
  bool operator ==(Object other) =>
      other is CustomerExportSource &&
      other.request == request &&
      other.customerCode == customerCode;

  @override
  int get hashCode => Object.hash(request, customerCode);
}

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

/// [text] in lowercase with its accents removed, for file names and
/// accent-insensitive search.
String plainLowercase(String text) =>
    text.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

/// [text] for a file name: lowercase, accent-free, anything else a dash.
String _slug(String text) => plainLowercase(
  text,
).replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');

/// `<title-slug>_<from>_<to>.<ext>`, or `<title-slug>_<date>.<ext>` when both
/// dates are the same day: the server names files by id, so the app
/// names them (research R14). Lowercase, accent-free, anything else a dash.
String exportFileName({
  required String title,
  required DateTime start,
  required DateTime end,
  required ExportFormat format,
}) {
  final slug = _slug(title);
  final from = formatIsoDate(start), to = formatIsoDate(end);
  final dates = from == to ? from : '${from}_$to';
  return '${slug}_$dates.${format.name}';
}

/// `<title-slug>-<date>.<ext>`: an Explorar export, named by the screen's
/// title and the day it is made.
String queryExportFileName({
  required String title,
  required DateTime today,
  required ExportFormat format,
}) => '${_slug(title)}-${formatIsoDate(today)}.${format.name}';

/// `kardex-<code>-<from>-<to>.<ext>`: the code in lowercase, accent-free,
/// anything else a dash.
String kardexExportFileName({
  required String productCode,
  required DateTime start,
  required DateTime end,
  required ExportFormat format,
}) {
  final slug = _slug(productCode);
  return 'kardex-$slug-${formatIsoDate(start)}-${formatIsoDate(end)}.${format.name}';
}

/// `<noun>-<code or id>-<from>-<to>.<ext>`: the code in lowercase,
/// accent-free, anything else a dash; the id when the customer has no code.
String customerExportFileName({
  required String noun,
  required String? customerCode,
  required int customerId,
  required DateTime start,
  required DateTime end,
  required ExportFormat format,
}) {
  final slug = _slug(customerCode ?? '');
  return '${_slug(noun)}-${slug.isEmpty ? customerId : slug}-${formatIsoDate(start)}-${formatIsoDate(end)}.${format.name}';
}

/// How Exportaciones recientes shows a job (spec 089 data-model.md).
enum ExportDisplayStatus { preparing, ready, expired, failed }

/// [job]'s status at [now]: pending or running is preparing; ready is
/// expired once its `expiry_time` has passed (the server removes the file
/// then); failed is failed.
ExportDisplayStatus exportDisplayStatus(ExportJob job, DateTime now) =>
    switch (job.status) {
      ExportJobStatus.pending ||
      ExportJobStatus.running => ExportDisplayStatus.preparing,
      ExportJobStatus.ready =>
        job.expiryTime != null && !job.expiryTime!.isAfter(now)
            ? ExportDisplayStatus.expired
            : ExportDisplayStatus.ready,
      ExportJobStatus.failed => ExportDisplayStatus.failed,
    };
