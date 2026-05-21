import 'package:flutter/material.dart';
import '../services/database_service.dart';

class WishlistProvider with ChangeNotifier {
  // Changement de int à String ici
  List<String> _favoriteIds = [];
  List<String> get favoriteIds => _favoriteIds;

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  // Les paramètres deviennent String
  void toggleFavorite(String userId, String productId) async {
    await DatabaseService().toggleFavorite(userId, productId);
    
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  Future<void> loadWishlist(String userId) async {
    final items = await DatabaseService().getWishlist(userId);
    // On s'assure de récupérer les IDs en String
    _favoriteIds = items.map((e) => e['id'] as String).toList();
    notifyListeners();
  }
}