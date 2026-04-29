import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en'));

  static const _key = 'app_locale';

  static const supportedLocales = ['en', 'ar'];

  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);

    if (code == null) return;

    if (supportedLocales.contains(code)) {
      emit(Locale(code));
    } else {
      // fallback safety
      emit(const Locale('en'));
    }
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, locale.languageCode);

    emit(locale);
  }
}