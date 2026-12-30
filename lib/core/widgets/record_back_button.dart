import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/navigation/browser_history.dart';

/// The AppBar back arrow of a record page that lives outside the shell
/// (#392). Pushed from its list, it pops back to it. Opened directly, by a
/// reload or a shared link, there is nothing underneath to pop, and an
/// `AppBar` would imply no back button at all, so this one goes to
/// [fallback], the record's list.
class RecordBackButton extends StatelessWidget {
  const RecordBackButton({super.key, required this.fallback});

  /// Where the arrow leads when there is no page to pop back to.
  final String fallback;

  @override
  Widget build(BuildContext context) => BackButton(
    key: const Key('record_back_button'),
    onPressed: () => backToList(context, fallback),
  );
}

/// Steps the browser back one entry; `false` off the web. Swapped in tests.
@visibleForTesting
bool Function() historyBack = platformHistoryBack;

/// Pops the current page when one is underneath, otherwise goes to
/// [fallback]. `maybePop`, as `BackButton` does, so a page's own pop guard
/// (unsaved changes) still gets its say.
///
/// On the web, a page opened with `push` is left through the browser's
/// history instead (#335). Its push added a browser entry; popping in the app
/// would add another for the page underneath, so the browser's back button
/// would then reopen the page just left. Stepping back lands on that page's
/// own entry, and go_router rebuilds the stack from it. The push's result is
/// completed first, as a pop would, so a list waiting on it still refreshes.
void backToList(BuildContext context, String fallback) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    final pushed = _pushedTop(context);
    final guarded =
        ModalRoute.of(context)?.popDisposition == RoutePopDisposition.doNotPop;
    if (pushed != null && !guarded && historyBack()) {
      if (!pushed.completer.isCompleted) pushed.complete();
      return;
    }
    navigator.maybePop();
    return;
  }
  GoRouter.maybeOf(context)?.go(fallback);
}

/// Whether the top page was opened with `push`, so a page is underneath.
bool topPageWasPushed(BuildContext context) => _pushedTop(context) != null;

/// The top page's match when it was opened with `push`, else `null`.
ImperativeRouteMatch? _pushedTop(BuildContext context) {
  final matches = GoRouter.maybeOf(
    context,
  )?.routerDelegate.currentConfiguration.matches;
  if (matches == null || matches.isEmpty) return null;
  RouteMatchBase top = matches.last;
  while (top is ShellRouteMatch && top.matches.isNotEmpty) {
    top = top.matches.last;
  }
  return top is ImperativeRouteMatch ? top : null;
}
