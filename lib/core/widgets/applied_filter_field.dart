import 'package:flutter/material.dart';

/// A filter that is in force but that this user can't change through its
/// picker (#462): the picker is hidden because its options come from a
/// catalog the user can't read, yet a value typed in the address still
/// filters. Shown read-only, labelled like the picker it stands in for, with
/// a ✕ that removes just this filter, so the drawer's badge never counts a
/// filter that nothing names.
class AppliedFilterField extends StatelessWidget {
  const AppliedFilterField({
    super.key,
    required this.label,
    required this.value,
    required this.removeTooltip,
    required this.onRemove,
  });

  /// The hidden picker's label, e.g. "Proveedor".
  final String label;

  /// What the filter holds: the record's name, or its kind and number
  /// (`entityRef`) when the name can't be read.
  final String value;

  final String removeTooltip;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          icon: const Icon(Icons.close),
          tooltip: removeTooltip,
          onPressed: onRemove,
        ),
      ),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
