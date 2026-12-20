
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class CartManager extends ChangeNotifier {
  CartManager._();

  static final CartManager instance = CartManager._();

  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get itemCount {
    return _items.values.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  double get total {
    return _items.values.fold(
      0,
      (sum, item) => sum + item.subtotal,
    );
  }

  bool addProduct(Product product) {
    if (product.id == null || product.quantity <= 0) {
      return false;
    }

    final id = product.id!;

    if (_items.containsKey(id)) {
      final item = _items[id]!;

      if (item.quantity >= product.quantity) {
        return false;
      }

      item.quantity++;
    } else {
      _items[id] = CartItem(product: product);
    }

    notifyListeners();
    return true;
  }

  bool increaseQuantity(int id) {
    final item = _items[id];

    if (item == null ||
        item.quantity >= item.product.quantity) {
      return false;
    }

    item.quantity++;
    notifyListeners();
    return true;
  }

  void decreaseQuantity(int id) {
    final item = _items[id];

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(id);
    }

    notifyListeners();
  }

  void removeProduct(int id) {
    _items.remove(id);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
