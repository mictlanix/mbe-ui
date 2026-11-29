import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mbe_ui/core/design/design.dart';

/// The "A pagar" cell of the orders block (spec 082 research R7): a dense,
/// right-aligned amount field that sits in a `DataTableView` row.
///
/// It is a control band (§VI), so the row's inset above and below it is the
/// same and its text shares the baseline of the other cells in the row; a
/// widget test measures both. [value] is the source of truth: when a fill sets
/// it from outside, the field follows. A refused amount shows as a red outline
/// only; its message is listed under the table, so the row never grows.
class ApplicationAmountCell extends StatefulWidget {
  const ApplicationAmountCell({
    super.key,
    required this.value,
    required this.onChanged,
    this.hasError = false,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool hasError;
  final bool enabled;

  @override
  State<ApplicationAmountCell> createState() => _ApplicationAmountCellState();
}

class _ApplicationAmountCellState extends State<ApplicationAmountCell> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(ApplicationAmountCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A fill (or a clear) changed the value from outside: follow it. Typing
    // reports the same text back, so this never moves the caret.
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final error = theme.colorScheme.error;
    final outline = OutlineInputBorder(
      borderRadius: theme.shapes.mdRadius,
      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    OutlineInputBorder tinted(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: theme.shapes.mdRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      textAlign: TextAlign.end,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        // At most 2 decimals, as the server takes (FR-008).
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.xs,
        ),
        enabledBorder: widget.hasError ? tinted(error) : outline,
        focusedBorder: tinted(
          widget.hasError ? error : theme.colorScheme.primary,
          2,
        ),
        disabledBorder: outline,
      ),
      onChanged: widget.onChanged,
    );
  }
}
