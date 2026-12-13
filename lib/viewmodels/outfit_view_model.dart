import 'package:flutter/foundation.dart';

import '../data/outfit_repository.dart';
import '../models/outfit.dart';

class OutfitViewModel extends ChangeNotifier {
  OutfitViewModel(this._repository) {
    outfitsFuture = _repository.fetchAll();
  }

  final OutfitRepository _repository;

  late Future<List<Outfit>> outfitsFuture;

  void load() {
    outfitsFuture = _repository.fetchAll();
    notifyListeners();
  }

  Future<Outfit> addOutfit(Outfit outfit) async {
    final saved = await _repository.create(outfit);
    load();
    return saved;
  }
}
