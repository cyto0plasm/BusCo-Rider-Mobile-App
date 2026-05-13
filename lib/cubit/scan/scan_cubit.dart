  import 'dart:convert';

  import 'package:flutter_bloc/flutter_bloc.dart';
  import 'package:rider_app/repositories/scan_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
  import 'scan_state.dart';

  class ScanCubit extends Cubit<ScanState> {
    ScanCubit(this._repo) : super(const ScanIdle());

    final ScanRepository _repo;

    bool _locked = false;
    String? _lastRaw;
    DateTime? _lastTime;
    int? _pendingTripId;

    static const _debounce = Duration(seconds: 2);

    void ready() => emit(const ScanReady());

    void reset() {
      _locked = false;
      _pendingTripId = null;
      emit(const ScanReady());
    }

    void toggleTorch() {
      if (state is! ScanReady) return;
      final current = state as ScanReady;
      emit(ScanReady(torchEnabled: !current.torchEnabled));
    }

    Future<void> process(String raw) async {
      
      if (_locked) return;
      _locked = true;

      try {
        final value = raw.trim();
        if (value.isEmpty) return;
        if (state is ScanScanning) return;

        final now = DateTime.now();
        if (_lastRaw == value &&
            _lastTime != null &&
            now.difference(_lastTime!) < _debounce) {
          return;
        }

        final tripId = _extractTripId(value);
        if (tripId == null) {
          emit(const ScanError('Invalid QR code'));
          return;
        }

        _lastRaw = value;
        _lastTime = now;

        emit(const ScanScanning());

        final res = await _repo.previewQrScan(tripId: tripId);

        if (!res.isSuccess) {
          emit(ScanError(res.message ?? 'Failed to load trip'));
          return;
        }

        _pendingTripId = tripId;
  final currentBalance = res.balance ?? 0;
  final fare = res.fare ?? 0;
  if (currentBalance < fare) {
    emit(ScanError(
      'Insufficient balance. You have ${currentBalance.toStringAsFixed(2)} EGP but the fare is ${fare.toStringAsFixed(2)} EGP.',
    ));
    return;
  }

        emit(ScanPreview(
          tripId: tripId,
          message: res.message ?? 'Confirm boarding',
          fare: res.fare ?? 0,
          balance: currentBalance - fare,
          cardId: res.cardId,
          numberBus: res.numberBus,
          numberLine: res.numberLine,
        ));
      } on PostgrestException catch (e) {
    if (e.code == '23505') {
      emit(const ScanError('You are already on board this trip.'));
    } else {
      emit(ScanError(e.message));
    }
  } catch (e) {
    emit(ScanError(e.toString()));
  }  finally {
        _locked = false;
      }
    }

   Future<void> confirmPayment() async {
  final tripId = _pendingTripId;
  if (tripId == null) {
    emit(const ScanError('Trip expired'));
    return;
  }

  emit(const ScanScanning());

  try {
    final res = await _repo.processQrScan(tripId: tripId);

    if (!res.isSuccess) {
      emit(ScanError(res.message ?? 'Payment failed'));
      return;
    }

    _pendingTripId = null;

    emit(ScanSuccess(
      message: res.message ?? 'Boarded successfully',
      fare: res.fare ?? 0,
      balance: res.balance ?? 0,
      historyId: res.historyId ?? 0,
      tripId: res.tripId,
      cardId: res.cardId,
      numberBus: res.numberBus,
      numberLine: res.numberLine,
    ));
  } on PostgrestException catch (e) {
    if (e.code == '23505') {
      emit(const ScanError('You are already on board this trip.'));
    } else {
      emit(ScanError(e.message));
    }
  } catch (e) {
    emit(ScanError(e.toString()));
  }
}

    int? _extractTripId(String raw) {
      final direct = int.tryParse(raw);
      if (direct != null) return direct;

      try {
        final json = jsonDecode(raw);
        if (json is Map && json['trip_id'] != null) {
          return int.tryParse(json['trip_id'].toString());
        }
      } catch (_) {}

      final match = RegExp(r'\d+').firstMatch(raw);
      return match != null ? int.parse(match.group(0)!) : null;
    }
  }