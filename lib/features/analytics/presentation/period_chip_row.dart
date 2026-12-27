import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';

/// One chip of a [PeriodChipRow].
typedef PeriodChip = ({
  Key key,
  String label,
  bool selected,
  VoidCallback onSelected,
});

/// Period chips side by side. Given a width, the row scrolls sideways and
/// brings the selected chip into view when it is first shown and when the
/// selection changes, so a chosen period is never out of sight (#522); a
/// scroll by hand stays where it is.
class PeriodChipRow extends StatefulWidget {
  const PeriodChipRow({super.key, required this.chips, this.scrollKey});

  final List<PeriodChip> chips;

  /// Keys the scroll view.
  final Key? scrollKey;

  @override
  State<PeriodChipRow> createState() => _PeriodChipRowState();
}

class _PeriodChipRowState extends State<PeriodChipRow> {
  final _controller = ScrollController();
  final _selectedKey = GlobalKey();

  int get _selected => widget.chips.indexWhere((c) => c.selected);

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(PeriodChipRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chips.indexWhere((c) => c.selected) != _selected) {
      _revealSelected();
    }
  }

  void _revealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final chip = _selectedKey.currentContext?.findRenderObject();
      if (chip == null) return;
      // Only this row moves: `Scrollable.ensureVisible` would also scroll the
      // page or panel around it. A chip already in view stays put.
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        _controller.position.ensureVisible(chip, alignmentPolicy: policy);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Theme.of(context).spacing.xs,
      children: [
        for (final (i, chip) in widget.chips.indexed)
          KeyedSubtree(
            key: i == selected ? _selectedKey : null,
            child: ChoiceChip(
              key: chip.key,
              label: Text(chip.label),
              selected: chip.selected,
              onSelected: (_) => chip.onSelected(),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? SingleChildScrollView(
              key: widget.scrollKey,
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: chips,
            )
          : chips,
    );
  }
}
