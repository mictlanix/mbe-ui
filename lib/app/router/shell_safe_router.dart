import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// A [GoRouter] that refuses a `push` which would clone the shell (#450).
///
/// A shell tab's route is reached with `go`, never with a `push` from outside
/// the shell. go_router builds a pushed address's whole match chain; when the
/// target sits in a shell but the stack's top is not that shell (a record page
/// pushed over it, say), it puts a second copy of the shell on the root
/// navigator. Its page keys collide with the first copy's and the navigator
/// stays broken until a reload (#426).
///
/// Debug builds and tests throw at once, naming the address and the fix.
/// Release builds fall back to `go`, so a missed case lands on the tab.
/// Pushing a record, or a route nested in the tab already showing, is
/// unaffected.
class ShellSafeGoRouter extends GoRouter {
  ShellSafeGoRouter._(
    this._config, {
    super.initialLocation,
    super.refreshListenable,
  }) : super.routingConfig(routingConfig: _config);

  factory ShellSafeGoRouter({
    required List<RouteBase> routes,
    GoRouterRedirect? redirect,
    String? initialLocation,
    Listenable? refreshListenable,
  }) => ShellSafeGoRouter._(
    ValueNotifier(
      RoutingConfig(routes: routes, redirect: redirect ?? (_, _) => null),
    ),
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
  );

  final ValueNotifier<RoutingConfig> _config;

  /// Whether pushing [location] onto the current stack would clone a shell:
  /// the target's top-level match is a shell, and the stack's top is not that
  /// same shell (go_router's `RouteMatchList.push` nests only in that case).
  @visibleForTesting
  bool pushClonesShell(String location) {
    final target = configuration.findMatch(Uri.parse(location));
    if (target.isError || target.matches.isEmpty) return false;
    final targetTop = target.matches.last;
    if (targetTop is! ShellRouteMatch) return false;
    final current = routerDelegate.currentConfiguration.matches;
    return current.isEmpty || current.last.route != targetTop.route;
  }

  /// Throws in debug builds; returns true in release, where the caller goes
  /// to [location] instead.
  bool _refuse(String method, String location) {
    if (!pushClonesShell(location)) return false;
    final message =
        '$method("$location") would put a second copy of the shell on the '
        'navigator: "$location" is a shell tab and the current page is '
        'outside the shell. Use go("$location") instead (#426, #450).';
    if (kDebugMode) throw FlutterError(message);
    debugPrint(message);
    go(location);
    return true;
  }

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) {
    if (_refuse('push', location)) return Future<T?>.value();
    return super.push<T>(location, extra: extra);
  }

  @override
  Future<T?> pushReplacement<T extends Object?>(
    String location, {
    Object? extra,
  }) {
    if (_refuse('pushReplacement', location)) return Future<T?>.value();
    return super.pushReplacement<T>(location, extra: extra);
  }

  @override
  void dispose() {
    super.dispose();
    _config.dispose();
  }
}
