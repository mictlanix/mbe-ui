import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/product_photo.dart';

/// The tallest the options list gets, about six options (#514).
const _maxOptionsHeight = 320.0;

/// How many options must fit under the field for the list to open there.
const _roomyOptions = 4;

/// A text-only option: its line at the normal text size, and its padding.
const _optionTextHeight = 20.0;
const _optionPadding = 16.0;

/// The part of the field's floating label drawn over its top edge, at the
/// normal text size: a list opened upwards stays clear of it (#589).
const _labelOverhang = 10.0;

/// A generic single-select search-as-you-type picker for form fields backed
/// by paginated server-side search (data-model.md `CatalogEntityPicker<T>`,
/// plan.md — no new pub deps, uses Flutter's built-in [Autocomplete]).
///
/// Calls [optionsBuilder] with a debounce (`inputDebounceProvider`, spec 036
/// FR-028/FR-029, default 300 ms) on each text change.
/// When [enabled] is false, renders a read-only [TextFormField] showing
/// [initialDisplayText] with no dropdown.
///
/// When either [optionImageUrl] or [optionSubtitle] is provided
/// (specs/008-merge-products contracts/ui-contracts.md §1), suggestion rows
/// render as a `ListTile` with a leading thumbnail and a secondary line,
/// instead of the default text-only option. Existing callers that pass
/// neither (the supplier and SAT-catalog pickers) are unaffected.
class CatalogEntityPicker<T extends Object> extends ConsumerStatefulWidget {
  const CatalogEntityPicker({
    super.key,
    required this.label,
    required this.displayStringForOption,
    required this.optionsBuilder,
    required this.onSelected,
    this.initialDisplayText,
    this.errorText,
    this.enabled = true,
    this.bare = false,
    this.optionImageUrl,
    this.optionSubtitle,
    this.optionIcon,
    this.autofocus = false,
  });

  final String label;

  /// spec 037 FR-016: renders without the outlined box and without its own
  /// label, for a caller that draws the caption itself — `CompactField` in the
  /// sales-order header, where a boxed field would both duplicate the caption
  /// and defeat the density the conversion exists for.
  ///
  /// Chrome only: type-to-search, debouncing, the options view and
  /// [onSelected] all behave exactly as they do boxed, so a field converted
  /// this way keeps its interaction rather than becoming a tap-to-open dialog.
  /// [label] is still required and still reaches assistive tech. Default
  /// `false` leaves every existing caller untouched.
  final bool bare;

  final String Function(T) displayStringForOption;
  final Future<Iterable<T>> Function(String query) optionsBuilder;
  final ValueChanged<T> onSelected;
  final String? initialDisplayText;
  final String? errorText;
  final bool enabled;

  /// Requests focus as soon as the field is mounted — for a picker that
  /// replaces other content in place (e.g. the POS customer band's search
  /// face, spec 023 FR-023) and should take the keyboard immediately rather
  /// than waiting for a tap.
  final bool autofocus;

  /// Leading thumbnail URL for a suggestion row, or `null` for that item's
  /// placeholder. `null` (the default) keeps the default text-only option
  /// rendering unless [optionSubtitle] is set.
  final String? Function(T)? optionImageUrl;

  /// Secondary line under [displayStringForOption] in a suggestion row.
  /// `null` (the default) keeps the default text-only option rendering
  /// unless [optionImageUrl] is set.
  final String? Function(T)? optionSubtitle;

  /// Leads each suggestion row with this icon instead of a thumbnail, for
  /// options that are not products (e.g. users). Applies only to the rows
  /// [optionImageUrl] or [optionSubtitle] turn on.
  final IconData? optionIcon;

  @override
  ConsumerState<CatalogEntityPicker<T>> createState() =>
      _CatalogEntityPickerState<T>();
}

