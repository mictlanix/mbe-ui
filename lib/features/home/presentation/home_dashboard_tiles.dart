import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/kpi_tiles.dart';

/// The Home dashboard's indicator tiles. Static placeholder data (spec 019
/// FR-016) — matches the brand guide's own example content verbatim; not
/// backed by a live query. Wiring this to real mbe-api data is explicitly
/// out of scope for spec 019 and will be scoped as a separate feature once
/// that data source exists.
const _tiles = [
  KpiTile(
    icon: Icons.point_of_sale,
    value: r'$184,320',
    label: 'Ventas de hoy',
  ),
  KpiTile(icon: Icons.sell, value: '3', label: 'Listas por autorizar'),
  KpiTile(icon: Icons.inventory_2, value: '21,542', label: 'Productos activos'),
  KpiTile(
    icon: Icons.apartment,
    value: '9 / 14',
    label: 'Instalaciones activas',
  ),
];

/// Renders the four static indicator tiles from [_tiles] (spec 019
/// FR-015/016; data-model.md § Static Home content) in the shared
/// [KpiTileRow] (#341).
class HomeDashboardTiles extends StatelessWidget {
  const HomeDashboardTiles({super.key});

  @override
  Widget build(BuildContext context) =>
      const KpiTileRow(key: Key('home_dashboard_tiles'), tiles: _tiles);
}
