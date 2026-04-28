import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/homeSections/home_content.dart';
import 'package:rider_app/core/ui_constants.dart';

class HomeTab extends StatelessWidget {
  final ScrollController scrollController;

  const HomeTab({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
     final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthRestoring || state is AuthLoading) {
              return const Center(
                child: SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    backgroundColor: Colors.black12,
                  ),
                ),
              );
            }

            if (state is! AuthSuccess) return const SizedBox.shrink();

            return SingleChildScrollView(
              controller: scrollController,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: HomeContent(user: state.user),
              ),
            );
          },
        ),
      ),
    );
  }
}