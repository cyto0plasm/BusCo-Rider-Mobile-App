class PassengerModel {
  final String  profileId;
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
  final String? walletLastUpdated;

  const PassengerModel({
    required this.profileId,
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
    this.walletLastUpdated,
  });

  factory PassengerModel.fromJson(Map<String, dynamic> j) {
    // wallet is joined as a nested map under 'wallets'
   final raw = j['wallets'];
final w = raw is List ? (raw.isNotEmpty ? raw.first as Map<String, dynamic> : null)
        : raw as Map<String, dynamic>?;

    return PassengerModel(
      profileId:        (j['id'] ?? j['profile_id'])?.toString() ?? '',
      name:             (j['name'] ?? '').toString(),
      email:            (j['email'] ?? '').toString(),
      phone:            (j['phone'] ?? '').toString(),
      avatarUrl:        j['avatar_url']?.toString(),
      tokenMobile:      j['token_mobile']?.toString(),
      walletId:         w?['wallet_id'] as int?,
      balance:          w?['balance'] != null ? (w!['balance'] as num).toDouble() : null,
      currency:         w?['currency']?.toString(),
      countTripsDaily:  (j['count_trips_daily'] as int?) ?? 0,
      idBusPreferred:   j['id_bus_preferred'] as int?,
      createdAt:        j['created_at']?.toString(),
      walletLastUpdated: w?['last_updated']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
  'id':                profileId,
  'name':              name,
  'email':             email,
  'phone':             phone,
  'avatar_url':        avatarUrl,
  'token_mobile':      tokenMobile,
  'count_trips_daily': countTripsDaily,
  'id_bus_preferred':  idBusPreferred,
  'created_at':        createdAt,
  'wallets': walletId != null ? {
    'wallet_id':    walletId,
    'balance':      balance,
    'currency':     currency,
    'last_updated': walletLastUpdated,
  } : null,
};

  PassengerModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? tokenMobile,
    double? balance,
  }) => PassengerModel(
    profileId:        profileId,
    name:             name ?? this.name,
    email:            email ?? this.email,
    phone:            phone ?? this.phone,
    avatarUrl:        avatarUrl ?? this.avatarUrl,
    tokenMobile:      tokenMobile ?? this.tokenMobile,
    walletId:         walletId,
    balance:          balance ?? this.balance,
    currency:         currency,
    countTripsDaily:  countTripsDaily,
    idBusPreferred:   idBusPreferred,
    createdAt:        createdAt,
    walletLastUpdated: walletLastUpdated,
  );

  bool get hasWallet => walletId != null;

  String get formattedBalance =>
      '${currency?.trim() ?? 'EGP'} ${balance?.toStringAsFixed(2) ?? '0.00'}';

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  String toString() =>
      'PassengerModel(profileId: $profileId, name: $name, balance: $balance)';
}