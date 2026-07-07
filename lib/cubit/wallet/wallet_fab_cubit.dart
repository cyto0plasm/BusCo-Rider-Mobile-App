import 'package:flutter_bloc/flutter_bloc.dart';

class WalletFabCubit extends Cubit<bool> {
  WalletFabCubit() : super(false);
  void show() => emit(true);
  void hide() => emit(false);
}