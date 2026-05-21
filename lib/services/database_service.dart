import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloudinary_public/cloudinary_public.dart'; // Pour les images gratuites
import '../models/user_model.dart';

class DatabaseService {
  // ===========================================================================
  // CONFIGURATION ET SINGLETON
  // ===========================================================================

  static final DatabaseService _instance = DatabaseService._internal();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;

  // Configuration Cloudinary (Identifiants Samuel Osnh)
  final cloudinary = CloudinaryPublic(
    'drdxbkn5q',    // Ton Cloud Name
    'soko_preset',  // Ton Upload Preset UNSIGNED
    cache: false,
  );

  DatabaseService._internal();
  factory DatabaseService() => _instance;

  // ===========================================================================
  // BLOC 1 : AUTHENTIFICATION & COMPTE (CLOUD)
  // ===========================================================================

  // Inscription d'un nouveau client sur Firebase Auth + Firestore
  Future<String?> registerCustomer(Customer customer) async {
    try {
      fb_auth.UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: customer.email.trim(),
        password: customer.password!,
      );

      String uid = credential.user!.uid;

      // Création du profil utilisateur étendu
      await _db.collection('users').doc(uid).set({
        'name': customer.name,
        'firstName': customer.firstName,
        'email': customer.email,
        'role': 'CUSTOMER',
        'status': 'ACTIVE',
        'address': customer.address,
        'phone': customer.phone,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return uid;
    } catch (e) {
      return null;
    }
  }

  // Mise à jour du profil (UML: edit_profile)
  Future<void> updateCustomerProfile(String uid, String name, String firstName, String address, String phone) async {
    await _db.collection('users').doc(uid).update({
      'name': name,
      'firstName': firstName,
      'address': address,
      'phone': phone,
    });
  }

  // Vérification de l'existence d'un email
  Future<bool> checkEmailExists(String email) async {
    final query = await _db.collection('users').where('email', isEqualTo: email).get();
    return query.docs.isNotEmpty;
  }

  // Envoi d'un email de réinitialisation
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ===========================================================================
  // BLOC 2 : CATALOGUE (PRODUITS & CATÉGORIES)
  // ===========================================================================

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    QuerySnapshot snapshot = await _db.collection('categories').get();
    return snapshot.docs.map((doc) => {'idCat': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }
  
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    QuerySnapshot snapshot = await _db.collection('products').orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }

  Future<List<Map<String, dynamic>>> getProductsByCategory(String idCat) async {
    QuerySnapshot snapshot = await _db.collection('products').where('idCat', isEqualTo: idCat).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }

  Future<List<Map<String, dynamic>>> searchProducts(String query) async {
    QuerySnapshot snapshot = await _db.collection('products').get();
    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .where((p) => p['name'].toString().toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // --- ACTIONS ADMIN ---
  Future<void> insertCategory(Map<String, dynamic> data) async => await _db.collection('categories').add(data);
  
  Future<void> insertProduct(Map<String, dynamic> data) async {
    data['createdAt'] = FieldValue.serverTimestamp();
    await _db.collection('products').add(data);
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async => await _db.collection('products').doc(id).update(data);
  
  Future<void> deleteCategory(String idCat) async => await _db.collection('categories').doc(idCat).delete();
  
  Future<void> deleteProduct(String id) async => await _db.collection('products').doc(id).delete();

  // ===========================================================================
  // BLOC 3 : MÉDIAS (CLOUDINARY)
  // ===========================================================================

  // Envoi de la photo choisie en galerie vers le Web (Lien permanent)
  Future<String?> uploadProductImage(File imageFile) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'soko_products',
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl; // Renvoie l'URL HTTPS
    } catch (e) {
      print("Erreur Cloudinary: $e");
      return null;
    }
  }

  // ===========================================================================
  // BLOC 4 : ENGAGEMENTS (WISHLIST & PANIER)
  // ===========================================================================

  Future<void> toggleFavorite(String userId, String productId) async {
    DocumentReference ref = _db.collection('users').doc(userId).collection('wishlist').doc(productId);
    DocumentSnapshot doc = await ref.get();
    doc.exists ? await ref.delete() : await ref.set({'addedAt': FieldValue.serverTimestamp()});
  }

  Future<List<Map<String, dynamic>>> getWishlist(String userId) async {
    QuerySnapshot favs = await _db.collection('users').doc(userId).collection('wishlist').get();
    List<String> ids = favs.docs.map((d) => d.id).toList();
    if (ids.isEmpty) return [];
    QuerySnapshot prods = await _db.collection('products').where(FieldPath.documentId, whereIn: ids).get();
    return prods.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }

  Future<void> saveBasketItem(String userId, String productId, int quantity) async {
    await _db.collection('users').doc(userId).collection('basket').doc(productId).set({'quantity': quantity});
  }

  Future<void> removeBasketItem(String userId, String productId) async => await _db.collection('users').doc(userId).collection('basket').doc(productId).delete();

  Future<void> clearBasket(String userId) async {
    var snapshots = await _db.collection('users').doc(userId).collection('basket').get();
    for (var doc in snapshots.docs) { await doc.reference.delete(); }
  }

  Future<List<Map<String, dynamic>>> getPersistedBasket(String userId) async {
    QuerySnapshot basket = await _db.collection('users').doc(userId).collection('basket').get();
    List<Map<String, dynamic>> results = [];
    for (var doc in basket.docs) {
      var prodDoc = await _db.collection('products').doc(doc.id).get();
      if (prodDoc.exists) {
        results.add({'id': prodDoc.id, 'quantity': doc['quantity'], ...prodDoc.data() as Map<String, dynamic>});
      }
    }
    return results;
  }

  // ===========================================================================
  // BLOC 5 : COMMANDES & LOGISTIQUE
  // ===========================================================================

  // Transaction Elite : Commande + Livraison + Paiement + Stock
  Future<bool> processEliteOrder(String customerId, double total, List<dynamic> cartItems, String method) async {
    WriteBatch batch = _db.batch();
    
    try {
      // 1. Créer la commande
      DocumentReference orderRef = _db.collection('orders').doc();
      batch.set(orderRef, {
        'customerId': customerId, 
        'total_amount': total, 
        'status': 'EN ATTENTE', 
        'paymentMethod': method,  
        'order_date_time': DateTime.now().toIso8601String()
      });

      // 2. Créer la livraison
      DocumentReference delivRef = _db.collection('deliveries').doc();
      batch.set(delivRef, {
        'orderId': orderRef.id, 
        'status': 'EN ATTENTE', 
        'carrier': 'SOKO Express', 
        'dateDelivery': 'En attente'
      });

      // 3. Ajouter les lignes et mettre à jour les stocks
      for (var item in cartItems) {
        DocumentReference lineRef = orderRef.collection('order_lines').doc();
        batch.set(lineRef, {
          'productId': item.product.id, 
          'quantity': item.quantity, 
          'priceAtPurchase': item.product.unitPrice
        });
        
        batch.update(_db.collection('products').doc(item.product.id), {
          'quantity_in_stock': FieldValue.increment(-item.quantity)
        });
      }

      // 4. VIDER LE PANIER DANS LE CLOUD (Inclus dans le batch pour être sûr)
      var basketSnap = await _db.collection('users').doc(customerId).collection('basket').get();
      for (var doc in basketSnap.docs) {
        batch.delete(doc.reference); // On supprime chaque article du panier
      }

      // 5. ON VALIDE TOUT D'UN COUP
      await batch.commit();
      
      // SURTOUT : Ne pas appeler clearBasket ici, c'est déjà fait par le batch !
      return true; 
    } catch (e) { 
      print("Erreur Soko Firestore: $e");
      return false; 
    }
  }

  Future<List<Map<String, dynamic>>> getCustomerOrders(String userId) async {
    QuerySnapshot snap = await _db.collection('orders').where('customerId', isEqualTo: userId).get();
    return snap.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }

  // Récupérer le détail des articles d'une commande
  Future<List<Map<String, dynamic>>> getOrderLines(String orderId) async {
    QuerySnapshot snap = await _db.collection('orders').doc(orderId).collection('order_lines').get();
    List<Map<String, dynamic>> items = [];
    for (var doc in snap.docs) {
      var data = doc.data() as Map<String, dynamic>;
      var prodDoc = await _db.collection('products').doc(data['productId']).get();
      items.add({...data, 'name': prodDoc.exists ? prodDoc['name'] : 'Produit inconnu'});
    }
    return items;
  }

  // ===========================================================================
  // BLOC 6 : DASHBOARD ADMIN
  // ===========================================================================

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    QuerySnapshot snap = await _db.collection('users').get();
    return snap.docs.map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>}).toList();
  }

  Future<void> updateUserStatus(String userId, String status) async => await _db.collection('users').doc(userId).update({'status': status});

  Future<List<Map<String, dynamic>>> getAllDeliveries() async {
    QuerySnapshot snap = await _db.collection('deliveries').get();
    List<Map<String, dynamic>> results = [];
    for (var doc in snap.docs) {
      var data = doc.data() as Map<String, dynamic>;
      var orderSnap = await _db.collection('orders').doc(data['orderId']).get();
      var userSnap = await _db.collection('users').doc(orderSnap['customerId']).get();
      results.add({'idLiv': doc.id, 'customerName': userSnap['name'], ...data});
    }
    return results;
  }

   // Mettre à jour le statut du colis (Expédié / Livré)
  Future<void> updateDeliveryStatus(String idLiv, String status) async {
    try {
      await _db.collection('deliveries').doc(idLiv).update({'status': status});
    } catch (e) {
      print("Erreur mise à jour livraison: $e");
    }
  }

  Future<Map<String, dynamic>> getGlobalStats() async {
    var u = await _db.collection('users').get();
    var o = await _db.collection('orders').get();
    double total = 0;
    for (var d in o.docs) { total += d['total_amount']; }
    return {'userCount': u.size, 'orderCount': o.size, 'totalSales': total};
  }

// --- RÉCUPÉRER LA LIVRAISON LIÉE À UNE COMMANDE ---
  Future<Map<String, dynamic>?> getDeliveryForOrder(String orderId) async {
    final snap = await _db
        .collection('deliveries')
        .where('orderId', isEqualTo: orderId)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      // On retire le "as Map..." car il est automatique
      return snap.docs.first.data(); 
    }
    return null;
  }

    // Supprimer un utilisateur du Cloud
  Future<void> deleteUser(String userId) async {
    try {
      await _db.collection('users').doc(userId).delete();
      print("Utilisateur supprimé de Firestore");
    } catch (e) {
      print("Erreur suppression user: $e");
    }
  }
}