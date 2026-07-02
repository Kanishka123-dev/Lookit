import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeStore {
  ThemeStore._();

  static const _key = 'isDark';
  static Box get _box => Hive.box('appBox');

  /// Seed from Hive on first access (called before runApp after Hive is open).
  static final ValueNotifier<bool> isDarkNotifier = ValueNotifier(
    Hive.box('appBox').get(_key, defaultValue: false) as bool,
  );

  static bool get isDark => isDarkNotifier.value;

  static void toggle() {
    final next = !isDarkNotifier.value;
    isDarkNotifier.value = next;
    print("Toggling theme to ${next ? "dark" : "light"}");
    _box.put(_key, next);
  }

  static void setDark(bool value) {
    isDarkNotifier.value = value;
    _box.put(_key, value);
  }
}
