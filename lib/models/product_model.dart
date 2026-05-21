class Category {
  String? idCat; // Changé de int? à String?
  String name;
  String description;
  String? imageUrl;

  Category({
    this.idCat,
    required this.name,
    required this.description,
    this.imageUrl,
  });

  // Pour envoyer vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }

  // Pour lire depuis Firestore
  factory Category.fromMap(Map<String, dynamic> map, String documentId) {
    return Category(
      idCat: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
    );
  }
}
class Product {
  String? id; // Déjà en String?, c'est parfait
  String name;
  String description;
  double unitPrice;
  int quantityInStock;
  String quantityProduct;
  String? imageUrl;
  String idCat; // Changé de int à String pour lier l'ID Firebase de la catégorie

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.unitPrice,
    required this.quantityInStock,
    required this.quantityProduct,
    this.imageUrl,
    required this.idCat,
  });

  // Pour envoyer vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'unitPrice': unitPrice,
      'quantity_in_stock': quantityInStock,
      'quantity_product': quantityProduct,
      'imageUrl': imageUrl,
      'idCat': idCat,
    };
  }

  // Pour lire depuis Firestore
  factory Product.fromMap(Map<String, dynamic> map, String documentId) {
    return Product(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      unitPrice: (map['unitPrice'] as num).toDouble(),
      quantityInStock: map['quantity_in_stock'] ?? 0,
      quantityProduct: map['quantity_product'] ?? '1 unité',
      imageUrl: map['imageUrl'],
      idCat: map['idCat'] ?? '',
    );
  }
}