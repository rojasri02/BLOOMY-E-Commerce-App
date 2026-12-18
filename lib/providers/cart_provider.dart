
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.discountedPrice * quantity;
}

class CartProvider extends ChangeNotifier {
  static const String _storageKey = 'bloomy_cart_items';

  final Map<int, CartItem> _items = {};

  bool _isLoaded = false;

  List<CartItem> get items => _items.values.toList();

  int get itemCount {
    return _items.values.fold(
      0,
          (total, item) => total + item.quantity,
    );
  }

  double get totalAmount {
    return _items.values.fold(
      0.0,
          (total, item) => total + item.totalPrice,
    );
  }

  bool get isEmpty => _items.isEmpty;

  bool get isLoaded => _isLoaded;

  // Restore saved cart when app starts.
  Future<void> loadCart() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCart = prefs.getString(_storageKey);

      _items.clear();

      if (savedCart != null && savedCart.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(savedCart);

        for (final entry in decoded) {
          final data = Map<String, dynamic>.from(entry);

          final product = ProductModel.fromJson(
            Map<String, dynamic>.from(data['product']),
          );

          final quantity = (data['quantity'] as num?)?.toInt() ?? 1;

          if (quantity > 0) {
            _items[product.id] = CartItem(
              product: product,
              quantity: quantity,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
      _items.clear();
    }

    _isLoaded = true;
    notifyListeners();
  }

  // Save current cart to device storage.
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedItems = _items.values.map((item) {
        return {
          'product': {
            'id': item.product.id,
            'title': item.product.title,
            'description': item.product.description,
            'price': item.product.price,
            'discountPercentage': item.product.discountPercentage,
            'rating': item.product.rating,
            'stock': item.product.stock,
            'category': item.product.category,
            'thumbnail': item.product.thumbnail,
            'images': item.product.images,
          },
          'quantity': item.quantity,
        };
      }).toList();

      await prefs.setString(
        _storageKey,
        jsonEncode(savedItems),
      );
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // Add a product to cart.
  void addToCart(ProductModel product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(
        product: product,
      );
    }

    notifyListeners();
    _saveCart();
  }

  // Increase product quantity.
  void increaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    _items[productId]!.quantity++;

    notifyListeners();
    _saveCart();
  }

  // Decrease product quantity.
  void decreaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity--;
    } else {
      _items.remove(productId);
    }

    notifyListeners();
    _saveCart();
  }

  // Remove a product completely.
  void removeFromCart(int productId) {
    _items.remove(productId);

    notifyListeners();
    _saveCart();
  }

  // Clear the entire cart.
  void clearCart() {
    _items.clear();

    notifyListeners();
    _saveCart();
  }

  // Check whether a product is already in cart.
  bool containsProduct(int productId) {
    return _items.containsKey(productId);
  }

  // Get quantity of a product.
  int getQuantity(int productId) {
    return _items[productId]?.quantity ?? 0;
  }
}
