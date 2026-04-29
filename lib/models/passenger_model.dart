class PassengerModel {
  final String  profileId;        // profiles.id (uuid)
  final int?    legacyUserId;     // users.user_id (int) — bridge to wallet/history
  final String  name;
  final String  email;
  final String  phone;
  final String? avatarUrl;
  final String? tokenMobile;
  final int?    walletId;
  final double? balance;
  final String? currency;
  final int     countTripsDaily;
  final int?    idBusPreferred;
  final String? createdAt;
  final String? walletUpdatedAt;

  const PassengerModel({
    required this.profileId,
    this.legacyUserId,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.tokenMobile,
    this.walletId,
    this.balance,
    this.currency,
    this.countTripsDaily = 0,
    this.idBusPreferred,
    this.createdAt,
    this.walletUpdatedAt,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> j) => PassengerModel(
    profileId:       (j['profile_id'] ?? j['id'])?.toString() ?? '',
    legacyUserId:    j['user_id'] as int?,
    name:            (j['name'] ?? '').toString(),
    email:           (j['email'] ?? '').toString(),
    phone:           (j['phone'] ?? '').toString(),
    avatarUrl:       j['avatar_url']?.toString(),
    tokenMobile:     j['token_mobile']?.toString(),
    walletId:        j['wallet_id'] as int?,
    balance:         j['balance'] != null ? (j['balance'] as num).toDouble() : null,
    currency:        j['currency']?.toString(),
    countTripsDaily: (j['count_trips_daily'] as int?) ?? 0,
    idBusPreferred:  j['id_bus_preferred'] as int?,
    createdAt:       j['created_at']?.toString(),
    walletUpdatedAt: j['wallet_updated_at']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'profile_id':        profileId,
    'user_id':           legacyUserId,
    'name':              name,
    'email':             email,
    'phone':             phone,
    'avatar_url':        avatarUrl,
    'token_mobile':      tokenMobile,
    'wallet_id':         walletId,
    'balance':           balance,
    'currency':          currency,
    'count_trips_daily': countTripsDaily,
    'id_bus_preferred':  idBusPreferred,
    'created_at':        createdAt,
    'wallet_updated_at': walletUpdatedAt,
  };

  PassengerModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? tokenMobile,
    double? balance,
  }) => PassengerModel(
    profileId:       profileId,
    legacyUserId:    legacyUserId,
    name:            name ?? this.name,
    email:           email ?? this.email,
    phone:           phone ?? this.phone,
    avatarUrl:       avatarUrl ?? this.avatarUrl,
    tokenMobile:     tokenMobile ?? this.tokenMobile,
    walletId:        walletId,
    balance:         balance ?? this.balance,
    currency:        currency,
    countTripsDaily: countTripsDaily,
    idBusPreferred:  idBusPreferred,
    createdAt:       createdAt,
    walletUpdatedAt: walletUpdatedAt,
  );

  bool get hasWallet    => walletId != null;
  bool get hasLegacyLink => legacyUserId != null;

  String get formattedBalance =>
      '${currency ?? 'EGP'} ${balance?.toStringAsFixed(2) ?? '0.00'}';

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  String toString() =>
      'PassengerModel(profileId: $profileId, name: $name, balance: $balance)';
}