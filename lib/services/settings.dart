import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-device app settings (currently the reading text size), persisted with
/// SharedPreferences and applied live at the app root.
class AppSettings extends ChangeNotifier {
  static const _key = 'jl_text_scale';
  double textScale = 1.0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    textScale = prefs.getDouble(_key) ?? 1.0;
    notifyListeners();
  }

  Future<void> setTextScale(double value) async {
    textScale = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, value);
  }
}

final appSettings = AppSettings();
