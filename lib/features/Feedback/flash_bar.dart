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
    final config = _FlashConfig.from(state.type);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          // Dark pill background
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: config.accentColor.withOpacity(0.25),
            width: 1,
          ),
          boxShadow: [
            // Colored glow under the pill
            BoxShadow(
              color: config.accentColor.withOpacity(0.18),
              blurRadius: 20,
              spreadRadius: -2,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.55),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Colored icon pill
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: config.accentColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  config.icon,
                  color: config.accentColor,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Message
            Expanded(
              child: Text(
                state.message,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFEDEDED),
                  letterSpacing: 0.1,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Count badge
            if (state.count > 1) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: config.accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${state.count}×',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: config.accentColor,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],

            const SizedBox(width: 8),

            // Close button
            GestureDetector(
              onTap: () => context.read<FlashCubit>().hide(),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: Colors.white.withOpacity(0.45),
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
  final Color accentColor;
  final IconData icon;

  const _FlashConfig({required this.accentColor, required this.icon});

  factory _FlashConfig.from(FlashType type) {
    return switch (type) {
      FlashType.success => const _FlashConfig(
          accentColor: Color(0xFF00E096), 
          icon: Icons.check_circle_rounded,
        ),
      FlashType.error => const _FlashConfig(
          accentColor: Color(0xFFFF4C6A), 
          icon: Icons.warning_rounded,
        ),
      FlashType.info => const _FlashConfig(
          accentColor: Color(0xFF4DA8FF), 
          icon: Icons.info_rounded,
        ),
    };
  }
}