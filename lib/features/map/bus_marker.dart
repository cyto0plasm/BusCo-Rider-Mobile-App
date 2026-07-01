import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/models/nearby_bus_model.dart';

/// A map pin for a single [NearbyBus].
///
/// Live buses show a pulsing green dot; stale buses render in grey.
/// Tapping calls [onTap]; [isSelected] scales the marker up slightly.
class BusMarker extends StatefulWidget {
  const BusMarker({
    super.key,
    required this.bus,
    required this.cs,
    required this.onTap,
    this.isSelected = false,
  });

  final NearbyBus bus;
  final ColorScheme cs;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  State<BusMarker> createState() => _BusMarkerState();
}

class _BusMarkerState extends State<BusMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (!widget.bus.isStale) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(BusMarker old) {
    super.didUpdateWidget(old);
    if (old.bus.isStale != widget.bus.isStale) {
      widget.bus.isStale ? _pulse.stop() : _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.bus.isStale
        ? Colors.grey.shade500
        : widget.cs.primary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: widget.isSelected ? 1.2 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Pin(bus: widget.bus, color: color, pulse: _pulse),
            const SizedBox(height: 2),
            _LineLabel(line: widget.bus.lineLabel, color: color),

          ],
        ),
      ),
    );
  }
}

// ── Pin circle ─────────────────────────────────────────────────────────────────

class _Pin extends StatelessWidget {
  const _Pin({
    required this.bus,
    required this.color,
    required this.pulse,
  });

  final NearbyBus bus;
  final Color color;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        if (!bus.isStale)
          Positioned(
            right: -1,
            top: -1,
            child: AnimatedBuilder(
              animation: pulse,
              builder: (_, __) => Transform.scale(
                scale: 0.85 + (pulse.value * 0.15),
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.shade400,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Line label ─────────────────────────────────────────────────────────────────

class _LineLabel extends StatelessWidget {
  const _LineLabel({required this.line, required this.color});

  final String line;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 54),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 3),
        ],
      ),
      child: Text(
        line,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}