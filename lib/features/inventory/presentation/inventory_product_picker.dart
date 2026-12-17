import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_list_item.dart';

/// The inventory filters' product picker (Kardex, Existencias): stockable
/// products, active or not, so a discontinued product's history can still be
/// read (spec 071 research R12). Suggestions as in the other product pickers:
/// photo, name, and the code on a second line (#343); the chosen product
/// reads "{code} {name}", from [initialDisplayText]. Needs Products (0) read,
/// which the caller checks.
class InventoryProductPicker extends ConsumerWidget {
  const InventoryProductPicker({
    super.key,
    required this.label,
    required this.onSelected,
    this.initialDisplayText,
  });

  final String label;
  final ValueChanged<ProductListItem> onSelected;
  final String? initialDisplayText;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      CatalogEntityPicker<ProductListItem>(
        label: label,
        displayStringForOption: (p) => p.name,
        optionImageUrl: (p) => p.photo,
        optionSubtitle: (p) => p.code,
        optionsBuilder: (search) async =>
            (await ref
                    .read(productRepositoryProvider)
                    .list(
                      search: search.isEmpty ? null : search,
                      stockable: true,
                      status: null,
                      limit: 10,
                    ))
                .items,
        onSelected: onSelected,
        initialDisplayText: initialDisplayText,
      );
}
