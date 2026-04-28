import 'package:rider_app/models/card_model.dart';
import 'package:rider_app/repositories/card_repo.dart';

class CardService {
  const CardService(this._repo);
  final CardRepository _repo;

  Future<CardModel?> fetchUserCard(String userId) =>
      _repo.fetchUserCard(userId);
}