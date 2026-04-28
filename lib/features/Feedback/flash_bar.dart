import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';

class FlashBar extends StatelessWidget {
  final Widget child;
  const FlashBar({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 20,
          right: 20,
          child: BlocBuilder<FlashCubit, FlashState>(
            builder: (context, state) {
              return AnimatedSlide(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                offset: state.visible ? Offset.zero : const Offset(0, -1.4),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 280),
                  opacity: state.visible ? 1.0 : 0.0,
                  child: state.visible
                      ? _FlashContent(state: state)
                      : const SizedBox.shrink(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FlashContent extends StatelessWidget {
  final FlashState state;
  const _FlashContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final config = _FlashConfig.from(state.type, colors);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: config.accent.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.4 : 0.15),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: config.accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                config.icon,
                color: config.accent,
                size: 16,
              ),
            ),

            const SizedBox(width: 10),

            // Message
            Expanded(
              child: Text(
                state.message,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            if (state.count > 1) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: config.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${state.count}×',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: config.accent,
                  ),
                ),
              ),
            ],

            const SizedBox(width: 8),

            GestureDetector(
              onTap: () => context.read<FlashCubit>().hide(),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashConfig {
  final Color accent;
  final IconData icon;

  const _FlashConfig({required this.accent, required this.icon});

  factory _FlashConfig.from(FlashType type, ColorScheme colors) {
    return switch (type) {
      FlashType.success => _FlashConfig(
          accent: colors.primary,
          icon: Icons.check_circle_rounded,
        ),
      FlashType.error => _FlashConfig(
          accent: colors.error,
          icon: Icons.warning_rounded,
        ),
      FlashType.info => _FlashConfig(
          accent: colors.secondary,
          icon: Icons.info_rounded,
        ),
    };
  }
}