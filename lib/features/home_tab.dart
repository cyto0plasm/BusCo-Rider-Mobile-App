import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/features/homeSections/home_content.dart';
import 'package:rider_app/features/main/bottom_nav_bar.dart';
import 'package:rider_app/features/main/bottom_nav_controller.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ScrollController _controller = ScrollController();

 @override
  void initState() {
    super.initState();
    Future.microtask(() {
    context.read<LocationCubit>().loadLocation();
  });

   _controller.addListener(() {
  final cubit = context.read<BottomBarVisibilityCubit>();
  final direction = _controller.position.userScrollDirection.name;

  if (direction == "reverse") {
    cubit.hide();   // scrolling down → hide bar
  } else if (direction == "forward") {
    cubit.show();   // scrolling up → show bar
  }
});

    context.read<ProfileCubit>().loadProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor:  Theme.of(context).scaffoldBackgroundColor,

      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthRestoring || state is AuthLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is! AuthSuccess) return const SizedBox.shrink();

            return HomeContent(scrollController: _controller);
          },
        ),
      ),
    );
  }
}