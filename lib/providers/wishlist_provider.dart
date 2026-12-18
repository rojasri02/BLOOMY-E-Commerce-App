
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class WishlistProvider extends ChangeNotifier {
  static const String _storageKey = 'bloomy_wishlist';

  final List<ProductModel> _items = [];

  List<ProductModel> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  bool containsProduct(int productId) {
    return _items.any((product) => product.id == productId);
  }

  Future<void> loadWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      _items.clear();

      if (savedData != null && savedData.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(savedData);

        for (final item in decoded) {
          final product = ProductModel.fromJson(
            Map<String, dynamic>.from(item),
          );
          _items.add(product);
        }
      }
    } catch (e) {
      debugPrint('Wishlist loading error: $e');
    }

    notifyListeners();
  }

  Future<void> addToWishlist(ProductModel product) async {
    if (containsProduct(product.id)) return;

    _items.add(product);
    notifyListeners();

    await _saveWishlist();
  }

  Future<void> removeFromWishlist(int productId) async {
    _items.removeWhere((product) => product.id == productId);

    notifyListeners();

    await _saveWishlist();
  }

  Future<void> toggleWishlist(ProductModel product) async {
    if (containsProduct(product.id)) {
      await removeFromWishlist(product.id);
    } else {
      await addToWishlist(product);
    }
  }

  Future<void> clearWishlist() async {
    _items.clear();

    notifyListeners();

    await _saveWishlist();
  }

  Future<void> _saveWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final encoded = jsonEncode(
        _items.map((product) => {
          'id': product.id,
          'title': product.title,
          'description': product.description,
          'price': product.price,
          'discountPercentage': product.discountPercentage,
          'rating': product.rating,
          'stock': product.stock,
          'category': product.category,
          'thumbnail': product.thumbnail,
          'images': product.images,
        }).toList(),
      );

      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      debugPrint('Wishlist saving error: $e');
    }
  }
}
