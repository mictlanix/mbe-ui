import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:mbe_ui/core/design/design.dart';

/// A document's workflow commands (constitution §VI; DESIGN.md §4.2.5): the
/// [destructive] ones — cancel, void, reject, reverse, delete — at the
/// leading edge, and every other action at the trailing edge, flush with
/// the end, the primary (filled) one last.
///
/// The two groups share a line while they fit. When they don't, the
/// trailing group moves under the leading one, still flush with the end;
/// within each group the buttons wrap, so nothing overflows (#416: the
/// trailing group used to sit in half the row and float mid-screen).
///
/// Actions the user lacks the right for are left out by the caller, not
/// passed disabled. Renders nothing when both groups are empty.
class DocumentActionBar extends StatelessWidget {
  const DocumentActionBar({
    super.key,
    this.destructive = const [],
    this.actions = const [],
  });

  /// Use [DestructiveActionButton] for each.
  final List<Widget> destructive;

  /// The primary (filled) action last.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (destructive.isEmpty && actions.isEmpty) return const SizedBox.shrink();
    final spacing = Theme.of(context).spacing;
    Widget group(List<Widget> children, WrapAlignment alignment) => Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      children: children,
    );
    return _SplitLayout(
      gap: spacing.md,
      runGap: spacing.xs,
      children: [
        group(destructive, WrapAlignment.start),
        group(actions, WrapAlignment.end),
      ],
    );
  }
}

/// An action that cancels, voids, rejects, reverses or deletes a record:
/// outlined, in the error colour (constitution §VI). Its confirm dialog
/// marks its primary action destructive too.
class DestructiveActionButton extends StatelessWidget {
  const DestructiveActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// The error style, for a destructive button that is not built here.
  static ButtonStyle styleOf(BuildContext context, {bool enabled = true}) {
    final error = Theme.of(context).colorScheme.error;
    return OutlinedButton.styleFrom(
      foregroundColor: error,
      // The red border only while it can fire, as in ResponsiveDialog.
      side: enabled ? BorderSide(color: error) : null,
    );
  }

  /// A destructive action's commit button in its confirm dialog: filled in
  /// the error colour (constitution §VI), on a `FilledButton`.
  static ButtonStyle confirmStyleOf(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: scheme.error,
      foregroundColor: scheme.onError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = styleOf(context, enabled: onPressed != null);
    final icon = this.icon;
    if (icon == null) {
      return OutlinedButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return OutlinedButton.icon(
      style: style,
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

/// Two children: the first at the start, the second at the end of one line
/// when both fit beside each other with [gap] between; otherwise stacked,
/// [runGap] apart, the first at the start and the second at the end.
class _SplitLayout extends MultiChildRenderObjectWidget {
  const _SplitLayout({
    required this.gap,
    required this.runGap,
    required super.children,
  });

  final double gap;
  final double runGap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSplit(
    gap: gap,
    runGap: runGap,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSplit renderObject) {
    renderObject
      ..gap = gap
      ..runGap = runGap
      ..textDirection = Directionality.of(context);
  }
}

class _SplitParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSplit extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitParentData> {
  _RenderSplit({
    required double gap,
    required double runGap,
    required TextDirection textDirection,
  }) : _gap = gap,
       _runGap = runGap,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _runGap;
  set runGap(double value) {
    if (value == _runGap) return;
    _runGap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitParentData) {
      child.parentData = _SplitParentData();
    }
  }

  RenderBox get _start => firstChild!;
  RenderBox get _end => lastChild!;

  // Each group's natural, one-line width. An empty group takes no room and
  // no gap.
  double _natural(RenderBox child) =>
      child.getMaxIntrinsicWidth(double.infinity);

  bool _fitsOnOneLine(double maxWidth) {
    final start = _natural(_start);
    final end = _natural(_end);
    final gap = start == 0 || end == 0 ? 0 : _gap;
    return start + gap + end <= maxWidth;
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _start.getMinIntrinsicWidth(height),
    _end.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final start = _natural(_start);
    final end = _natural(_end);
    return start + (start == 0 || end == 0 ? 0 : _gap) + end;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final maxWidth = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: maxWidth);
    Size measure(RenderBox child) => dry
        ? child.getDryLayout(loose)
        : (child..layout(loose, parentUsesSize: true)).size;
    final start = measure(_start);
    final end = measure(_end);
    final width = maxWidth.isFinite
        ? maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final ltr = _textDirection == TextDirection.ltr;
    double startX(Size s) => ltr ? 0 : width - s.width;
    double endX(Size s) => ltr ? width - s.width : 0;

    final Size result;
    if (_fitsOnOneLine(width)) {
      final height = math.max(start.height, end.height);
      result = constraints.constrain(Size(width, height));
      if (!dry) {
        _place(_start, startX(start), (height - start.height) / 2);
        _place(_end, endX(end), (height - end.height) / 2);
      }
    } else {
      final runGap = start.height == 0 || end.height == 0 ? 0 : _runGap;
      result = constraints.constrain(
        Size(width, start.height + runGap + end.height),
      );
      if (!dry) {
        _place(_start, startX(start), 0);
        _place(_end, endX(end), start.height + runGap);
      }
    }
    return result;
  }

  void _place(RenderBox child, double x, double y) {
    (child.parentData! as _SplitParentData).offset = Offset(x, y);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
