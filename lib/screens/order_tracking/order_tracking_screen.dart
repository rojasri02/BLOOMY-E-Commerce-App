
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/order_model.dart';
import '../../theme/app_theme.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderModel order;

  const OrderTrackingScreen({
    super.key,
    required this.order,
  });

  static const List<String> _trackingSteps = [
    'Order Placed',
    'Order Confirmed',
    'Packed',
    'Shipped',
    'Out for Delivery',
    'Delivered',
  ];

  static const List<String> _stepDescriptions = [
    'Your order has been received successfully.',
    'Your order has been confirmed.',
    'Your products are being packed with care.',
    'Your order is on its way.',
    'Your package is almost at your doorstep.',
    'Your order has been delivered. Enjoy shopping!',
  ];

  static const List<IconData> _stepIcons = [
    Icons.shopping_bag_outlined,
    Icons.verified_outlined,
    Icons.inventory_2_outlined,
    Icons.local_shipping_outlined,
    Icons.delivery_dining_outlined,
    Icons.check_circle_outline,
  ];

  int get _currentStep {
    final index = _trackingSteps.indexOf(order.status);
    return index < 0 ? 0 : index;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final imageUrl = product['image']?.toString() ?? '';
    final title = product['title']?.toString() ?? 'Product';
    final category = product['category']?.toString() ?? '';
    final price = (product['price'] as num?)?.toDouble() ?? 0.0;
    final quantity = (product['quantity'] as num?)?.toInt() ?? 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightPink,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 95,
              width: 90,
              color: AppTheme.cream,
              child: imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryPink,
                      strokeWidth: 2,
                    ),
                  );
                },
                errorWidget: (context, url, error) {
                  return const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppTheme.softText,
                    size: 30,
                  );
                },
              )
                  : const Icon(
                Icons.shopping_bag_outlined,
                color: AppTheme.primaryPink,
                size: 32,
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category.isNotEmpty)
                  Text(
                    category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.primaryPink,
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                const SizedBox(height: 5),

                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.warmBrown,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Quantity: $quantity',
                  style: const TextStyle(
                    color: AppTheme.softText,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '₹${price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppTheme.primaryPink,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        backgroundColor: AppTheme.cream,
        elevation: 0,
        title: const Text(
          'Track My Order',
          style: TextStyle(
            color: AppTheme.warmBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppTheme.warmBrown,
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ORDER ID CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR BLOOMY ORDER 🎀',
                    style: TextStyle(
                      color: AppTheme.softText,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    order.orderId,
                    style: const TextStyle(
                      color: AppTheme.primaryPink,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Order Date',
                        style: TextStyle(
                          color: AppTheme.softText,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        _formatDate(order.orderDate),
                        style: const TextStyle(
                          color: AppTheme.warmBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Order Status',
                        style: TextStyle(
                          color: AppTheme.softText,
                          fontSize: 13,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          order.status,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFF75A84A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ORDERED PRODUCTS
            const Text(
              'Your Products 🛍️',
              style: TextStyle(
                color: AppTheme.warmBrown,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            if (order.products.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'No product details available.',
                  style: TextStyle(
                    color: AppTheme.softText,
                  ),
                ),
              )
            else
              ...order.products.map(
                    (product) => _buildProductCard(product),
              ),

            const SizedBox(height: 15),

            // DELIVERY JOURNEY
            const Text(
              'Delivery Journey',
              style: TextStyle(
                color: AppTheme.warmBrown,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: List.generate(
                  _trackingSteps.length,
                      (index) {
                    final isCompleted = index <= _currentStep;
                    final isLast =
                        index == _trackingSteps.length - 1;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 35,
                          child: Column(
                            children: [
                              Container(
                                height: 35,
                                width: 35,
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? AppTheme.primaryPink
                                      : AppTheme.lightPink,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isCompleted
                                      ? Icons.check
                                      : _stepIcons[index],
                                  color: isCompleted
                                      ? Colors.white
                                      : AppTheme.softText,
                                  size: 19,
                                ),
                              ),

                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 55,
                                  color: isCompleted &&
                                      index < _currentStep
                                      ? AppTheme.primaryPink
                                      : AppTheme.lightPink,
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _trackingSteps[index],
                                  style: TextStyle(
                                    color: isCompleted
                                        ? AppTheme.warmBrown
                                        : AppTheme.softText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  _stepDescriptions[index],
                                  style: const TextStyle(
                                    color: AppTheme.softText,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 25),

            // DELIVERY ADDRESS
            const Text(
              'Delivery Address',
              style: TextStyle(
                color: AppTheme.warmBrown,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppTheme.primaryPink,
                    size: 27,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(
                            color: AppTheme.warmBrown,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          '${order.address}, ${order.city} - ${order.pincode}',
                          style: const TextStyle(
                            color: AppTheme.softText,
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Phone: ${order.phone}',
                          style: const TextStyle(
                            color: AppTheme.softText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // PAYMENT METHOD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.payment_rounded,
                    color: AppTheme.primaryPink,
                    size: 25,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            color: AppTheme.softText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          order.paymentMethod,
                          style: const TextStyle(
                            color: AppTheme.warmBrown,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // TOTAL AMOUNT
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.lightPink,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Order Amount',
                    style: TextStyle(
                      color: AppTheme.warmBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '₹${order.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppTheme.warmBrown,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'Thank you for choosing BLOOMY! 💗',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.softText,
                  fontSize: 14,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
