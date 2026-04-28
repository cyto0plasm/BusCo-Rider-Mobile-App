import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TextScaleCubit extends Cubit<double> {
  TextScaleCubit() : super(1.0);

  static const _key = 'text_scale';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    emit(prefs.getDouble(_key) ?? 1.0);
  }

  Future<void> setScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, scale);
    emit(scale);
  }
}