class _CatalogEntityPickerState<T extends Object>
    extends ConsumerState<CatalogEntityPicker<T>>
    with WidgetsBindingObserver {
  Timer? _debounce;

  /// The options list opens over the field instead of under it (#514).
  bool _opensUp = false;

  /// The options list's height limit: never more than the room on its side.
  double _maxHeight = _maxOptionsHeight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  double get _labelGap =>
      widget.bare ? 0 : MediaQuery.textScalerOf(context).scale(_labelOverhang);

  /// The keyboard opening or closing moves the field and changes the room
  /// around it.
  @override
  void didChangeMetrics() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _chooseDirection();
  });

  /// Down, unless fewer than [_roomyOptions] options fit under the field and
  /// there is more room over it. `OptionsViewOpenDirection.mostSpace` would
  /// also turn a field with plenty of room below it.
  ///
  /// The room is measured here because a dialog hides the keyboard from its
  /// content: `Autocomplete` would let the list run under it.
  void _chooseDirection() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final view = MediaQueryData.fromView(View.of(context));
    final top = box.localToGlobal(Offset.zero).dy;
    final above = top - view.padding.top - _labelGap;
    final below =
        view.size.height -
        math.max(view.viewInsets.bottom, view.padding.bottom) -
        (top + box.size.height);
    final option =
        MediaQuery.textScalerOf(context).scale(_optionTextHeight) +
        2 * _optionPadding;
    final up = below < _roomyOptions * option && above > below;
    final maxHeight = math.max(
      option,
      math.min(_maxOptionsHeight, up ? above : below),
    );
    if (up == _opensUp && maxHeight == _maxHeight) return;
    setState(() {
      _opensUp = up;
      _maxHeight = maxHeight;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    super.dispose();
  }

  /// In [CatalogEntityPicker.bare] mode the caller has drawn a caption and
  /// expects this to read as one of its own values, so the field takes the
  /// design system's `fieldInput` role explicitly. A `TextField` resolves its
  /// style from the theme rather than from an ancestor `DefaultTextStyle`, so
  /// the surrounding `CompactField` cannot set this for it — left alone the
  /// field renders `bodyLarge` (16px) beside values at `bodyMedium` (14px),
  /// which is a visibly taller row. Boxed callers keep the theme default.
  TextStyle? _textStyle(BuildContext context) =>
      widget.bare ? Theme.of(context).typeRoles.fieldInput : null;

  /// Boxed by default; stripped to bare text when the caller draws its own
  /// caption (spec 037 FR-016). `errorText` survives either way — an invalid
  /// value must still say so with no box to outline it.
  InputDecoration _decoration({String? errorText}) => widget.bare
      ? InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          errorText: errorText,
        )
      : InputDecoration(labelText: widget.label, errorText: errorText);

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      // Keyed on the resolved text: a plain `TextFormField.initialValue`
      // (like `Autocomplete.initialValue` below) only ever seeds on first
      // mount, so a value that arrives *after* this widget is already on
      // screen — a cold-loaded record's display name resolving, or a
      // shared list URL's facet id resolving to a label
      // (017-ui-consistency-filters data-model.md §4) — would otherwise be
      // silently dropped. Forcing a remount when the value actually changes
      // re-seeds it; this generalizes the `ValueKey(formState.isEdit)`
      // workaround already used ad hoc in a couple of detail screens.
      return TextFormField(
        key: ValueKey('ro-${widget.initialDisplayText}'),
        initialValue: widget.initialDisplayText ?? '',
        decoration: _decoration(),
        style: _textStyle(context),
        enabled: false,
      );
    }

    return Autocomplete<T>(
      key: ValueKey('rw-${widget.initialDisplayText}'),
      initialValue: TextEditingValue(text: widget.initialDisplayText ?? ''),
      displayStringForOption: widget.displayStringForOption,
      optionsViewOpenDirection: _opensUp
          ? OptionsViewOpenDirection.up
          : OptionsViewOpenDirection.down,
      optionsBuilder: (textEditingValue) {
        // Return a future via a completer so the debounce can cancel it.
        final completer = Completer<Iterable<T>>();
        _debounce?.cancel();
        _debounce = Timer(ref.read(inputDebounceProvider), () async {
          if (!completer.isCompleted) {
            try {
              final results = await widget.optionsBuilder(
                textEditingValue.text,
              );
              if (mounted) _chooseDirection();
              if (!completer.isCompleted) completer.complete(results);
            } catch (_) {
              if (!completer.isCompleted) completer.complete(const []);
            }
          }
        });
        return completer.future;
      },
      onSelected: widget.onSelected,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          autofocus: widget.autofocus,
          decoration: _decoration(errorText: widget.errorText),
          style: _textStyle(context),
          onFieldSubmitted: (_) => onFieldSubmitted(),
        );
      },
      optionsViewBuilder:
          (widget.optionImageUrl == null && widget.optionSubtitle == null)
          ? (context, onSelected, options) => _PlainOptionsView<T>(
              opensUp: _opensUp,
              labelGap: _labelGap,
              maxHeight: _maxHeight,
              options: options,
              onSelected: onSelected,
              displayStringForOption: widget.displayStringForOption,
            )
          : (context, onSelected, options) => _RichOptionsView<T>(
              opensUp: _opensUp,
              labelGap: _labelGap,
              maxHeight: _maxHeight,
              options: options,
              onSelected: onSelected,
              displayStringForOption: widget.displayStringForOption,
              optionImageUrl: widget.optionImageUrl,
              optionSubtitle: widget.optionSubtitle,
              optionIcon: widget.optionIcon,
            ),
    );
  }
}

