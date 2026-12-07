import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app's theme mode and remembers it between launches.
///
/// Until the user taps the toggle, the app follows the phone's setting
/// ([ThemeMode.system]).
class ThemeCubit extends Cubit<ThemeMode> {
  static const _key = 'theme_mode';

  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(_read(_prefs));

  static ThemeMode _read(SharedPreferences prefs) {
    switch (prefs.getString(_key)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Switches to the opposite of what is currently on screen.
  void toggle(Brightness current) {
    setMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
  }

  void setMode(ThemeMode mode) {
    emit(mode);
    _prefs.setString(_key, mode.name);
  }
}
