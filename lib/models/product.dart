
class Product {
  final int? id;
  final String name;
  final String category;
  final String description;
  final double price;
  final int quantity;
  final String image;

  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.quantity,
    required this.image,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': name,
      'categoria': category,
      'descripcion': description,
      'precio': price,
      'cantidad': quantity,
      'imagen': image,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['nombre'] as String,
      category: map['categoria'] as String,
      description: map['descripcion'] as String,
      price: (map['precio'] as num).toDouble(),
      quantity: map['cantidad'] as int,
      image: map['imagen'] as String? ?? '',
    );
  }
}
