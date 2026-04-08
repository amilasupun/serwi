class OrderItem {
  final String menuItemId;
  final String name;
  final int quantity;
  final double price;

  OrderItem({
    required this.menuItemId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
    'menuItemId': menuItemId,
    'name': name,
    'quantity': quantity,
    'price': price,
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    menuItemId: map['menuItemId'] ?? '',
    name: map['name'] ?? '',
    quantity: map['quantity'] ?? 1,
    price: (map['price'] ?? 0).toDouble(),
  );
}

class Order {
  final String id;
  final String tableNumber;
  final List<OrderItem> items;
  final String status;
  final DateTime timestamp;

  Order({
    required this.id,
    required this.tableNumber,
    required this.items,
    required this.status,
    required this.timestamp,
  });

  double get total => items.fold(0, (sum, i) => sum + i.price * i.quantity);

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    // Handle both Timestamp (Firestore) and String timestamps
    DateTime ts;
    final raw = map['timestamp'];
    if (raw is DateTime) {
      ts = raw;
    } else if (raw != null && raw.runtimeType.toString() == 'Timestamp') {
      ts = (raw as dynamic).toDate() as DateTime;
    } else {
      ts = DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now();
    }

    return Order(
      id: id,
      tableNumber: map['tableNumber'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      status: map['status'] ?? 'pending',
      timestamp: ts,
    );
  }
}
