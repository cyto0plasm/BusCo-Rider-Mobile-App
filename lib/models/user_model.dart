class User {
  final String id;
  String name;
  String email;
  String phone;
  double walletBalance;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.walletBalance,
  });

  User copyWith({
    String? name,
    String? email,
    String? phone,
    double? walletBalance,
  }) =>
      User(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        walletBalance: walletBalance ?? this.walletBalance,
      );

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
