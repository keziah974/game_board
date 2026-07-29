import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_model.dart';

/// Gère le thème actif de l'application et le persiste
/// dans les SharedPreferences (clé : 'selected_theme').
class ThemeCubit extends Cubit<AppThemeType> {
  ThemeCubit() : super(AppThemeType.cyber) {
    _restoreTheme();
  }

  static const String _prefsKey = 'selected_theme';

  Future<void> _restoreTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved == null) return;
    final restored = AppThemeType.values.where((t) => t.name == saved);
    if (restored.isNotEmpty) {
      emit(restored.first);
    }
  }

  Future<void> switchTheme(AppThemeType type) async {
    emit(type);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, type.name);
  }
}
