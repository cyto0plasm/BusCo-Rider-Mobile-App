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
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          child: BlocBuilder<FlashCubit, FlashState>(
            builder: (context, state) {
              return AnimatedSlide(
                duration: const Duration(milliseconds: 420),
                curve: state.visible ? Curves.easeOutBack : Curves.easeInCubic,
                offset: state.visible ? Offset.zero : const Offset(0, -1.6),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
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

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < -100) {
          context.read<FlashCubit>().hide();
        }
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? colors.surface
                : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: config.accent.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: config.accent.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black
                    .withOpacity(theme.brightness == Brightness.dark ? 0.35 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ProgressBar(
                accent: config.accent,
                durationMs: state.durationMs,
                key: ValueKey('${state.message}_${state.count}'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                child: Row(
                  children: [
                    Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                        color: config.accent.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(config.icon, color: config.accent, size: 17),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.message,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (state.count > 1) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: config.accent.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${state.count}x',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: config.accent,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => context.read<FlashCubit>().hide(),
                      child: Container(
                        width: 26, height: 26,
                        decoration: BoxDecoration(
                          color: colors.onSurface.withOpacity(0.07),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close_rounded, size: 14,
                            color: colors.onSurface.withOpacity(0.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatefulWidget {
  final Color accent;
  final int durationMs;
  const _ProgressBar({required this.accent, required this.durationMs, super.key});

  @override
  State<_ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<_ProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.durationMs),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => LinearProgressIndicator(
        value: 1.0 - _ctrl.value,
        minHeight: 3,
        backgroundColor: widget.accent.withOpacity(0.1),
        valueColor: AlwaysStoppedAnimation(widget.accent.withOpacity(0.5)),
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
      FlashType.success => _FlashConfig(accent: colors.primary, icon: Icons.check_circle_rounded),
      FlashType.error   => _FlashConfig(accent: colors.error,   icon: Icons.warning_rounded),
      FlashType.info    => _FlashConfig(accent: colors.secondary, icon: Icons.info_rounded),
    };
  }
}