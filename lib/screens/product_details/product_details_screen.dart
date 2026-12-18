
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../theme/app_theme.dart';

import '../cart/cart_screen.dart';
import '../checkout/checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;
  int currentImageIndex = 0;

  ProductModel get product => widget.product;

  static const Color background = Color(0xFFFFF8F6);
  static const Color plum = Color(0xFF493541);
  static const Color rose = Color(0xFFB66D82);
  static const Color muted = Color(0xFFAA8995);

  List<String> get productImages {
    final images = product.images
        .where((image) => image.trim().isNotEmpty)
        .toList();

    if (images.isEmpty && product.thumbnail.isNotEmpty) {
      images.add(product.thumbnail);
    }

    return images;
  }

  bool get isOutOfStock => product.stock <= 0;

  int get discount => product.discountPercentage.round();

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<WishlistProvider>()
        .containsProduct(product.id);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Product Details',
          style: TextStyle(
            color: plum,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: plum, size: 20),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: plum,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(isFavorite),
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 18, 21, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategory(),
                  const SizedBox(height: 12),
                  Text(
                    product.title,
                    style: const TextStyle(
                      color: plum,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRating(),
                  const SizedBox(height: 20),
                  _buildPrice(),
                  const SizedBox(height: 22),
                  _buildStock(),
                  const SizedBox(height: 25),
                  _buildQuantity(),
                  const SizedBox(height: 27),
                  _buildDescription(),
                  const SizedBox(height: 25),
                  _buildHighlights(),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButtons(),
    );
  }

  Widget _buildImageGallery(bool isFavorite) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 5, 16, 0),
      height: 370,
      decoration: BoxDecoration(
        color: const Color(0xFFF4E5EA),
        borderRadius: BorderRadius.circular(27),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: productImages.isNotEmpty
                ? PageView.builder(
              itemCount: productImages.length,
              onPageChanged: (index) {
                setState(() {
                  currentImageIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return CachedNetworkImage(
                  imageUrl: productImages[index],
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(
                      color: rose,
                    ),
                  ),
                  errorWidget: (_, __, ___) =>
                      _imagePlaceholder(),
                );
              },
            )
                : _imagePlaceholder(),
          ),
          if (discount > 0)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: rose,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$discount% OFF',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 15,
            right: 15,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _toggleWishlist,
                child: SizedBox(
                  height: 43,
                  width: 43,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(isFavorite),
                      color: rose,
                      size: 23,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (productImages.length > 1)
            Positioned(
              bottom: 15,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  productImages.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 7,
                    width: currentImageIndex == index ? 20 : 7,
                    decoration: BoxDecoration(
                      color: currentImageIndex == index
                          ? rose
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF4E5EA),
      child: const Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          color: rose,
          size: 85,
        ),
      ),
    );
  }

  Widget _buildCategory() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF3DDE6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        product.category.toUpperCase(),
        style: const TextStyle(
          color: rose,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildRating() {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          color: Color(0xFFE9AE54),
          size: 21,
        ),
        const SizedBox(width: 5),
        Text(
          product.rating.toStringAsFixed(1),
          style: const TextStyle(
            color: plum,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 7),
        const Text(
          'Product Rating',
          style: TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPrice() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '₹${product.discountedPrice.toStringAsFixed(2)}',
          style: const TextStyle(
            color: rose,
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (discount > 0) ...[
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              '₹${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: muted,
                fontSize: 14,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStock() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOutOfStock
            ? const Color(0xFFFFE7E7)
            : const Color(0xFFEAF3E8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(
            isOutOfStock
                ? Icons.cancel_outlined
                : Icons.check_circle_outline_rounded,
            color: isOutOfStock
                ? Colors.red
                : const Color(0xFF628B62),
            size: 19,
          ),
          const SizedBox(width: 9),
          Text(
            isOutOfStock
                ? 'Currently out of stock'
                : 'In Stock • ${product.stock} items available',
            style: TextStyle(
              color: isOutOfStock
                  ? Colors.red
                  : const Color(0xFF628B62),
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Quantity',
          style: TextStyle(
            color: plum,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 49,
          width: 155,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFF0DDE5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                onPressed: quantity > 1
                    ? () => setState(() => quantity--)
                    : null,
                icon: const Icon(Icons.remove_rounded, color: rose),
              ),
              Text(
                '$quantity',
                style: const TextStyle(
                  color: plum,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              IconButton(
                onPressed: quantity < product.stock
                    ? () => setState(() => quantity++)
                    : null,
                icon: const Icon(Icons.add_rounded, color: rose),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFF1E5E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.description_outlined, color: rose, size: 20),
              SizedBox(width: 9),
              Text(
                'About this product',
                style: TextStyle(
                  color: plum,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.description.isNotEmpty
                ? product.description
                : 'Discover this lovely product from the BLOOMY collection.',
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why shop with BLOOMY?',
          style: TextStyle(
            color: plum,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.verified_user_outlined, color: rose, size: 19),
            SizedBox(width: 10),
            Text(
              'Quality products',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.local_shipping_outlined, color: rose, size: 19),
            SizedBox(width: 10),
            Text(
              'Convenient shopping experience',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.favorite_border_rounded, color: rose, size: 19),
            SizedBox(width: 10),
            Text(
              'Made for your little happiness',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: const Color(0xFFF0E2E7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isOutOfStock ? null : _addToCart,
                style: OutlinedButton.styleFrom(
                  foregroundColor: rose,
                  side: const BorderSide(color: rose, width: 1.3),
                  minimumSize: const Size(0, 51),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Add to Cart',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: ElevatedButton(
                onPressed: isOutOfStock ? null : _buyNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: plum,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 0,
                  minimumSize: const Size(0, 51),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Buy Now  →',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleWishlist() {
    final wishlist = context.read<WishlistProvider>();
    final wasFavorite = wishlist.containsProduct(product.id);

    wishlist.toggleWishlist(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFavorite
              ? 'Removed from wishlist'
              : 'Added to wishlist',
        ),
        backgroundColor: plum,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addToCart() {
    final cart = context.read<CartProvider>();

    for (int i = 0; i < quantity; i++) {
      cart.addToCart(product);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$quantity item(s) added to your cart'),
        backgroundColor: plum,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartScreen(),
              ),
            );
          },
        ),
      ),
    );
  }

  void _buyNow() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          directBuyProduct: product,
          directBuyQuantity: quantity,
        ),
      ),
    );
  }
}
