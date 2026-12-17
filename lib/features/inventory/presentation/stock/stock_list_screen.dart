import 'package:flutter/widgets.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';

const stockPath = '/inventory/stock';

/// Existencias.
// TODO(087): rebuilt in T012 on the analytics stock list; 071's screen read
// the removed `GET /stock` list.
class StockListScreen extends StatelessWidget {
  const StockListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
