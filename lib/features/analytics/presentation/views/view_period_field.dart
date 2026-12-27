import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/app_date_range_picker.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_labels.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A saved view's period (spec 092 R4): a dropdown of the twelve keys, a day
/// count for "Últimos N días" (`save_view_days`) and a range for "Fechas
/// fijas" (`save_view_range`). It reports every change through [onChanged],
/// valid or not, and shows what is wrong inline, so the form can keep Guardar
/// off until `value.validate()` is null.
class ViewPeriodField extends ConsumerStatefulWidget {
  const ViewPeriodField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ViewPeriod value;
  final ValueChanged<ViewPeriod> onChanged;

  @override
  ConsumerState<ViewPeriodField> createState() => _ViewPeriodFieldState();
}

class _ViewPeriodFieldState extends ConsumerState<ViewPeriodField> {
  late final TextEditingController _days = TextEditingController(
    text: widget.value.days?.toString() ?? '',
  );

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  ViewPeriod get _value => widget.value;

  void _setKey(ViewPeriodKey key) {
    final n = int.tryParse(_days.text);
    widget.onChanged(
      ViewPeriod(
        key: key,
        days: key == ViewPeriodKey.lastNDays ? n : null,
        start: key == ViewPeriodKey.fixed ? _value.start : null,
        end: key == ViewPeriodKey.fixed ? _value.end : null,
      ),
    );
  }

  Future<void> _pickRange() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = _value.start, end = _value.end;
    final range = await showAppDateRangePicker(
      context: context,
      firstDate: kExploreHistoryStart,
      lastDate: today,
      initialDateRange: start == null || end == null || end.isBefore(start)
          ? null
          : DateTimeRange(
              start: start.isBefore(kExploreHistoryStart)
                  ? kExploreHistoryStart
                  : start,
              end: end.isAfter(today) ? today : end,
            ),
    );
    if (range == null) return;
    widget.onChanged(
      ViewPeriod(key: ViewPeriodKey.fixed, start: range.start, end: range.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final problem = _value.validate();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<ViewPeriodKey>(
          key: const Key('save_view_period'),
          style: Theme.of(context).dropdownValue,
          initialValue: _value.key,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.savedViewPeriodLabel),
          items: [
            for (final k in ViewPeriodKey.values)
              DropdownMenuItem(
                value: k,
                child: Text(viewPeriodKeyLabel(l10n, k)),
              ),
          ],
          onChanged: (k) {
            if (k != null) _setKey(k);
          },
        ),
        if (_value.key == ViewPeriodKey.lastNDays) ...[
          SizedBox(height: spacing.sm),
          TextField(
            key: const Key('save_view_days'),
            controller: _days,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.savedViewDaysLabel,
              errorText: problem == ViewPeriodProblem.daysOutOfRange
                  ? l10n.savedViewDaysInvalid(
                      fmt.display.count(kMaxViewPeriodDays),
                    )
                  : null,
            ),
            onChanged: (text) => widget.onChanged(
              ViewPeriod(
                key: ViewPeriodKey.lastNDays,
                days: int.tryParse(text),
              ),
            ),
          ),
        ],
        if (_value.key == ViewPeriodKey.fixed) ...[
          SizedBox(height: spacing.sm),
          InkWell(
            key: const Key('save_view_range'),
            onTap: _pickRange,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.savedViewRangeLabel,
                suffixIcon: const Icon(Icons.date_range_outlined),
                errorText: switch (problem) {
                  ViewPeriodProblem.rangeMissing => l10n.savedViewRangeRequired,
                  ViewPeriodProblem.endBeforeStart =>
                    l10n.analyticsPeriodEndBeforeStart,
                  _ => null,
                },
              ),
              child: Text(
                _value.start == null || _value.end == null
                    ? ' '
                    : viewPeriodLabel(l10n, fmt, _value),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
