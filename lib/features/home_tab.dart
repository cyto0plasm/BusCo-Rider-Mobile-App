import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/home/home_bootstrap_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/features/homeSections/home_content.dart';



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

  _controller.addListener(() {
    if (!_controller.hasClients) return;
    final cubit = context.read<BottomBarVisibilityCubit>();
    final direction = _controller.position.userScrollDirection;
    if (direction == ScrollDirection.reverse) {
      cubit.hide();
    } else {
      cubit.show();
    }
  });

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (!mounted) return;
    try {
      context.read<HomeBootstrapCubit>().load();
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) context.read<HomeBootstrapCubit>().load();
    }
  });
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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