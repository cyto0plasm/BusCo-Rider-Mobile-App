class CardModel {
  final int cardId;
  final String uid;
  final bool blocked;
  final DateTime createdAt;

  const CardModel({
    required this.cardId,
    required this.uid,
    required this.blocked,
    required this.createdAt,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
        cardId: json['card_id'] as int,
        uid: json['uid'] as String,
        blocked: json['blocked'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}