class AlightResponse {
  final bool success;
  final String message;
  final double? fare;
  final double? balance;

  const AlightResponse({
    required this.success,
    required this.message,
    this.fare,
    this.balance,
  });

  factory AlightResponse.fromJson(Map<String, dynamic> json) {
    return AlightResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      fare: (json['fare'] as num?)?.toDouble(),
      balance: (json['balance'] as num?)?.toDouble(),
    );
  }
}