import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/scan/scan_cubit.dart';
import 'package:rider_app/cubit/scan/scan_state.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const _kGreen = Color(0xFF00E5A0);
const _kAmber = Color(0xFFFFB300);
const _kSurface = Color(0xFF0F0F0F);
const _kSurface2 = Color(0xFF181818);

// ─── Screen ───────────────────────────────────────────────────────────────────

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with TickerProviderStateMixin {
  late final MobileScannerController _controller;
  late final AnimationController _beamCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _beam;
  late final Animation<double> _pulse;

  bool _handled = false;
  bool _dialogOpen = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    _beamCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _beam = CurvedAnimation(parent: _beamCtrl, curve: Curves.easeInOut);
    _pulse = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanCubit>().ready();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _beamCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;
    final raw = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (raw == null || raw.isEmpty) return;
    _handled = true;
    HapticFeedback.mediumImpact();
    await context.read<ScanCubit>().process(raw);
    Future.delayed(const Duration(seconds: 2), () => _handled = false);
  }

  Future<void> _showConfirmDialog(ScanPreview state) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    _beamCtrl.stop();
    await _controller.stop();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ConfirmSheet(state: state),
    );

    _dialogOpen = false;
    if (!mounted) return;

    _beamCtrl.repeat(reverse: true);

    if (confirmed == true) {
      await context.read<ScanCubit>().confirmPayment();
    } else {
      context.read<ScanCubit>().reset();
      await _controller.start();
    }
  }

  Future<void> _handleSuccess(ScanSuccess state) async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final cubit = context.read<ActiveTripCubit>();
    for (int i = 0; i < 3; i++) {
      await cubit.loadActiveTrip();
      if (cubit.state is ActiveTripLoaded) break;
      await Future.delayed(const Duration(milliseconds: 500));
    }

    if (!mounted) return;
    final s = cubit.state;

    if (s is ActiveTripLoaded) {
      Navigator.pushReplacementNamed(context, AppRoutes.activeTrip);
      return;
    }

    final msg = s is ActiveTripError ? s.message : 'Failed to load active trip';
    context.read<FlashCubit>().error(msg);
    context.read<ScanCubit>().ready();
    await _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
      listener: (context, state) async {
        if (state is ScanPreview) await _showConfirmDialog(state);

        if (state is ScanError) {
          HapticFeedback.heavyImpact();
          context.read<FlashCubit>().error(state.message);
          await _controller.start();
          context.read<ScanCubit>().ready();
        }

        if (state is ScanSuccess) {
          HapticFeedback.mediumImpact();
          context.read<FlashCubit>().success('Payment confirmed');
          await _handleSuccess(state);
        }
      },
      builder: (context, state) {
        final isScanning = state is ScanScanning;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              MobileScanner(controller: _controller, onDetect: _onDetect),

              // gradient vignette
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.72),
                      Colors.black.withOpacity(0.08),
                      Colors.black.withOpacity(0.85),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    _TopBar(
                      torchOn: _torchOn,
                      onClose: () => Navigator.pop(context),
                      onTorch: () async {
                        await _controller.toggleTorch();
                        context.read<ScanCubit>().toggleTorch();
                        setState(() => _torchOn = !_torchOn);
                      },
                    ),
                    const Spacer(),
                    _ScanFrame(
                      isScanning: isScanning,
                      beam: _beam,
                      pulse: _pulse,
                    ),
                    const Spacer(),
                    _Hint(isScanning: isScanning),
                    const SizedBox(height: 64),
                  ],
                ),
              ),

              if (isScanning)
                Container(
                  color: Colors.black.withOpacity(0.6),
                  child: const Center(child: _ProcessingCard()),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Top Bar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.torchOn,
    required this.onClose,
    required this.onTorch,
  });

  final bool torchOn;
  final VoidCallback onClose;
  final VoidCallback onTorch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _GlassBtn(icon: Icons.close_rounded, onTap: onClose),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.directions_bus_rounded,
                    size: 14, color: Colors.white.withOpacity(0.85)),
                const SizedBox(width: 6),
                Text(
                  'Bus Payment',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _GlassBtn(
            icon: torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            onTap: onTorch,
            glowColor: torchOn ? _kAmber : null,
          ),
        ],
      ),
    );
  }
}

