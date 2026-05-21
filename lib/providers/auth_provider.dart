import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb; 
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart'; 

class AuthProvider with ChangeNotifier {
  // Instances des services Firebase
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Utilisateur métier SOKO (Peut être un Customer ou un Administrator)
  User? _currentUser;

  // Getters pour l'accès global dans l'application
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _auth.currentUser != null;

  AuthProvider() {
    // Écouteur automatique d'état : s'exécute à chaque changement de session
    _auth.authStateChanges().listen((fb.User? user) {
      if (user != null) {
        _loadProfileFromFirestore(user.uid);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  // ===========================================================================
  // 1. INSCRIPTION (SIGN UP)
  // ===========================================================================
  Future<bool> signUp(Customer customer) async {
    try {
      // Création du compte dans Firebase Authentication
      fb.UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: customer.email.trim(),
        password: customer.password!, // On force car requis à l'inscription
      );

      if (result.user != null) {
        // Enregistrement des détails étendus dans Firestore
        await _db.collection('users').doc(result.user!.uid).set({
          'name': customer.name,
          'firstName': customer.firstName,
          'email': customer.email,
          'address': customer.address,
          'phone': customer.phone,
          'role': 'CUSTOMER', // Rôle par défaut à l'inscription
          'status': 'ACTIVE',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return true;
    } catch (e) {
      debugPrint("Erreur Inscription SOKO Elite: $e");
      return false;
    }
  }

  // ===========================================================================
  // 2. CONNEXION (SIGN IN)
  // ===========================================================================
  Future<bool> signIn(String email, String password) async {
    try {
      fb.UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      if (result.user != null) {
        // On attend que le profil soit chargé avant de confirmer le succès
        await _loadProfileFromFirestore(result.user!.uid);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Erreur Connexion SOKO Elite: $e");
      return false;
    }
  }

  // ===========================================================================
  // 3. CHARGEMENT DU PROFIL DEPUIS FIRESTORE
  // ===========================================================================
  Future<void> _loadProfileFromFirestore(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String role = data['role'] ?? 'CUSTOMER';

        if (role == 'ADMIN') {
          // Création de l'objet Administrateur avec le UID Cloud
          _currentUser = Administrator(
            id: uid, 
            name: data['name'] ?? '',
            firstName: data['firstName'] ?? '',
            email: data['email'] ?? '',
            role: role,
          );
        } else {
          // Création de l'objet Client avec ses infos spécifiques
          _currentUser = Customer(
            id: uid,
            name: data['name'] ?? '',
            firstName: data['firstName'] ?? '',
            email: data['email'] ?? '',
            address: data['address'] ?? '',
            phone: data['phone'] ?? '',
          );
        }
        notifyListeners(); // Informe les écrans que l'utilisateur est prêt
      }
    } catch (e) {
      debugPrint("Erreur chargement profil Firestore: $e");
    }
  }

  // ===========================================================================
  // 4. DÉCONNEXION (LOGOUT)
  // ===========================================================================
  Future<void> logout() async {
    try {
      await _auth.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      debugPrint("Erreur Déconnexion: $e");
    }
  }
}