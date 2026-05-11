import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';

import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/scan/scan_cubit.dart';
import 'package:rider_app/cubit/scan/scan_state.dart';
import 'package:rider_app/features/trips/active_trip_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final MobileScannerController _controller;

  bool _handled = false;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanCubit>().ready();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;

    final raw = capture.barcodes.firstOrNull?.rawValue?.trim();

    if (raw == null || raw.isEmpty) return;

    _handled = true;

    await context.read<ScanCubit>().process(raw);

    Future.delayed(const Duration(seconds: 2), () {
      _handled = false;
    });
  }

  Future<void> _showConfirmDialog(ScanPreview state) async {
    if (_dialogOpen) return;

    _dialogOpen = true;

    await _controller.stop();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _ConfirmSheet(state: state);
      },
    );

    _dialogOpen = false;

    if (!mounted) return;

    if (confirmed == true) {
      await context.read<ScanCubit>().confirmPayment();
    } else {
      context.read<ScanCubit>().reset();
      await _controller.start();
    }
  }

Future<void> _handleSuccess(ScanSuccess state) async {
  HapticFeedback.lightImpact();

  await Future.delayed(const Duration(milliseconds: 800));

  if (!mounted) return;

  context.pushReplacementNamed(
    AppRoutes.activeTrip,
    arguments: ActiveTripArgs(
      historyId: state.historyId,
      fare: state.fare,
      balanceAfter: state.balance,
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
      listener: (context, state) async {
        if (state is ScanPreview) {
          await _showConfirmDialog(state);
        }

        if (state is ScanError) {
          HapticFeedback.heavyImpact();

          context.read<FlashCubit>().error(state.message);

          await _controller.start();

          context.read<ScanCubit>().ready();
        }

        if (state is ScanSuccess) {
          HapticFeedback.mediumImpact();

          context.read<FlashCubit>().success(state.message);

          await _handleSuccess(state);
        }
      },
      builder: (context, state) {
        final isScanning = state is ScanScanning;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
              ),

              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _CircleButton(
                            icon: Icons.close_rounded,
                            onTap: () => Navigator.pop(context),
                          ),

                          const Spacer(),

                          _CircleButton(
                            icon: Icons.flash_on_rounded,
                            onTap: () async {
                              await _controller.toggleTorch();
                              context.read<ScanCubit>().toggleTorch();
                            },
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    _ScannerFrame(isScanning: isScanning),

                    const Spacer(),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            isScanning
                                ? 'Processing trip...'
                                : 'Align QR inside frame',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            isScanning
                                ? 'Please wait'
                                : 'Trip payment will appear before charging',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),
                  ],
                ),
              ),

              if (isScanning)
                Container(
                  color: Colors.black.withOpacity(0.65),
                  child: const Center(
                    child: _LoadingCard(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ScannerFrame extends StatelessWidget {
  const _ScannerFrame({
    required this.isScanning,
  });

  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.72;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isScanning ? Colors.orange : Colors.greenAccent,
          width: 3,
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),

          SizedBox(height: 16),

          Text(
            'Processing...',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.state,
  });

  final ScanPreview state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            const SizedBox(height: 24),

            const Icon(
              Icons.directions_bus_rounded,
              color: Colors.greenAccent,
              size: 42,
            ),

            const SizedBox(height: 16),

            const Text(
              'Confirm Payment',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              state.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
              ),
            ),

            const SizedBox(height: 24),

            _InfoTile(
              label: 'Trip ID',
              value: '#${state.tripId}',
            ),

            _InfoTile(
              label: 'Fare',
              value: '${state.fare.toStringAsFixed(2)} EGP',
            ),

            _InfoTile(
              label: 'Balance After',
              value: '${state.balance.toStringAsFixed(2)} EGP',
            ),

            const SizedBox(height: 28),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      side: BorderSide(
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: Colors.greenAccent.shade400,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text(
                      'Pay Now',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
            ),
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}