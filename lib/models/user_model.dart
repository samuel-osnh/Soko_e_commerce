abstract class User {
  String? id; // UID de Firebase Auth
  String name;
  String firstName;
  String email;
  String? password; // Utilisé seulement à l'inscription

  User({
    this.id,
    required this.name,
    required this.firstName,
    required this.email,
    this.password,
  });

  void authentification() {
    print("Authentification de $email...");
  }

  void deconnexion() {
    print("Déconnexion...");
  }
}

// ===========================================================================
// MODÈLE CLIENT (CUSTOMER)
// ===========================================================================
class Customer extends User {
  String address;
  String phone;

  Customer({
    super.id,
    required super.name,
    required super.firstName,
    required super.email,
    super.password,
    required this.address,
    required this.phone,
  });

  // --- POUR ENVOYER VERS FIRESTORE ---
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'firstName': firstName,
      'email': email,
      'address': address,
      'phone': phone,
      'role': 'CUSTOMER', // On marque le rôle dans la DB
      'status': 'ACTIVE',
    };
  }

  // --- POUR LIRE DEPUIS FIRESTORE ---
  factory Customer.fromMap(Map<String, dynamic> map, String uid) {
    return Customer(
      id: uid,
      name: map['name'] ?? '',
      firstName: map['firstName'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
    );
  }
}

// ===========================================================================
// MODÈLE ADMINISTRATEUR (ADMINISTRATOR)
// ===========================================================================
class Administrator extends User {
  String role;

  Administrator({
    super.id,
    required super.name,
    required super.firstName,
    required super.email,
    super.password,
    required this.role,
  });

  // --- POUR ENVOYER VERS FIRESTORE ---
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'firstName': firstName,
      'email': email,
      'role': 'ADMIN',
      'status': 'ACTIVE',
    };
  }

  // --- POUR LIRE DEPUIS FIRESTORE ---
  factory Administrator.fromMap(Map<String, dynamic> map, String uid) {
    return Administrator(
      id: uid,
      name: map['name'] ?? '',
      firstName: map['firstName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'ADMIN',
    );
  }
}