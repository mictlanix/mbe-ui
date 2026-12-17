import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's root `ScaffoldMessenger` key, passed to `MaterialApp.router`, so
/// code with no `BuildContext` (such as a background export tracker, spec 085)
/// can show a `SnackBar` whatever screen is on display.
final appMessengerKeyProvider = Provider<GlobalKey<ScaffoldMessengerState>>(
  (ref) => GlobalKey<ScaffoldMessengerState>(),
);
