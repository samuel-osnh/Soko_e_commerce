class Order {
  String? id; // Changé de int? à String?
  DateTime orderDateTime;
  double totalAmount;
  String status;
  String customerId; // Changé de int à String

  Order({
    this.id,
    required this.orderDateTime,
    required this.totalAmount,
    required this.status,
    required this.customerId,
  });

  // Pour envoyer vers Firebase
  Map<String, dynamic> toMap() {
    return {
      'order_date_time': orderDateTime.toIso8601String(),
      'total_amount': totalAmount,
      'status': status,
      'customerId': customerId,
    };
  }

  // Pour lire depuis Firebase
  factory Order.fromMap(Map<String, dynamic> map, String documentId) {
    return Order(
      id: documentId,
      orderDateTime: DateTime.parse(map['order_date_time']),
      totalAmount: (map['total_amount'] as num).toDouble(),
      status: map['status'] ?? 'PENDING',
      customerId: map['customerId'] ?? '',
    );
  }
}

class OrderLine {
  String? id; // Changé de int? à String?
  String orderId; // Changé de int à String
  String productId; // Changé de int à String
  int quantity;
  double priceAtPurchase;

  OrderLine({
    this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.priceAtPurchase,
  });

  // Pour envoyer vers Firebase
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'productId': productId,
      'quantity': quantity,
      'priceAtPurchase': priceAtPurchase,
    };
  }

  // Pour lire depuis Firebase
  factory OrderLine.fromMap(Map<String, dynamic> map, String documentId) {
    return OrderLine(
      id: documentId,
      orderId: map['orderId'] ?? '',
      productId: map['productId'] ?? '',
      quantity: map['quantity'] ?? 0,
      priceAtPurchase: (map['priceAtPurchase'] as num).toDouble(),
    );
  }
}