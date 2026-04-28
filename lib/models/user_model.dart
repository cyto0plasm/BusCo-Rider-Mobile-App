class UserModel {
  final String     userId;
  final String  name;
  final String email;
  final String  phone;
  final String? avatarUrl;
  final int?    walletId;
  final String? createdAt;

  const UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.walletId,
    this.createdAt,
  });

  // Matches exactly what passenger_login + register_passenger return:
  // { user_id, name, email, phone, avatar_url, wallet_id, created_at }
factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
  userId: (j['user_id'] ?? j['id'])?.toString() ?? '',
  name: (j['name'] ?? '')?.toString() ?? '',
  email: (j['email'] ?? '')?.toString() ?? '',
  phone: (j['phone'] ?? '')?.toString() ?? '',
  avatarUrl: j['avatar_url']?.toString(),
  walletId: j['wallet_id'] as int?,
  createdAt: j['created_at']?.toString(),
);
  Map<String, dynamic> toJson() => {
    'user_id':    userId,
    'name':       name,
    'email':      email,
    'phone':      phone,
    'avatar_url': avatarUrl,
    'wallet_id':  walletId,
    'created_at': createdAt,
  };

UserModel copyWith({
  String? name,
  String? email,
  String? phone,
  String? avatarUrl,
}) {
  return UserModel(
    userId: userId,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    walletId: walletId,
    createdAt: createdAt,
  );
}

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  String toString() => 'UserModel(userId: $userId, name: $name, email: $email)';
}