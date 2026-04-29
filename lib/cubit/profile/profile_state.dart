import 'package:rider_app/models/bus_model.dart';
import 'package:rider_app/models/card_model.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/models/trip_history_model.dart';

class ProfileState {
  final PassengerModel user;
  final CardModel? card;

  final bool isProfileLoading;
  final bool isCardLoading;
  final bool isImageUploading;
  final bool isSaving;

  final String? errorMessage;
  final String? successMessage;
  final String? localImagePath;

  final List<TripHistoryModel> tripHistory;
  final bool isTripsLoading;

  final BusModel? preferredBus;


  ProfileState({
    required this.user,
    this.card,
    this.isProfileLoading = false,
    this.isCardLoading = false,
    this.isImageUploading = false,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
    this.localImagePath,
    required this.tripHistory,
    required this.isTripsLoading,
    this.preferredBus,
  });

  String? get profilePicture => localImagePath ?? user.avatarUrl;

  ProfileState copyWith({
    PassengerModel? user,
    CardModel? card,
    bool? isProfileLoading,
    bool? isCardLoading,
    bool? isImageUploading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    String? localImagePath,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearLocalImage = false,
    final List<TripHistoryModel>? tripHistory,
    final bool? isTripsLoading,
    final BusModel? preferredBus,
  }) {
    return ProfileState(
      user: user ?? this.user,
      card: card ?? this.card,
      isProfileLoading: isProfileLoading ?? this.isProfileLoading,
      isCardLoading: isCardLoading ?? this.isCardLoading,
      isImageUploading: isImageUploading ?? this.isImageUploading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      localImagePath:
          clearLocalImage ? null : (localImagePath ?? this.localImagePath),
      tripHistory: tripHistory ?? this.tripHistory,
      isTripsLoading: isTripsLoading ?? this.isTripsLoading,
      preferredBus: preferredBus ?? this.preferredBus,
    );
  }
}
