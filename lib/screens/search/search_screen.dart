
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../theme/app_theme.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../wishlist/wishlist_screen.dart';
import '../product_details/product_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  String query = '';
  List<ProductModel> results = [];
  bool isSearching = false;
  String? searchError;
  int searchRequestId = 0;

  final List<String> popularSearches = [
    'Dress',
    'Lipstick',
    'Shoes',
    'Bags',
    'Skincare',
    'Electronics',
    'Jewellery',
    'Furniture',
    'Groceries',
    'Beauty',
  ];

  Future<void> _runSearch(String value) async {
    final searchText = value.trim();
    final requestId = ++searchRequestId;

    if (searchText.isEmpty) {
      setState(() {
        results = [];
        isSearching = false;
        searchError = null;
      });
      return;
    }

    setState(() {
      isSearching = true;
      searchError = null;
    });

    try {
      final foundProducts = await ProductService.searchProducts(searchText);

      if (!mounted || requestId != searchRequestId) return;

      setState(() {
        results = foundProducts;
        isSearching = false;
      });
    } catch (e) {
      if (!mounted || requestId != searchRequestId) return;

      setState(() {
        results = [];
        isSearching = false;
        searchError = 'Unable to load products. Please try again.';
      });
    }
  }

  void selectSearch(String value) {
    searchController.text = value;

    setState(() {
      query = value;
    });

    _runSearch(value);
  }

  void clearSearch() {
    searchController.clear();
    searchRequestId++;

    setState(() {
      query = '';
      results = [];
      isSearching = false;
      searchError = null;
    });
  }

  void _openProductDetails(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: product),
      ),
    );
  }

  void _addToBag(ProductModel product) {
    context.read<CartProvider>().addToCart(product);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.title} added to your bag'),
          backgroundColor: AppTheme.primaryPink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _toggleWishlist(ProductModel product) {
    final wishlist = context.read<WishlistProvider>();

    wishlist.toggleWishlist(product);

    if (!mounted) return;

    final added = wishlist.containsProduct(product.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${product.title} added to wishlist'
                : '${product.title} removed from wishlist',
          ),
          backgroundColor: AppTheme.primaryPink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DISCOVER BLOOMY',
                          style: TextStyle(
                            color: AppTheme.primaryPink,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Find your favourites',
                          style: TextStyle(
                            color: AppTheme.warmBrown,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WishlistScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          color: AppTheme.primaryPink,
                          size: 27,
                        ),
                      ),
                      if (wishlist.itemCount > 0)
                        Positioned(
                          right: 2,
                          top: 1,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(
                              minWidth: 17,
                              minHeight: 17,
                            ),
                            decoration: const BoxDecoration(
                              color: Colors.pink,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              wishlist.itemCount > 99
                                  ? '99+'
                                  : '${wishlist.itemCount}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: AppTheme.lightPink),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      query = value;
                    });
                    _runSearch(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search dresses, shoes, skincare...',
                    hintStyle: const TextStyle(
                      color: AppTheme.softText,
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.primaryPink,
                    ),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                      onPressed: clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppTheme.softText,
                      ),
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Expanded(
              child: query.trim().isEmpty
                  ? _buildPopularSearches()
                  : _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (isSearching) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryPink,
        ),
      );
    }

    if (searchError != null) {
      return Center(
        child: Text(
          searchError!,
          style: const TextStyle(color: AppTheme.softText),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '${results.length} products found',
            style: const TextStyle(
              color: AppTheme.warmBrown,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: results.isEmpty
              ? _buildEmptySearch()
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: results.length,
            itemBuilder: (context, index) {
              return _buildProductCard(results[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularSearches() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Searches',
            style: TextStyle(
              color: AppTheme.warmBrown,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: popularSearches.map((item) {
              return GestureDetector(
                onTap: () => selectSearch(item),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.lightPink),
                  ),
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppTheme.warmBrown,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 45),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 65,
                  color: AppTheme.primaryPink.withValues(alpha: 0.65),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Find Something Lovely',
                  style: TextStyle(
                    color: AppTheme.warmBrown,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Search products from all your favourite categories.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.softText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Consumer2<CartProvider, WishlistProvider>(
      builder: (context, cart, wishlist, child) {
        final quantity = cart.getQuantity(product.id);
        final isWishlisted = wishlist.containsProduct(product.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 13),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppTheme.lightPink),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => _openProductDetails(product),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    height: 100,
                    width: 88,
                    color: AppTheme.lightPink,
                    child: product.thumbnail.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.primaryPink,
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                      const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppTheme.primaryPink,
                      ),
                    )
                        : const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppTheme.primaryPink,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _openProductDetails(product),
                            child: Text(
                              product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.warmBrown,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => _toggleWishlist(product),
                          icon: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isWishlisted
                                ? Colors.pink
                                : AppTheme.softText,
                            size: 21,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.category.replaceAll('-', ' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.softText,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Text(
                          '₹${product.discountedPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.primaryPink,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 7),
                        if (product.discountPercentage > 0)
                          Text(
                            '₹${product.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppTheme.softText,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => _addToBag(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          quantity > 0 ? 'Add More ($quantity)' : 'Add to Bag',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 55,
              color: AppTheme.primaryPink.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 15),
            const Text(
              'No products found',
              style: TextStyle(
                color: AppTheme.warmBrown,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try another product name or category.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.softText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
