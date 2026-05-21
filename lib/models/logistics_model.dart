class Payment {
  String? id; // Changé de int? à String? pour Firebase
  String paymentReference;
  DateTime date;
  String paymentMethod;
  bool paymentStatus;
  String orderId; // Changé de int à String

  Payment({
    this.id,
    required this.paymentReference,
    required this.date,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderId,
  });

  // Conversion pour envoyer vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'paymentReference': paymentReference,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus, // Firestore gère très bien les booléens directement
      'orderId': orderId,
    };
  }

  // Nouveau : Pour transformer les données venant de Firestore en objet Payment
  factory Payment.fromMap(Map<String, dynamic> map, String documentId) {
    return Payment(
      id: documentId,
      paymentReference: map['paymentReference'] ?? '',
      date: DateTime.parse(map['date']),
      paymentMethod: map['paymentMethod'] ?? '',
      paymentStatus: map['paymentStatus'] ?? false,
      orderId: map['orderId'] ?? '',
    );
  }
}

class Delivery {
  String? idLiv; // Changé de int? à String?
  String dateDelivery; // On le garde en String ou DateTime selon ton choix
  String status;
  String carrier;
  String orderId; // Changé de int à String

  Delivery({
    this.idLiv,
    required this.dateDelivery,
    required this.status,
    required this.carrier,
    required this.orderId,
  });

  Map<String, dynamic> toMap() {
    return {
      'dateDelivery': dateDelivery,
      'status': status,
      'carrier': carrier,
      'orderId': orderId,
    };
  }

  // Nouveau : Pour transformer les données venant de Firestore en objet Delivery
  factory Delivery.fromMap(Map<String, dynamic> map, String documentId) {
    return Delivery(
      idLiv: documentId,
      dateDelivery: map['dateDelivery'] ?? '',
      status: map['status'] ?? 'EN PRÉPARATION',
      carrier: map['carrier'] ?? 'SOKO Express',
      orderId: map['orderId'] ?? '',
    );
  }
}