import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';
import '../services/database_service.dart';

class CartProvider with ChangeNotifier {
  // Stockage des articles : Clé = ID du produit
  Map<String, CartItem> _items = {};
  String? _userId;

  // Getter pour accéder aux articles
  Map<String, CartItem> get items => _items;

  // ===========================================================================
  // 0. SYNCHRONISATION AUTH
  // ===========================================================================

  void setUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    if (userId != null) {
      loadCartFromDatabase(userId);
    } else {
      _items = {};
      notifyListeners();
    }
  }

  // ===========================================================================
  // 1. GETTERS (Indispensables pour le badge et le total)
  // ===========================================================================

  // Nombre TOTAL d'articles (Somme des quantités pour le badge rouge)
  int get totalItemsCount {
    int total = 0;
    _items.forEach((key, item) => total += item.quantity);
    return total;
  }

  // Montant total du panier
  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, item) => total += item.product.unitPrice * item.quantity);
    return total;
  }

  // ===========================================================================
  // 2. LOGIQUE DE COMMANDE (C'est ici qu'on règle le bug du badge)
  // ===========================================================================

  Future<void> validateOrder(String paymentMethod) async {
    print("SOKO DEBUG: Tentative de validation. Items: ${_items.length}, UserID: $_userId");
    
    if (_items.isEmpty || _userId == null) {
      print("SOKO DEBUG: Validation avortée. Panier vide ou User non connecté.");
      return;
    }

    // --- STRATÉGIE OPTIMISTE ---
    final backupItems = Map<String, CartItem>.from(_items);
    final double backupAmount = totalAmount;

    // ACTION 1 : On vide le panier localement TOUT DE SUITE
    _items = {}; 
    notifyListeners(); 
    print("SOKO DEBUG: Panier vidé localement");

    try {
      // ACTION 2 : On lance l'opération lourde sur Firebase
      bool success = await DatabaseService().processEliteOrder(
        _userId!,
        backupAmount,
        backupItems.values.toList(),
        paymentMethod,
      );

      if (success) {
        print("SOKO DEBUG: Commande validée sur Firebase.");
      } else {
        _items = backupItems;
        notifyListeners();
        throw Exception("Échec de la transaction sur le serveur.");
      }
    } catch (e) {
      _items = backupItems;
      notifyListeners();
      print("SOKO DEBUG: Erreur lors de la commande: $e");
      rethrow; 
    }
  }

  // ===========================================================================
  // 3. INITIALISATION & SYNC (CLOUD)
  // ===========================================================================

  Future<void> loadCartFromDatabase(String userId) async {
    _userId = userId;
    final persistedData = await DatabaseService().getPersistedBasket(userId);
    
    _items = {};
    for (var data in persistedData) {
      final product = Product(
        id: data['id'] as String,
        name: data['name'] as String,
        description: data['description'] as String,
        unitPrice: (data['unitPrice'] as num).toDouble(),
        quantityInStock: data['quantity_in_stock'] as int,
        quantityProduct: data['quantity_product'] ?? "1 unité",
        idCat: data['idCat'] as String,
        imageUrl: data['imageUrl'],
      );
      
      _items[product.id!] = CartItem(product: product, quantity: data['quantity'] as int);
    }
    notifyListeners();
  }

  // ===========================================================================
  // 4. GESTION DES ARTICLES (AJOUT / MODIF / SUPPR)
  // ===========================================================================

  void addProduct(Product product, {int quantity = 1}) async {
    if (_items.containsKey(product.id)) {
      _items.update(product.id!, (ex) => CartItem(product: ex.product, quantity: ex.quantity + quantity));
    } else {
      _items[product.id!] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
    if (_userId != null) {
      await DatabaseService().saveBasketItem(_userId!, product.id!, _items[product.id!]!.quantity);
    }
  }

  void updateQuantity(String productId, int newQuantity) async {
    if (!_items.containsKey(productId)) return;

    if (newQuantity <= 0) {
      removeProduct(productId);
    } else {
      _items[productId]!.quantity = newQuantity;
      notifyListeners();
      if (_userId != null) {
        await DatabaseService().saveBasketItem(_userId!, productId, newQuantity);
      }
    }
  }

  void removeProduct(String productId) async {
    _items.remove(productId);
    notifyListeners();
    if (_userId != null) {
      await DatabaseService().removeBasketItem(_userId!, productId);
    }
  }

  void emptyCart() async {
    _items = {};
    notifyListeners();
    if (_userId != null) {
      await DatabaseService().clearBasket(_userId!);
    }
  }
}