class _GlassBtn extends StatelessWidget {
  const _GlassBtn({
    required this.icon,
    required this.onTap,
    this.glowColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final active = glowColor != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: active
              ? glowColor!.withOpacity(0.18)
              : Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? glowColor!.withOpacity(0.55)
                : Colors.white.withOpacity(0.12),
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: glowColor!.withOpacity(0.35),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: active ? glowColor : Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

// ─── Scanner Frame ────────────────────────────────────────────────────────────

class _ScanFrame extends StatelessWidget {
  const _ScanFrame({
    required this.isScanning,
    required this.beam,
    required this.pulse,
  });

  final bool isScanning;
  final Animation<double> beam;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.72;
    final color = isScanning ? _kAmber : _kGreen;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // corner brackets
          CustomPaint(
            size: Size(size, size),
            painter: _BracketPainter(color: color),
          ),

          // sweep beam
          if (!isScanning)
            AnimatedBuilder(
              animation: beam,
              builder: (_, __) => Positioned(
                top: beam.value * (size - 2),
                left: 14,
                right: 14,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        _kGreen.withOpacity(0.9),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _kGreen.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // scanning indicator
          if (isScanning)
            Center(
              child: AnimatedBuilder(
                animation: pulse,
                builder: (_, __) => Transform.scale(
                  scale: 0.88 + pulse.value * 0.12,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: _kAmber.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _kAmber.withOpacity(0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _kAmber.withOpacity(0.2 + pulse.value * 0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: _kAmber,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const arm = 30.0;
    const r = 12.0;

    // top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, r + arm)
        ..lineTo(0, r)
        ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
        ..lineTo(r + arm, 0),
      paint,
    );

    // top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - r - arm, 0)
        ..lineTo(size.width - r, 0)
        ..arcToPoint(Offset(size.width, r), radius: const Radius.circular(r))
        ..lineTo(size.width, r + arm),
      paint,
    );

    // bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - r - arm)
        ..lineTo(0, size.height - r)
        ..arcToPoint(
          Offset(r, size.height),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(r + arm, size.height),
      paint,
    );

    // bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - r - arm, size.height)
        ..lineTo(size.width - r, size.height)
        ..arcToPoint(
          Offset(size.width, size.height - r),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(size.width, size.height - r - arm),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.color != color;
}

// ─── Hint ─────────────────────────────────────────────────────────────────────

class _Hint extends StatelessWidget {
  const _Hint({required this.isScanning});
  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: Column(
          key: ValueKey(isScanning),
          children: [
            Text(
              isScanning ? 'Processing payment…' : 'Scan bus QR code',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isScanning
                  ? 'Hold still for a moment'
                  : "Fare preview appears before you're charged",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Processing Card ──────────────────────────────────────────────────────────

class _ProcessingCard extends StatelessWidget {
  const _ProcessingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 30),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _kGreen,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Verifying trip',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Checking your balance…',
            style: TextStyle(
              color: Colors.white.withOpacity(0.45),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Confirm Sheet ────────────────────────────────────────────────────────────

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.state});
  final ScanPreview state;

  @override
  Widget build(BuildContext context) {
    final balanceAfter = state.balance - state.fare;
    final isLow = balanceAfter < 10;

    return Container(
      decoration: const BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            const SizedBox(height: 28),

            // route + bus badges
            if (state.numberLine != null || state.numberBus != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (state.numberLine != null) _LineBadge(state.numberLine!),
                    if (state.numberLine != null && state.numberBus != null)
                      const SizedBox(width: 8),
                    if (state.numberBus != null)
                      Text(
                        state.numberBus!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),

            // fare hero
            Text(
              state.fare.toStringAsFixed(2),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 58,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -2.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Egyptian Pounds',
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 13,
                letterSpacing: 0.6,
              ),
            ),

            const SizedBox(height: 28),

            // balance widget
            _BalanceWidget(
              before: state.balance,
              after: balanceAfter,
              isLow: isLow,
            ),

            const SizedBox(height: 20),

            // low balance warning
            if (isLow)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 13,
                        color: _kAmber.withOpacity(0.85)),
                    const SizedBox(width: 5),
                    Text(
                      'Balance will be low after this trip — consider topping up',
                      style: TextStyle(
                        color: _kAmber.withOpacity(0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

            // buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.1)),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.65),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: _kGreen,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Pay & Board',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LineBadge extends StatelessWidget {
  const _LineBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _kGreen.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kGreen.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _kGreen,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _BalanceWidget extends StatelessWidget {
  const _BalanceWidget({
    required this.before,
    required this.after,
    required this.isLow,
  });

  final double before;
  final double after;
  final bool isLow;

  @override
  Widget build(BuildContext context) {
    final barColor = isLow ? _kAmber : _kGreen;
    final fraction =
        before > 0 ? (after / before).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kSurface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Wallet',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '${before.toStringAsFixed(2)} EGP',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 12,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.white.withOpacity(0.25),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${after.toStringAsFixed(2)} EGP',
                style: TextStyle(
                  color: barColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.0, end: fraction),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 5,
                backgroundColor: Colors.white.withOpacity(0.07),
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}