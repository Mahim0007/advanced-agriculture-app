import 'package:flutter/material.dart';

import '../data/farm_repository.dart';

class AppController extends ChangeNotifier {
  AppController({required this.repository, required this.firebaseEnabled});

  final FarmRepository repository;
  final bool firebaseEnabled;
  final String farmId = 'demo-greenhouse';

  ThemeMode _themeMode = ThemeMode.system;
  bool _notifications = true;

  ThemeMode get themeMode => _themeMode;

  bool get notifications => _notifications;

  void setThemeMode(ThemeMode value) {
    _themeMode = value;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notifications = value;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    required AppController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
