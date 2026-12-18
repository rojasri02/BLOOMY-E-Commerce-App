
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';
import '../data/local_product_data.dart';

class ProductService {
  static const String baseUrl = 'https://dummyjson.com';
  static const int productsPerCategory = 30;

  static const Map<String, List<String>> categorySlugs = {
    'Fashion & Clothing': [
      'womens-dresses',
      'mens-shirts',
      'tops',
    ],
    'Beauty & Makeup': [
      'beauty',
      'fragrances',
      'skin-care',
    ],
    'Electronics': [
      'smartphones',
      'laptops',
      'tablets',
      'mobile-accessories',
    ],
    'Bags & Accessories': [
      'womens-bags',
      'sunglasses',
    ],
    'Footwear': [
      'mens-shoes',
      'womens-shoes',
    ],
    'Home & Living': [
      'furniture',
      'home-decoration',
      'kitchen-accessories',
    ],
    'Jewellery': [
      'womens-jewellery',
    ],
    'Grocery & Food': [
      'groceries',
    ],
  };

  static const Map<String, String> categoryAliases = {
    'fashion': 'Fashion & Clothing',
    'clothing': 'Fashion & Clothing',
    'dress': 'Fashion & Clothing',
    'dresses': 'Fashion & Clothing',

    'beauty': 'Beauty & Makeup',
    'makeup': 'Beauty & Makeup',
    'cosmetics': 'Beauty & Makeup',

    'electronics': 'Electronics',
    'electronic': 'Electronics',
    'mobile': 'Electronics',
    'phones': 'Electronics',
    'laptop': 'Electronics',

    'bags': 'Bags & Accessories',
    'bag': 'Bags & Accessories',
    'accessories': 'Bags & Accessories',
    'sunglasses': 'Bags & Accessories',

    'footwear': 'Footwear',
    'shoes': 'Footwear',
    'shoe': 'Footwear',
    'sandals': 'Footwear',

    'furniture': 'Home & Living',
    'home': 'Home & Living',
    'living': 'Home & Living',
    'home living': 'Home & Living',
    'decoration': 'Home & Living',
    'kitchen': 'Home & Living',

    'jewellery': 'Jewellery',
    'jewelry': 'Jewellery',
    'jewels': 'Jewellery',

    'grocery': 'Grocery & Food',
    'groceries': 'Grocery & Food',
    'food': 'Grocery & Food',
    'groceries food': 'Grocery & Food',
  };

  static const Map<String, List<String>> searchAliases = {
    'lipstick': ['lip gloss', 'lip balm'],
    'lip gloss': ['lipstick', 'lip balm'],
    'lip balm': ['lipstick', 'lip gloss'],

    'skincare': [
      'moisturizer',
      'serum',
      'face wash',
      'cleanser',
      'sunscreen',
      'toner',
      'aloe vera',
      'night cream',
      'face scrub',
      'face mask',
      'under eye',
      'makeup remover',
    ],

    'skin care': [
      'moisturizer',
      'serum',
      'face wash',
      'cleanser',
      'sunscreen',
      'toner',
      'aloe vera',
      'night cream',
      'face scrub',
      'face mask',
    ],

    'skin': [
      'moisturizer',
      'serum',
      'face wash',
      'cleanser',
      'sunscreen',
      'toner',
      'aloe vera',
      'night cream',
      'face scrub',
    ],

    'makeup': [
      'lipstick',
      'lip gloss',
      'foundation',
      'mascara',
      'eyeliner',
      'primer',
      'concealer',
      'blush',
      'nail polish',
      'makeup brush',
    ],

    'shoes': [
      'sneakers',
      'sandals',
      'flats',
      'heels',
      'boots',
      'loafers',
      'slippers',
    ],

    'shoe': [
      'sneakers',
      'sandals',
      'flats',
      'heels',
      'boots',
      'loafers',
    ],

    'bags': [
      'handbag',
      'backpack',
      'tote',
      'purse',
      'wallet',
      'clutch',
      'sling bag',
    ],

    'bag': [
      'handbag',
      'backpack',
      'tote',
      'purse',
      'wallet',
      'clutch',
    ],

    'jewellery': [
      'necklace',
      'earrings',
      'bracelet',
      'ring',
      'pendant',
      'anklet',
      'bangles',
    ],

    'jewelry': [
      'necklace',
      'earrings',
      'bracelet',
      'ring',
      'pendant',
      'anklet',
    ],
  };

