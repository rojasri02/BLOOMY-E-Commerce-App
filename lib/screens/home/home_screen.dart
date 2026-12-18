
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../models/product_model.dart';

import '../category_products/category_products_screen.dart';
import '../cart/cart_screen.dart';
import '../search/search_screen.dart';
import '../catalog/catalog_screen.dart';
import '../wishlist/wishlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color background = Color(0xFFFFF8F6);
  static const Color plum = Color(0xFF493541);
  static const Color rose = Color(0xFFB66D82);
  static const Color muted = Color(0xFFAA8995);
  static const Color lightPink = Color(0xFFF7E4EB);

  static const int homeProductsLimit = 30;

  static const List<Map<String, dynamic>> categories = [
    {
      'name': 'Beauty',
      'category': 'Beauty & Makeup',
      'image': 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=500',
      'icon': Icons.spa_rounded,
    },
    {
      'name': 'Fashion',
      'category': 'Fashion & Clothing',
      'image': 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=500',
      'icon': Icons.checkroom_rounded,
    },
    {
      'name': 'Electronics',
      'category': 'Electronics',
      'image': 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
      'icon': Icons.headphones_rounded,
    },
    {
      'name': 'Bags',
      'category': 'Bags & Accessories',
      'image': 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=500',
      'icon': Icons.shopping_bag_rounded,
    },
    {
      'name': 'Footwear',
      'category': 'Footwear',
      'image': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
      'icon': Icons.directions_walk_rounded,
    },
    {
      'name': 'Jewellery',
      'category': 'Jewellery',
      'image': 'https://images.unsplash.com/photo-1611652022419-a9419f74343d?w=500',
      'icon': Icons.diamond_rounded,
    },
    {
      'name': 'Home',
      'category': 'Home & Living',
      'image': 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?w=500',
      'icon': Icons.chair_rounded,
    },
    {
      'name': 'Grocery',
      'category': 'Grocery & Food',
      'image': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500',
      'icon': Icons.local_grocery_store_rounded,
    },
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
        context.read<ProductProvider>().loadAllProducts();
      }
    });
  }

  void _openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(categoryName: category),
      ),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _openWishlist() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WishlistScreen()),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openCatalog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CatalogScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;
    final wishlistCount = context.watch<WishlistProvider>().itemCount;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 30),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(cartCount, wishlistCount),
                  const SizedBox(height: 22),
                  _buildSearch(),
                  const SizedBox(height: 22),
                  _buildHero(),
                  const SizedBox(height: 30),
                  _buildSectionTitle(
                    'Explore categories',
                    'See all',
                    _openCatalog,
                  ),
                  const SizedBox(height: 16),
                  _buildCategories(),
                  const SizedBox(height: 30),
                  _buildCategorySections(),
                  const SizedBox(height: 20),
                  _buildFooter(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int cartCount, int wishlistCount) {
    return Row(
      children: [
        Container(
          height: 52,
          width: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF6DDE7), Color(0xFFEBDCF2)],
            ),
            borderRadius: BorderRadius.circular(19),
          ),
          child: const Icon(
            Icons.local_florist_rounded,
            color: rose,
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR LITTLE HAPPY PLACE',
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1.5,
                  color: muted,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Hello, Roja! ✨',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: plum,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Find something lovely today',
                style: TextStyle(fontSize: 10, color: muted),
              ),
            ],
          ),
        ),
        _roundButton(
          Icons.favorite_rounded,
          onTap: _openWishlist,
          count: wishlistCount,
          iconColor: rose,
        ),
        const SizedBox(width: 8),
        _roundButton(
          Icons.shopping_bag_outlined,
          onTap: _openCart,
          count: cartCount,
        ),
      ],
    );
  }

  Widget _roundButton(
      IconData icon, {
        required VoidCallback onTap,
        int count = 0,
        Color iconColor = plum,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0E2E7)),
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: iconColor, size: 21),
            if (count > 0)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: rose,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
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
      borderRadius: BorderRadius.circular(19),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFF0E2E7)),
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, color: rose, size: 23),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Search beauty, fashion, gadgets...',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ),
            Icon(Icons.tune_rounded, color: rose, size: 21),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7DDE8), Color(0xFFE9DDF2)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 175,
            child: CachedNetworkImage(
              imageUrl:
              'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=700',
              fit: BoxFit.cover,
              placeholder: (_, __) => const SizedBox(),
              errorWidget: (_, __, ___) => const SizedBox(),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFFF5DDE8),
                    const Color(0xFFF5DDE8).withValues(alpha: 0.98),
                    const Color(0xFFF5DDE8).withValues(alpha: 0.05),
                  ],
                  stops: const [0, 0.52, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 15,
            left: 19,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '✦  THE BLOOMY EDIT',
                style: TextStyle(
                  color: rose,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 59,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find your\nbeautiful things.',
                  style: TextStyle(
                    color: plum,
                    fontSize: 25,
                    height: 1.13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Little finds, lovely moments.',
                  style: TextStyle(
                    color: Color(0xFF775B68),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: _openCatalog,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: plum,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'SHOP NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 13,
            right: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Made for you ♡',
                style: TextStyle(
                  color: plum,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      String title,
      String action,
      VoidCallback onTap,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: plum,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 5,
              horizontal: 3,
            ),
            child: Row(
              children: [
                Text(
                  action,
                  style: const TextStyle(
                    color: rose,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 10,
                  color: rose,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 13),
        itemBuilder: (context, index) {
          final category = categories[index];

          return GestureDetector(
            onTap: () => _openCategory(
              category['category'] as String,
            ),
            child: SizedBox(
              width: 88,
              child: Column(
                children: [
                  Container(
                    height: 88,
                    width: 88,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: const Color(0xFFF0E2E7),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CachedNetworkImage(
                        imageUrl: category['image'] as String,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            _categoryPlaceholder(category),
                        errorWidget: (_, __, ___) =>
                            _categoryPlaceholder(category),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    category['name'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: plum,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _categoryPlaceholder(Map<String, dynamic> category) {
    return Container(
      color: lightPink,
      child: Icon(
        category['icon'] as IconData,
        color: rose,
        size: 28,
      ),
    );
  }

  Widget _buildCategorySections() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.products.isEmpty) {
          return const SizedBox(
            height: 180,
            child: Center(
              child: CircularProgressIndicator(color: rose),
            ),
          );
        }

        if (provider.products.isEmpty) {
          return _emptyProducts();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductSection(
              'Beauty & Makeup',
              'Glow up your everyday ✨',
              provider.products,
            ),
            _buildProductSection(
              'Fashion & Clothing',
              'Your style, your story ♡',
              provider.products,
            ),
            _buildProductSection(
              'Electronics',
              'Smart picks for you',
              provider.products,
            ),
            _buildProductSection(
              'Bags & Accessories',
              'Carry your style',
              provider.products,
            ),
            _buildProductSection(
              'Footwear',
              'Step out in style',
              provider.products,
            ),
            _buildProductSection(
              'Jewellery',
              'A little extra sparkle',
              provider.products,
            ),
            _buildProductSection(
              'Home & Living',
              'Make your space lovely',
              provider.products,
            ),
            _buildProductSection(
              'Grocery & Food',
              'Everyday essentials',
              provider.products,
            ),
          ],
        );
      },
    );
  }

  bool _belongsToCategory(
      ProductModel product,
      String category,
      ) {
    final productCategory =
    product.category.trim().toLowerCase();

    final targetCategory = category.trim().toLowerCase();

    final slugs = categorySlugs[category] ?? [];

    // Direct friendly category match.
    if (productCategory == targetCategory) {
      return true;
    }

    // API slug match.
    if (slugs.any(
          (slug) => slug.toLowerCase() == productCategory,
    )) {
      return true;
    }

    // Local products may use a category with a different
    // spelling or spacing.
    final normalizedProductCategory =
    productCategory.replaceAll('&', 'and').replaceAll(' ', '');

    final normalizedTargetCategory =
    targetCategory.replaceAll('&', 'and').replaceAll(' ', '');

    return normalizedProductCategory ==
        normalizedTargetCategory;
  }

  Widget _buildProductSection(
      String category,
      String subtitle,
      List<ProductModel> allProducts,
      ) {
    final products = allProducts
        .where(
          (product) => _belongsToCategory(product, category),
    )
        .take(homeProductsLimit)
        .toList();

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            category,
            'See all',
                () => _openCategory(category),
          ),
          const SizedBox(height: 5),
          Text(
            '$subtitle  •  ${products.length} products',
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, __) =>
              const SizedBox(width: 14),
              itemBuilder: (context, index) =>
                  _productCard(products[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(ProductModel product) {
    final isWishlisted = context
        .watch<WishlistProvider>()
        .containsProduct(product.id);

    final hasImage = product.thumbnail.trim().isNotEmpty;

    return Container(
      width: 172,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFF0E5E9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF79586A)
                .withValues(alpha: 0.07),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 178,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: hasImage
                        ? CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          _productImagePlaceholder(),
                      errorWidget: (_, __, ___) =>
                          _productImagePlaceholder(),
                    )
                        : _productImagePlaceholder(),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: rose,
                      borderRadius: BorderRadius.circular(8),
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
                  top: 9,
                  right: 9,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        final wishlist =
                        context.read<WishlistProvider>();

                        final wasAdded =
                        !wishlist.containsProduct(product.id);

                        wishlist.toggleWishlist(product);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              wasAdded
                                  ? 'Added to wishlist ♡'
                                  : 'Removed from wishlist',
                            ),
                            backgroundColor: plum,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: SizedBox(
                        height: 35,
                        width: 35,
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isWishlisted ? rose : muted,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                11,
                10,
                11,
                10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: plum,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFE9AE54),
                        size: 15,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '₹${product.discountedPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: rose,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '₹${product.price.toStringAsFixed(0)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 9,
                            decoration:
                            TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 33,
                    child: ElevatedButton(
                      onPressed: () {
                        context
                            .read<CartProvider>()
                            .addToCart(product);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Added to your shopping bag ♡',
                            ),
                            duration: Duration(seconds: 1),
                            backgroundColor: plum,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: plum,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        'ADD TO BAG  +',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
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
  }

  Widget _productImagePlaceholder() {
    return Container(
      color: lightPink,
      child: const Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: rose,
          size: 48,
        ),
      ),
    );
  }

  Widget _emptyProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: rose,
            size: 34,
          ),
          SizedBox(height: 10),
          Text(
            'Products are unavailable right now.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Column(
        children: [
          Icon(
            Icons.favorite_rounded,
            color: Color(0xFFD99EAF),
            size: 22,
          ),
          SizedBox(height: 8),
          Text(
            'A little joy in every BLOOMY order',
            style: TextStyle(
              color: muted,
              fontSize: 11,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Made with love ♡',
            style: TextStyle(
              color: muted,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
