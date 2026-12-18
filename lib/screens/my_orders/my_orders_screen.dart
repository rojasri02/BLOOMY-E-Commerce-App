
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../order_tracking/order_tracking_screen.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'My Orders',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: orders.isEmpty
          ? _emptyOrders()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return _orderCard(context, order);
        },
      ),
    );
  }

  Widget _emptyOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 110,
              width: 110,
              decoration: const BoxDecoration(
                color: AppTheme.lightPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 55,
                color: AppTheme.primaryPink,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Orders Yet! 💗',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.warmBrown,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your purchases will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.softText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(BuildContext context, OrderModel order) {
    final date =
        '${order.orderDate.day.toString().padLeft(2, '0')}/'
        '${order.orderDate.month.toString().padLeft(2, '0')}/'
        '${order.orderDate.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.lightPink,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                color: AppTheme.primaryPink,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Order Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warmBrown,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.lightPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.warmBrown,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            'Order ID: ${order.orderId}',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.softText,
            ),
          ),
          const SizedBox(height: 5),

          Text(
            'Order Date: $date',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.softText,
            ),
          ),

          const Divider(height: 25),

          const Text(
            'Products',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.warmBrown,
            ),
          ),
          const SizedBox(height: 10),

          ...order.products.map((product) {
            final title = product['title']?.toString() ?? 'Product';
            final quantity = product['quantity'] ?? 1;
            final price = (product['price'] as num?)?.toDouble() ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: AppTheme.primaryPink,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.warmBrown,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    'x$quantity',
                    style: const TextStyle(
                      color: AppTheme.softText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '₹${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warmBrown,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warmBrown,
                ),
              ),
              Text(
                '₹${order.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryPink,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(order: order),
                  ),
                );
              },
              icon: const Icon(Icons.local_shipping_outlined),
              label: const Text('Track My Order'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
