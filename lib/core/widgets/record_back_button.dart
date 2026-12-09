import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

/// Pops the current page when one is underneath, otherwise goes to
/// [fallback]. `maybePop`, as `BackButton` does, so a page's own pop guard
/// (unsaved changes) still gets its say.
void backToList(BuildContext context, String fallback) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.maybePop();
    return;
  }
  GoRouter.maybeOf(context)?.go(fallback);
}
