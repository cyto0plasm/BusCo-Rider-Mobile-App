import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:rider_app/models/active_trip_model.dart';
import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/models/route_preview_model.dart';

import 'bus_marker.dart';

class MapLayers extends StatelessWidget {
  const MapLayers({
    super.key,
    required this.userLatLng,
    required this.buses,
    required this.selectedBusId,
    required this.cs,
    required this.onBusTap,
    required this.radiusMeters,
    this.activeTrip,
    this.selectedRouteStops = const [],
  });

  final LatLng? userLatLng;
  final List<NearbyBus> buses;
  final int? selectedBusId;
  final ColorScheme cs;
  final ValueChanged<NearbyBus> onBusTap;
  final double radiusMeters;
  final ActiveTripModel? activeTrip;

  /// Route stops for a selected (not-yet-boarded) nearby bus, fetched via
  /// get_route_stops. Draws a preview polyline distinct from the
  /// active-trip route line.
  final List<RoutePreviewStop> selectedRouteStops;

  List<RouteStopModel> get _locatedStops =>
      (activeTrip?.stops ?? const [])
          .where((s) => s.hasLocation)
          .toList()
        ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

  List<RoutePreviewStop> get _locatedPreviewStops =>
      selectedRouteStops.where((s) => s.hasLocation).toList()
        ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

  Color _stopColor(String status) {
    switch (status) {
      case 'PASSED':
        return Colors.grey.shade400;
      case 'CURRENT':
        return Colors.orange.shade600;
      default:
        return cs.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripStops = _locatedStops;
    final routePoints = tripStops.map((s) => LatLng(s.lat!, s.lng!)).toList();

    final previewStops = _locatedPreviewStops;
    final previewPoints = previewStops.map((s) => LatLng(s.lat!, s.lng!)).toList();

    return Stack(
      children: [
        TileLayer(
          urlTemplate:
              'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=zTrnS0uMSmoHKVp7qP3j',
          userAgentPackageName: 'com.busco.rider',
        ),

        if (userLatLng != null && activeTrip == null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: userLatLng!,
                radius: radiusMeters,
                useRadiusInMeter: true,
                color: cs.primary.withValues(alpha: 0.06),
                borderColor: cs.primary.withValues(alpha: 0.2),
                borderStrokeWidth: 1.5,
              ),
            ],
          ),

        // Preview route line for a selected nearby bus (not yet boarded)
        if (activeTrip == null && previewPoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: previewPoints,
                strokeWidth: 3.5,
                color: cs.primary.withValues(alpha: 0.5),
                pattern: const StrokePattern.dotted(),
              ),
            ],
          ),

        // Active-trip route line
        if (routePoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: routePoints,
                strokeWidth: 4,
                color: cs.primary.withValues(alpha: 0.85),
              ),
            ],
          ),

        CurrentLocationLayer(
          alignPositionOnUpdate: AlignOnUpdate.never,
          alignDirectionOnUpdate: AlignOnUpdate.never,
          style: LocationMarkerStyle(
            marker: const DefaultLocationMarker(
              color: Colors.blue,
              child: Icon(Icons.navigation_rounded, color: Colors.white, size: 16),
            ),
           markerSize: const Size(28, 28),
            accuracyCircleColor: Colors.blue.withValues(alpha: 0.08),
            headingSectorColor: Colors.blue.withValues(alpha: 0.4),
            markerDirection: MarkerDirection.heading,
          ),
        ),

        if (activeTrip != null && activeTrip!.hasBusLocation)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(activeTrip!.busGpsLat!, activeTrip!.busGpsLng!),
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: const Icon(Icons.directions_bus_rounded, size: 12, color: Colors.white),

                ),
              ),
            ],
          ),

        if (tripStops.isNotEmpty)
          MarkerLayer(
            markers: tripStops.map((stop) {
              final color = _stopColor(stop.status);
              final isCurrent = stop.status == 'CURRENT';
              return Marker(
                point: LatLng(stop.lat!, stop.lng!),
                width: isCurrent ? 26 : 18,
                height: isCurrent ? 26 : 18,
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                  child: stop.status == 'PASSED'
                      ? const Icon(Icons.check, size: 11, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),

        // Preview station markers for a selected nearby bus
        if (activeTrip == null && previewStops.isNotEmpty)
          MarkerLayer(
            markers: previewStops.map((stop) {
              return Marker(
                point: LatLng(stop.lat!, stop.lng!),
                width: 14,
                height: 14,
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.primary.withValues(alpha: 0.6), width: 2),
                  ),
                ),
              );
            }).toList(),
          ),

        if (buses.isNotEmpty)
          MarkerLayer(
            markers: buses.map((bus) {
              return Marker(
                point: LatLng(bus.gpsLat, bus.gpsLng),
                width: 46,
                height: 56,
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  onTap: () => onBusTap(bus),
                  child: _BusDropPin(
                    bus: bus,
                    cs: cs,
                    isSelected: selectedBusId == bus.busId,
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _BusDropPin extends StatelessWidget {
  const _BusDropPin({
    required this.bus,
    required this.cs,
    required this.isSelected,
  });

  final NearbyBus bus;
  final ColorScheme cs;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final Color color = bus.isStale
        ? Colors.grey.shade500
        : cs.primary;

    return AnimatedScale(
      scale: isSelected ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: Colors.white,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.22),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isSelected)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withOpacity(.28),
                    width: 3,
                  ),
                ),
              ),

            const Icon(
              Icons.directions_bus_filled_rounded,
              color: Colors.white,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}
class _DropPinPainter extends CustomPainter {
  _DropPinPainter({required this.color, required this.isSelected});

  final Color color;
  final bool isSelected;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;
    final centerX = w / 2;
    final centerY = r;

    final path = ui.Path()
      ..moveTo(centerX, h)
      ..quadraticBezierTo(centerX - r, centerY + r * 0.5, centerX - r, centerY)
      ..arcToPoint(
        Offset(centerX + r, centerY),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..quadraticBezierTo(centerX + r, centerY + r * 0.5, centerX, h)
      ..close();

   final shadowPaint = Paint()
  ..color = Colors.black.withValues(alpha: 0.18)
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
canvas.drawPath(path.shift(const Offset(0, 1)), shadowPaint);

canvas.drawPath(path, Paint()..color = color);

final borderPaint = Paint()
  ..color = Colors.white
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.5;
canvas.drawPath(path, borderPaint);

    if (isSelected) {
      canvas.drawCircle(
        Offset(centerX, centerY),
        r + 3,
        Paint()
          ..color = color.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DropPinPainter old) =>
      old.color != color || old.isSelected != isSelected;
}