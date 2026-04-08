// Menu Item Model - Mahamalage Perera (10968730)


class MenuItem {
  final String id;
  final String category;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  MenuItem({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'category': category,
    'name': name,
    'description': description,
    'price': price,
    'imageUrl': imageUrl,
  };

  factory MenuItem.fromMap(String id, Map<String, dynamic> map) => MenuItem(
    id: id,
    category: map['category'] ?? '',
    name: map['name'] ?? '',
    description: map['description'] ?? '',
    price: (map['price'] ?? 0).toDouble(),
    imageUrl: map['imageUrl'] ?? '',
  );
}
