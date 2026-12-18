
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../theme/app_theme.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../wishlist/wishlist_screen.dart';
import '../product_details/product_details_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Beauty',
    'Fashion',
    'Electronics',
    'Bags',
    'Footwear',
    'Jewellery',
    'Home',
    'Grocery',
  ];

  final Map<String, List<String>> categorySlugs = {
    'Beauty': ['beauty', 'fragrances', 'skin-care'],
    'Fashion': ['womens-dresses', 'mens-shirts', 'tops'],
    'Electronics': [
      'smartphones',
      'laptops',
      'tablets',
      'mobile-accessories',
    ],
    'Bags': ['womens-bags', 'sunglasses'],
    'Footwear': ['mens-shoes', 'womens-shoes'],
    'Jewellery': ['womens-jewellery'],
    'Home': ['furniture', 'home-decoration', 'kitchen-accessories'],
    'Grocery': ['groceries'],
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

  List<ProductModel> _getFilteredProducts(
      List<ProductModel> products,
      ) {
    if (selectedCategory == 'All') return products;

    final slugs = categorySlugs[selectedCategory] ?? [];

    return products.where((product) {
      final category = product.category.toLowerCase();

      // API category matching
      if (slugs.contains(category)) return true;

      // Local product category matching
      switch (selectedCategory) {
        case 'Beauty':
          return category.contains('beauty') ||
              category.contains('makeup') ||
              category.contains('fragrance') ||
              category.contains('skin');

        case 'Fashion':
          return category.contains('fashion') ||
              category.contains('clothing') ||
              category.contains('dress') ||
              category.contains('shirt') ||
              category.contains('tops');

        case 'Electronics':
          return category.contains('electronic') ||
              category.contains('smartphone') ||
              category.contains('laptop') ||
              category.contains('tablet');

        case 'Bags':
          return category.contains('bag') ||
              category.contains('accessories');

        case 'Footwear':
          return category.contains('footwear') ||
              category.contains('shoe');

        case 'Jewellery':
          return category.contains('jewellery') ||
              category.contains('jewelry');

        case 'Home':
          return category.contains('home') ||
              category.contains('furniture') ||
              category.contains('kitchen');

        case 'Grocery':
          return category.contains('grocery') ||
              category.contains('food');

        default:
          return false;
      }
    }).toList();
  }

  void _openProductDetails(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(
          product: product,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final cartProvider = context.watch<CartProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();

    final products = _getFilteredProducts(productProvider.products);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        backgroundColor: AppTheme.cream,
        elevation: 0,
        title: const Text(
          'Explore Shop',
          style: TextStyle(
            color: AppTheme.warmBrown,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WishlistScreen(),
                ),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.favorite_border_rounded,
                  color: Colors.pink,
                  size: 25,
                ),
                if (wishlistProvider.itemCount > 0)
                  Positioned(
                    right: -7,
                    top: -7,
                    child: _countBadge(wishlistProvider.itemCount),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Cart',
                onPressed: () {
                  Navigator.pushNamed(context, '/cart');
                },
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppTheme.warmBrown,
                  size: 25,
                ),
              ),
              if (cartProvider.itemCount > 0)
                Positioned(
                  right: 1,
                  top: 1,
                  child: _countBadge(cartProvider.itemCount),
                ),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategoryList(),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedCategory == 'All'
                      ? 'All Products'
                      : selectedCategory,
                  style: const TextStyle(
                    color: AppTheme.warmBrown,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${products.length} items',
                  style: const TextStyle(
                    color: AppTheme.softText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: productProvider.isLoading && products.isEmpty
                ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryPink,
              ),
            )
                : productProvider.errorMessage != null &&
                products.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: AppTheme.softText,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      productProvider.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        productProvider.loadAllProducts();
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
                : products.isEmpty
                ? const Center(
              child: Text(
                'No products found in this category.',
                style: TextStyle(
                  color: AppTheme.softText,
                ),
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.fromLTRB(
                16, 4, 16, 20,
              ),
              itemCount: products.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 13,
                mainAxisSpacing: 15,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, index) {
                return _buildProductCard(products[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) {
              setState(() {
                selectedCategory = category;
              });
            },
            selectedColor: AppTheme.primaryPink,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : AppTheme.warmBrown,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: () => _openProductDetails(product),
                  child: product.thumbnail.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      color: AppTheme.lightPink,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryPink,
                        ),
                      ),
                    ),
                    errorWidget: (_, _, _) => Container(
                      color: AppTheme.lightPink,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppTheme.softText,
                      ),
                    ),
                  )
                      : Container(
                    color: AppTheme.lightPink,
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 45,
                      color: AppTheme.primaryPink,
                    ),
                  ),
                ),

                // Wishlist button
                Positioned(
                  top: 9,
                  right: 9,
                  child: Consumer<WishlistProvider>(
                    builder: (context, wishlist, child) {
                      final isWishlisted =
                      wishlist.containsProduct(product.id);

                      return Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            final wasAdded = wishlist.containsProduct(
                              product.id,
                            );

                            context
                                .read<WishlistProvider>()
                                .toggleWishlist(product);

                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    wasAdded
                                        ? 'Removed from wishlist'
                                        : 'Added to wishlist ♡',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              isWishlisted
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isWishlisted
                                  ? Colors.pink
                                  : AppTheme.warmBrown,
                              size: 19,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Discount badge
                if (product.discountPercentage > 0)
                  Positioned(
                    left: 8,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPink,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.softText,
                      fontSize: 9,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => _openProductDetails(product),
                    child: Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.warmBrown,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        '₹${product.discountedPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppTheme.primaryPink,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 5),
                      if (product.discountPercentage > 0)
                        Expanded(
                          child: Text(
                            '₹${product.price.toStringAsFixed(0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.softText,
                              fontSize: 10,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: ElevatedButton(
                      onPressed: () {
                        context
                            .read<CartProvider>()
                            .addToCart(product);

                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Added to bag'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Add to Bag',
                        style: TextStyle(
                          fontSize: 11,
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
  }

  Widget _countBadge(int count) {
    return Container(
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
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
