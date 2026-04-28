import 'package:flutter_bloc/flutter_bloc.dart';

enum NavTab { home, tickets,  trips, profile }

class NavCubit extends Cubit<NavTab> {
  NavCubit() : super(NavTab.home);

  void goTo(NavTab tab) => emit(tab);
}