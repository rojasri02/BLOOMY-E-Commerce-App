
import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> _categoryProducts = [];

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = '';

  List<ProductModel> get products => _products;
  List<ProductModel> get categoryProducts => _categoryProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;

  // Load all products
  Future<void> loadAllProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await ProductService.getAllProducts();

      debugPrint('TOTAL PRODUCTS: ${_products.length}');
      debugPrint(
        'PRODUCTS WITH IMAGES: ${_products.where((p) => p.thumbnail.isNotEmpty).length}',
      );

      if (_products.isEmpty) {
        _errorMessage = 'No products found. Please check your internet.';
      }
    } catch (error, stackTrace) {
      _errorMessage = 'Unable to load products. Please try again.';
      debugPrint('PRODUCT LOADING ERROR: $error');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load products by category
  Future<void> loadCategoryProducts(String category) async {
    _selectedCategory = category;
    _isLoading = true;
    _errorMessage = null;
    _categoryProducts = [];

    notifyListeners();

    try {
      _categoryProducts =
      await ProductService.getProductsByCategory(category);

      debugPrint('CATEGORY: $category');
      debugPrint('CATEGORY PRODUCTS: ${_categoryProducts.length}');
      debugPrint(
        'CATEGORY IMAGES: ${_categoryProducts.where((p) => p.thumbnail.isNotEmpty).length}',
      );
    } catch (error, stackTrace) {
      _errorMessage = 'Unable to load this category.';
      debugPrint('CATEGORY ERROR: $error');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search products
  Future<void> searchProducts(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categoryProducts = await ProductService.searchProducts(query);

      debugPrint('SEARCH RESULTS: ${_categoryProducts.length}');
    } catch (error, stackTrace) {
      _errorMessage = 'Search failed. Please try again.';
      debugPrint('SEARCH ERROR: $error');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear category selection
  void clearCategory() {
    _selectedCategory = '';
    _categoryProducts = [];
    notifyListeners();
  }
}
