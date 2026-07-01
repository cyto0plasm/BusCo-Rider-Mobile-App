import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:latlong2/latlong.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/location/location_state.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';
import 'package:rider_app/features/map/active_trip_sheet.dart';
import 'package:rider_app/models/active_trip_model.dart';
import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/models/route_preview_model.dart';
import 'package:rider_app/repositories/bus_repo.dart';

import 'bus_bottom_sheet.dart';
import 'filter_row.dart';
import 'glass_app_bar.dart';
import 'map_layers.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.initialBus});

  final NearbyBus? initialBus;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  NearbyBus? _selectedBus;
  Timer? _pollTimer;
  bool _liveOnly = false;
  final Set<String> _lineFilters = {};

  static const double _detailSheetHeight = 230;
  static const double _listSheetHeight = 155;
  static const double _activeTripSheetHeight = 300;
  static const _defaultZoom = 15.5;
  static const _fallbackCenter = LatLng(31.2001, 29.9187);
  static const _radiusMeters = 2000.0;

  List<NearbyBus> _filtered(List<NearbyBus> all) {
    return all.where((b) {
      if (_liveOnly && b.isStale) return false;
      if (_lineFilters.isNotEmpty && !_lineFilters.contains(b.lineLabel)) {
  return false;
}
      return true;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loc = context.read<LocationCubit>().state;
      if (loc.lat != null && loc.lng != null) {
        _mapController.move(LatLng(loc.lat!, loc.lng!), _defaultZoom);
      }
      if (widget.initialBus != null) {
        _selectBus(widget.initialBus!);
      }
    });
    // Find out if the passenger is currently riding a bus, so the map can
    // switch into "on-trip" mode (route line + station progress) instead of
    // the generic nearby-buses view.
   context.read<LocationCubit>().refreshNearbyBuses();
context.read<ActiveTripCubit>().loadActiveTrip();

_pollTimer = Timer.periodic(
  const Duration(seconds: 10),
  (_) {
    context.read<LocationCubit>().refreshNearbyBuses();
    context.read<ActiveTripCubit>().loadActiveTrip();
  },
);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
List<RoutePreviewStop> _selectedRouteStops = [];

void _selectBus(NearbyBus bus) async {
  setState(() {
    _selectedBus = bus;
    _selectedRouteStops = [];
  });
  _mapController.move(LatLng(bus.gpsLat, bus.gpsLng), _defaultZoom);

  if (bus.routeId != null) {
    final repo = GetIt.instance<BusRepository>();
    try {
      final stops = await repo.getRouteStops(bus.routeId!);
      if (mounted && _selectedBus?.busId == bus.busId) {
        setState(() => _selectedRouteStops = stops);
      }
    } catch (e) {
      debugPrint('🔴 getRouteStops failed: $e');
    }
  }
}

void _clearSelection() => setState(() {
  _selectedBus = null;
  _selectedRouteStops = [];
});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassMapAppBar(onBack: () => Navigator.of(context).pop()),
     body: BlocConsumer<ActiveTripCubit, ActiveTripState>(
  listenWhen: (prev, curr) {
    final prevHasLoc = prev is ActiveTripLoaded && prev.trip.hasBusLocation;
    final currHasLoc = curr is ActiveTripLoaded && curr.trip.hasBusLocation;
    return !prevHasLoc && currHasLoc;
  },
  listener: (context, state) {
    if (state is ActiveTripLoaded && state.trip.hasBusLocation) {
      _mapController.move(
        LatLng(state.trip.busGpsLat!, state.trip.busGpsLng!),
        _defaultZoom,
      );
    }
  },
  builder: (context, activeTripState) {
    final ActiveTripModel? activeTrip =
        activeTripState is ActiveTripLoaded ? activeTripState.trip : null;

    

          return BlocListener<LocationCubit, LocationState>(
            listenWhen: (prev, curr) => prev.lat == null && curr.lat != null,
            listener: (_, state) => _mapController.move(
              LatLng(state.lat!, state.lng!),
              _defaultZoom,
            ),
            child: BlocBuilder<LocationCubit, LocationState>(
              buildWhen: (p, c) => p.nearbyBuses != c.nearbyBuses,
              builder: (context, state) {
                // While the passenger is on an active trip, the map focuses
                // on that trip's route/stations instead of nearby buses.
                final filtered =
                    activeTrip != null ? <NearbyBus>[] : _filtered(state.nearbyBuses);
                    debugPrint('activeTrip: $activeTrip, nearbyBuses: ${state.nearbyBuses.length}, filtered: ${filtered.length}');

                final userLatLng = state.lat != null
                    ? LatLng(state.lat!, state.lng!)
                    : null;

                final sheetHeight = activeTrip != null
                    ? _activeTripSheetHeight
                    : (_selectedBus != null
                        ? _detailSheetHeight
                        : (state.nearbyBuses.isNotEmpty ? _listSheetHeight : 0));
                final fabBottom = sheetHeight.h + 16.h;

                return Stack(
                  children: [
                    // ── Map + all layers ──────────────────────────────
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: userLatLng ?? _fallbackCenter,
                        initialZoom: userLatLng != null ? _defaultZoom : 10,
                        minZoom: 3,
                        maxZoom: 19,
                        onTap: (_, __) => _clearSelection(),
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all,
                        ),
                      ),
                      children: [
     MapLayers(
  userLatLng: userLatLng,
  buses: filtered,
  activeTrip: activeTrip,
  selectedBusId: _selectedBus?.busId,
  selectedRouteStops: _selectedRouteStops,
  cs: cs,
  onBusTap: _selectBus,
  radiusMeters: _radiusMeters,
),
                      ],
                    ),

                    // ── Filter pills (hidden while on an active trip) ──
                    if (activeTrip == null && state.nearbyBuses.isNotEmpty)
  Positioned(
    top: MediaQuery.of(context).padding.top + 8.h, // sits below notch, not glued to app bar
    left: 0,
    right: 0,
    child: FilterRow(
      allBuses: state.nearbyBuses,
      liveOnly: _liveOnly,
      lineFilters: _lineFilters,
      onLiveToggle: () =>
          setState(() => _liveOnly = !_liveOnly),
      onLineToggle: (line) => setState(() {
        _lineFilters.contains(line)
            ? _lineFilters.remove(line)
            : _lineFilters.add(line);
      }),
      cs: cs,
    ),
  ),

                    // ── Bottom sheet ──────────────────────────────────
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero,
                          ).animate(anim),
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: activeTrip != null
                            ? ActiveTripSheet(
                                key: ValueKey(
                                    'active-trip-${activeTrip.tripId}'),
                                trip: activeTrip,
                                cs: cs,
                              )
                            : _selectedBus != null
                                ? BusDetailSheet(
                                    key: ValueKey(_selectedBus!.busId),
                                    bus: _selectedBus!,
                                    cs: cs,
                                    onDismiss: _clearSelection,
                                    onTrack: () {
                                      // TODO: navigate to trip/bus detail screen
                                    },
                                  )
                                : NearbyBusList(
                                    key: const ValueKey('bus-list'),
                                    buses: filtered,
                                    onBusTap: _selectBus,
                                    cs: cs,
                                  ),
                      ),
                    ),

                    // ── Recenter FAB ──────────────────────────────────
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      right: 16,
                      bottom: fabBottom,
                      child: FloatingActionButton.small(
                        heroTag: 'recenter',
                        onPressed: () {
                          if (userLatLng != null) {
                            _mapController.move(userLatLng, _defaultZoom);
                          }
                        },
                        backgroundColor: cs.surface,
                        foregroundColor: cs.primary,
                        elevation: 2,
                        child: const Icon(Icons.my_location_rounded),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}