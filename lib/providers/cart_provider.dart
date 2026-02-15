import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  final List<Product> _savedItems = [];

  List<CartItem> get items => List.unmodifiable(_items);
  List<Product> get savedItems => List.unmodifiable(_savedItems);

  int get itemCount => _items.length;
  int get savedItemCount => _savedItems.length;

  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  double get totalSavings {
    return _items.fold(0, (sum, item) {
      return sum + ((item.product.originalPrice - item.product.price) * item.quantity);
    });
  }

  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  bool isSaved(String productId) {
    return _savedItems.any((item) => item.id == productId);
  }

  int getQuantity(String productId) {
    final item = _items.where((item) => item.product.id == productId).firstOrNull;
    return item?.quantity ?? 0;
  }

  void addToCart(Product product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      final newQuantity = _items[existingIndex].quantity + quantity;
      if (newQuantity <= product.stock) {
        _items[existingIndex].quantity = newQuantity;
      }
    } else {
      if (quantity <= product.stock) {
        _items.add(CartItem(product: product, quantity: quantity));
      }
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else if (quantity <= _items[index].product.stock) {
        _items[index].quantity = quantity;
      }
    }
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0 && _items[index].quantity < _items[index].product.stock) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void toggleSaved(Product product) {
    final index = _savedItems.indexWhere((item) => item.id == product.id);
    if (index >= 0) {
      _savedItems.removeAt(index);
    } else {
      _savedItems.add(product);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}