  // Fetch all API products and local products.
  static Future<List<ProductModel>> getAllProducts() async {
    List<ProductModel> apiProducts = [];

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/products?limit=0'))
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List products = data['products'] ?? [];

        apiProducts = products
            .map((item) => ProductModel.fromJson(item))
            .toList();
      }
    } catch (error) {
      // Local products will still be returned.
    }

    return _removeDuplicates([
      ...apiProducts,
      ..._getAllLocalProducts(),
    ]);
  }

  // Fetch products from one API category.
  static Future<List<ProductModel>> _fetchCategory(
      String slug,
      ) async {
    try {
      final response = await http
          .get(
        Uri.parse('$baseUrl/products/category/$slug?limit=0'),
      )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);
      final List products = data['products'] ?? [];

      return products
          .map((item) => ProductModel.fromJson(item))
          .toList();
    } catch (error) {
      return [];
    }
  }

  // Fetch API and local products by category.
  static Future<List<ProductModel>> getProductsByCategory(
      String category,
      ) async {
    final slugs = categorySlugs[category] ?? [];

    List<ProductModel> apiProducts = [];

    if (slugs.isNotEmpty) {
      final results = await Future.wait(
        slugs.map((slug) => _fetchCategory(slug)),
      );

      for (final result in results) {
        apiProducts.addAll(result);
      }
    }

    final localProducts = LocalProductData.getProducts(category);

    final combinedProducts = _removeDuplicates([
      ...apiProducts,
      ...localProducts,
    ]);

    return combinedProducts.take(productsPerCategory).toList();
  }

  // Search API and local products.
  static Future<List<ProductModel>> searchProducts(
      String query,
      ) async {
    final searchText = query.trim().toLowerCase();

    if (searchText.isEmpty) {
      return getAllProducts();
    }

    // Category search.
    final matchedCategory = categoryAliases[searchText];

    if (matchedCategory != null) {
      return getProductsByCategory(matchedCategory);
    }

    List<ProductModel> apiProducts = [];

    try {
      final encodedQuery = Uri.encodeComponent(query.trim());

      final response = await http
          .get(
        Uri.parse('$baseUrl/products/search?q=$encodedQuery'),
      )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List products = data['products'] ?? [];

        apiProducts = products
            .map((item) => ProductModel.fromJson(item))
            .toList();
      }
    } catch (error) {
      // Local search will still work.
    }

    final allProducts = _removeDuplicates([
      ...apiProducts,
      ..._getAllLocalProducts(),
    ]);

    final relatedKeywords = searchAliases[searchText] ?? [];

    return allProducts.where((product) {
      final title = product.title.toLowerCase();
      final description = product.description.toLowerCase();
      final category = product.category.toLowerCase();

      final directMatch =
          title.contains(searchText) ||
              description.contains(searchText) ||
              category.contains(searchText);

      final relatedMatch = relatedKeywords.any(
            (keyword) =>
        title.contains(keyword) ||
            description.contains(keyword),
      );

      return directMatch || relatedMatch;
    }).toList();
  }

  // Collect every local category product.
  static List<ProductModel> _getAllLocalProducts() {
    final List<ProductModel> products = [];

    for (final category in LocalProductData.productNames.keys) {
      products.addAll(
        LocalProductData.getProducts(category),
      );
    }

    return products;
  }

  // Remove duplicate IDs.
  static List<ProductModel> _removeDuplicates(
      List<ProductModel> products,
      ) {
    final Map<int, ProductModel> uniqueProducts = {};

    for (final product in products) {
      uniqueProducts[product.id] = product;
    }

    return uniqueProducts.values.toList();
  }
}
