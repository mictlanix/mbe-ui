import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/kardex_repository.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

final kardexRepositoryProvider = Provider<KardexRepository>(
  (ref) => KardexRepositoryImpl(ref.watch(dioProvider)),
);

/// `KardexRepository` backed by the generated `AnalyticsApi` (spec 087
/// contracts/repository.md). Built with `appSerializers`, so each row's date
/// is read as wall-clock time (071 research R13).
class KardexRepositoryImpl implements KardexRepository {
  KardexRepositoryImpl(Dio dio) : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  @override
  Future<KardexPage> page(KardexSelection selection) async {
    final request = selection.toKardexRequest();
    try {
      final result = (await _api.readKardexApiV1AnalyticsKardexGet(
        product: request.product,
        warehouse: request.warehouse,
        start: request.start,
        end: request.end,
        skip: request.skip,
        limit: request.limit,
      )).data;
      if (result == null) throw const AppError.server();
      return mapKardexPage(result, pageIndex: selection.pageIndex);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

/// `source` is not mapped: it is server text (071 research R5).
KardexPage mapKardexPage(
  api.AnalyticsKardexResponse r, {
  required int pageIndex,
}) => KardexPage(
  asOf: r.asOf,
  warehouseName: r.warehouseName,
  opening: r.opening,
  closing: r.closing,
  unitsIn: r.unitsIn,
  unitsOut: r.unitsOut,
  openingValue: r.openingValue,
  closingValue: r.closingValue,
  total: r.total,
  pageIndex: pageIndex,
  unitCost: r.unitCost,
  rows: [
    for (final row in r.rows)
      KardexEntry(
        date: row.date,
        movementType: row.movementType,
        documentId: row.documentId,
        folio: row.folio,
        reference: row.reference,
        quantity: row.quantity,
        balance: row.balance,
        balanceValue: row.value,
        movementValue: row.movementValue,
      ),
  ],
);

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