/// One suggestion's name on a single line: a long product name ends in an
/// ellipsis rather than wrapping onto several lines, and a tooltip shows it
/// whole (#406).
Widget _oneLine(String text, {TextStyle? style}) => Tooltip(
  message: text,
  waitDuration: const Duration(milliseconds: 500),
  child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
);

/// The suggestion list without thumbnails or subtitles — Flutter's own
/// default options view (`_AutocompleteOptions`), elevation and
/// keyboard highlight included, with each name kept to one line.
class _PlainOptionsView<T extends Object> extends StatelessWidget {
  const _PlainOptionsView({
    required this.opensUp,
    required this.labelGap,
    required this.maxHeight,
    required this.options,
    required this.onSelected,
    required this.displayStringForOption,
  });

  final bool opensUp;

  /// Left between the field and a list opened upwards.
  final double labelGap;
  final double maxHeight;
  final Iterable<T> options;
  final AutocompleteOnSelected<T> onSelected;
  final String Function(T) displayStringForOption;

  @override
  Widget build(BuildContext context) {
    final list = options.toList(growable: false);
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: opensUp
          ? AlignmentDirectional.bottomStart
          : AlignmentDirectional.topStart,
      child: Padding(
        padding: EdgeInsets.only(bottom: opensUp ? labelGap : 0),
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: list.length,
              // The Builder gives each option its own context: this one is the
              // whole list's, and centring that hid the first options.
              itemBuilder: (_, index) => Builder(
                builder: (context) {
                  final option = list[index];
                  final selected = index == highlighted;
                  if (selected) {
                    // Keep the highlighted option in view as the arrow keys
                    // move it, as the default view does. Only this list moves,
                    // not the page or panel the field is in.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!context.mounted) return;
                      Scrollable.of(context).position.ensureVisible(
                        context.findRenderObject()!,
                        alignment: 0.5,
                      );
                    });
                  }
                  return InkWell(
                    onTap: () => onSelected(option),
                    child: Container(
                      color: selected ? Theme.of(context).focusColor : null,
                      padding: const EdgeInsets.all(_optionPadding),
                      child: _oneLine(displayStringForOption(option)),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The suggestion list rendered when [CatalogEntityPicker.optionImageUrl] or
/// [CatalogEntityPicker.optionSubtitle] is set — mirrors the elevation
/// of Flutter's own default `Autocomplete` options view
/// (`_AutocompleteOptions` in `autocomplete.dart`), swapping each row for a
/// `ListTile` with a leading thumbnail and a secondary line.
class _RichOptionsView<T extends Object> extends StatelessWidget {
  const _RichOptionsView({
    required this.opensUp,
    required this.labelGap,
    required this.maxHeight,
    required this.options,
    required this.onSelected,
    required this.displayStringForOption,
    required this.optionImageUrl,
    required this.optionSubtitle,
    required this.optionIcon,
  });

  final bool opensUp;

  /// Left between the field and a list opened upwards.
  final double labelGap;
  final double maxHeight;
  final Iterable<T> options;
  final AutocompleteOnSelected<T> onSelected;
  final String Function(T) displayStringForOption;
  final String? Function(T)? optionImageUrl;
  final String? Function(T)? optionSubtitle;
  final IconData? optionIcon;

  @override
  Widget build(BuildContext context) {
    final list = options.toList(growable: false);
    return Align(
      alignment: opensUp ? Alignment.bottomLeft : Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: opensUp ? labelGap : 0),
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final option = list[index];
                return ListTile(
                  leading: switch (optionIcon) {
                    final icon? => CircleAvatar(child: Icon(icon)),
                    null => ProductPhoto(
                      photoUrl: optionImageUrl?.call(option),
                      size: 40,
                    ),
                  },
                  title: _oneLine(displayStringForOption(option)),
                  subtitle: switch (optionSubtitle?.call(option)) {
                    final subtitle? when subtitle.isNotEmpty => _oneLine(
                      subtitle,
                    ),
                    _ => null,
                  },
                  onTap: () => onSelected(option),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
