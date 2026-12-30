import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_actions.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// `/analytics/views/:viewId` (spec 092 US2, research R5): runs the view for
/// today, then replaces itself with the screen the view opens on, without a
/// browser-history entry of its own, so Back from that screen returns to
/// the list. A refusal stays here with the server's reason and Volver.
class ViewOpenerScreen extends ConsumerStatefulWidget {
  const ViewOpenerScreen({super.key, required this.viewId});

  final int viewId;

  @override
  ConsumerState<ViewOpenerScreen> createState() => _ViewOpenerScreenState();
}

class _ViewOpenerScreenState extends ConsumerState<ViewOpenerScreen> {
  bool _left = false;

  /// Its tab was hidden after it left.
  bool _hidden = false;

  /// A Tablero and a report open on other tabs of the shell, so this page stays
  /// behind on its own, hidden with its tickers off. When the user comes back
  /// to the tab, the list takes its place.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (!_left) return;
    if (!shown) {
      _hidden = true;
    } else if (_hidden) {
      _hidden = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Router.neglect(context, () => context.go(analyticsViewsPath));
      });
    }
  }

  void _leave(Uri target) {
    if (_left) return;
    _left = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A drill-down and Cliente 360 are pages of their own, over the shell:
      // each takes this page's place on the list, so Back and its arrow return
      // there (#646). `go` would leave nothing under it. A pasted address has
      // no list underneath, and the other two are tabs of the shell.
      final overList =
          (target.path == analyticsDetailPath ||
              target.path.startsWith('$analyticsCustomersPath/')) &&
          topPageWasPushed(context);
      final address = target.toString();
      Router.neglect(
        context,
        () => overList ? context.pushReplacement(address) : context.go(address),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final opener = ref.watch(viewOpenerProvider(widget.viewId));
    // The name, when the list is already loaded; the run does not carry it.
    final view = ref
        .watch(savedViewsProvider)
        .value
        ?.where((v) => v.id == widget.viewId)
        .firstOrNull;
    final name = view?.name;
    final mine =
        view != null && view.owner == ref.watch(savedViewsUserIdProvider);

    if (opener case AsyncData(:final value)) _leave(value);

    if (opener case AsyncError(:final error)) {
      final appError = toAppError(error);
      final back = OutlinedButton(
        key: const Key('view_opener_back'),
        onPressed: () => context.go(analyticsViewsPath),
        child: Text(l10n.savedViewBackToList),
      );
      return Padding(
        key: const Key('view_opener_error'),
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.fieldGapVertical,
          children: [
            if (appError is NotFoundError)
              Text(
                l10n.savedViewGone,
                key: const Key('view_opener_gone'),
                style: Theme.of(context).textTheme.titleMedium,
              )
            else
              ErrorBanner(error: appError),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [
                back,
                if (mine && appError is! NotFoundError) ...[
                  OutlinedButton(
                    key: const Key('view_opener_edit'),
                    onPressed: () async {
                      if (await editSavedView(context, view)) {
                        ref.invalidate(viewOpenerProvider(widget.viewId));
                      }
                    },
                    child: Text(l10n.editButton),
                  ),
                  OutlinedButton(
                    key: const Key('view_opener_delete'),
                    onPressed: () async {
                      if (await deleteSavedView(context, ref, view) &&
                          context.mounted) {
                        context.go(analyticsViewsPath);
                      }
                    },
                    child: Text(l10n.deleteButton),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return Center(
      key: const Key('view_opener_loading'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing.fieldGapVertical,
        children: [
          const CircularProgressIndicator(),
          Text(
            name == null
                ? l10n.savedViewOpeningGeneric
                : l10n.savedViewOpening(name),
          ),
        ],
      ),
    );
  }
}
