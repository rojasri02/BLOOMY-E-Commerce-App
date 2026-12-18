
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';

import '../cart/cart_screen.dart';
import '../search/search_screen.dart';
import '../category_products/category_products_screen.dart';
import '../product_details/product_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const Color background = Color(0xFFFFF8F6);
  static const Color plum = Color(0xFF493541);
  static const Color rose = Color(0xFFB66D82);
  static const Color muted = Color(0xFFAA8995);

  int selectedCategory = 0;
  String selectedSort = 'Recommended';

  final List<Map<String, String>> categories = [
    {'name': 'All', 'value': ''},
    {'name': 'Beauty', 'value': 'Beauty & Makeup'},
    {'name': 'Fashion', 'value': 'Fashion & Clothing'},
    {'name': 'Electronics', 'value': 'Electronics'},
    {'name': 'Bags', 'value': 'Bags & Accessories'},
    {'name': 'Footwear', 'value': 'Footwear'},
    {'name': 'Jewellery', 'value': 'Jewellery'},
    {'name': 'Home', 'value': 'Home & Living'},
    {'name': 'Grocery', 'value': 'Grocery & Food'},
  ];

  static const Map<String, List<String>> categorySlugs = {
    'Beauty & Makeup': ['beauty', 'fragrances', 'skin-care'],
    'Fashion & Clothing': ['womens-dresses', 'mens-shirts', 'tops'],
    'Electronics': [
      'smartphones',
      'laptops',
      'tablets',
      'mobile-accessories',
    ],
    'Bags & Accessories': ['womens-bags', 'sunglasses'],
    'Footwear': ['mens-shoes', 'womens-shoes'],
    'Jewellery': ['womens-jewellery'],
    'Home & Living': [
      'furniture',
      'home-decoration',
      'kitchen-accessories',
    ],
    'Grocery & Food': ['groceries'],
  };

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<ProductProvider>();
        if (provider.products.isEmpty) {
          provider.loadAllProducts();
        }
      }
    });
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SearchScreen()),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartScreen()),
    );
  }

  void _openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(
          categoryName: category,
        ),
      ),
    );
  }

  void _openProductDetails(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: product),
      ),
    );
  }

  void _toggleWishlist(ProductModel product) {
    final wishlist = context.read<WishlistProvider>();
    final alreadyAdded = wishlist.containsProduct(product.id);

    wishlist.toggleWishlist(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadyAdded
              ? '${product.title} removed from wishlist'
              : '${product.title} added to wishlist',
        ),
        duration: const Duration(seconds: 1),
        backgroundColor: plum,
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
        final options = [
          'Recommended',
          'Price: Low to High',
          'Price: High to Low',
          'Top Rated',
        ];

        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: SizedBox(
                  width: 40,
                  child: Divider(thickness: 4),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Sort Products',
                style: TextStyle(
                  color: plum,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ...options.map((option) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    option,
                    style: const TextStyle(
                      color: plum,
                      fontSize: 14,
                    ),
                  ),
                  trailing: selectedSort == option
                      ? const Icon(
                    Icons.check_circle_rounded,
                    color: rose,
                  )
                      : const Icon(
                    Icons.circle_outlined,
                    color: muted,
                  ),
                  onTap: () {
                    setState(() {
                      selectedSort = option;
                    });
                    Navigator.pop(sheetContext);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  List<ProductModel> _getProducts(List<ProductModel> allProducts) {
    List<ProductModel> result = List<ProductModel>.from(allProducts);

    if (selectedCategory != 0) {
      final category = categories[selectedCategory]['value']!;
      final slugs = categorySlugs[category] ?? [];

      result = result.where((product) {
        return slugs.contains(product.category);
      }).toList();
    }

    switch (selectedSort) {
      case 'Price: Low to High':
        result.sort(
              (a, b) => a.discountedPrice.compareTo(b.discountedPrice),
        );
        break;

      case 'Price: High to Low':
        result.sort(
              (a, b) => b.discountedPrice.compareTo(a.discountedPrice),
        );
        break;

      case 'Top Rated':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            final products = _getProducts(provider.products);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(cartCount),
                        const SizedBox(height: 25),
                        const Text(
                          'THE BLOOMY COLLECTION',
                          style: TextStyle(
                            color: rose,
                            fontSize: 9,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Find Your Style.',
                          style: TextStyle(
                            color: plum,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'A little something lovely for every day.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSearch(),
                        const SizedBox(height: 25),
                        _buildCategoryTitle(),
                        const SizedBox(height: 13),
                        _buildCategoryChips(),
                        const SizedBox(height: 25),
                        _buildCollectionBanner(),
                        const SizedBox(height: 25),
                        _buildResultsHeader(products.length),
                      ],
                    ),
                  ),
                ),
                if (provider.isLoading && provider.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(color: rose),
                    ),
                  )
                else if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 20, 30),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          return _productCard(products[index]);
                        },
                        childCount: products.length,
                      ),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 13,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.61,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int cartCount) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BLOOMY / SHOP',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Explore',
                style: TextStyle(
                  color: plum,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        _headerButton(
          Icons.shopping_bag_outlined,
          onTap: _openCart,
          count: cartCount,
        ),
      ],
    );
  }

  Widget _headerButton(
      IconData icon, {
        required VoidCallback onTap,
        int count = 0,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFF0E2E7)),
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: plum, size: 21),
            if (count > 0)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: rose,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return InkWell(
      onTap: _openSearch,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: 53,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFF0E2E7)),
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, color: rose, size: 22),
            SizedBox(width: 11),
            Expanded(
              child: Text(
                'Search beauty, fashion, gadgets...',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTitle() {
    return const Row(
      children: [
        Text(
          'Shop by category',
          style: TextStyle(
            color: plum,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        Spacer(),
        Icon(Icons.grid_view_rounded, color: rose, size: 18),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 41,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = selectedCategory == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 17),
              decoration: BoxDecoration(
                color: selected ? plum : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: selected ? plum : const Color(0xFFF0E2E7),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                categories[index]['name']!,
                style: TextStyle(
                  color: selected ? Colors.white : plum,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCollectionBanner() {
    return Container(
      height: 112,
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF4DDE6),
            Color(0xFFEAE0F2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'A LITTLE MORE YOU',
                  style: TextStyle(
                    color: rose,
                    fontSize: 8,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Discover your\nnext favourite.',
                  style: TextStyle(
                    color: plum,
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFB66D82),
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'All the lovely finds',
            style: TextStyle(
              color: plum,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          '$count products',
          style: const TextStyle(
            color: muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: _showSortOptions,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF0E2E7)),
            ),
            child: const Row(
              children: [
                Icon(Icons.swap_vert_rounded, color: rose, size: 17),
                SizedBox(width: 4),
                Text(
                  'Sort',
                  style: TextStyle(
                    color: plum,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _productCard(ProductModel product) {
    return Consumer<WishlistProvider>(
      builder: (context, wishlist, child) {
        final isWishlisted = wishlist.containsProduct(product.id);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xFFF0E5E9)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF79586A).withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => _openProductDetails(product),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                          child: product.thumbnail.isEmpty
                              ? Container(
                            color: const Color(0xFFF5E9ED),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: rose,
                              size: 38,
                            ),
                          )
                              : CachedNetworkImage(
                            imageUrl: product.thumbnail,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => Container(
                              color: const Color(0xFFF5E9ED),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: rose,
                                ),
                              ),
                            ),
                            errorWidget: (_, _, _) => Container(
                              color: const Color(0xFFF5E9ED),
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: rose,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (product.discountPercentage > 0)
                      Positioned(
                        top: 9,
                        left: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: rose,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => _toggleWishlist(product),
                        child: Container(
                          height: 34,
                          width: 34,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: rose,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _openProductDetails(product),
                        child: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: plum,
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFE9AE54),
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '₹${product.discountedPrice.toStringAsFixed(0)}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: rose,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              '₹${product.price.toStringAsFixed(0)}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 9,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 31,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            context.read<CartProvider>().addToCart(product);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${product.title} added to bag',
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: plum,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: plum,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: const Text(
                            'ADD TO BAG  +',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            color: rose,
            size: 45,
          ),
          SizedBox(height: 12),
          Text(
            'No products found',
            style: TextStyle(
              color: plum,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Try another category.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
