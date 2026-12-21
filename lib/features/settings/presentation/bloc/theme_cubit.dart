import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/settings_repository.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._repository) : super(ThemeMode.light);

  final SettingsRepository _repository;

  Future<void> loadTheme() async {
    final mode = await _repository.loadThemeMode();
    emit(mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repository.saveThemeMode(mode);
    emit(mode);
  }

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
