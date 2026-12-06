import 'package:material_ui/material_ui.dart';

import 'app_state.dart';

/// InheritedNotifier wrapper exposing [AppState] throughout the widget tree
/// without requiring third-party state packages.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in widget tree.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<AppScope>();
    final scope = element?.widget as AppScope?;
    assert(scope != null, 'No AppScope found in widget tree.');
    return scope!.notifier!;
  }
}
