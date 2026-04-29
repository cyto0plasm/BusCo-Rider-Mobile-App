import 'package:flutter_bloc/flutter_bloc.dart';

class BottomBarVisibilityCubit extends Cubit<bool> {
  BottomBarVisibilityCubit() : super(true);

  void show() => emit(true);
  void hide() => emit(false);
}