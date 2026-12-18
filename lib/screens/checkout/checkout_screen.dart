
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/product_model.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../order_success/order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final ProductModel? directBuyProduct;
  final int directBuyQuantity;

  const CheckoutScreen({
    super.key,
    this.directBuyProduct,
    this.directBuyQuantity = 1,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  String _selectedPayment = 'Cash on Delivery';

  bool _isLoadingDetails = true;
  bool _isPlacingOrder = false;

  bool get _isDirectBuy => widget.directBuyProduct != null;

  List<CartItem> _getCheckoutItems(CartProvider cart) {
    if (_isDirectBuy) {
      return [
        CartItem(
          product: widget.directBuyProduct!,
          quantity: widget.directBuyQuantity,
        ),
      ];
    }
    return cart.items;
  }

  double _getCheckoutTotal(List<CartItem> items) {
    return items.fold<double>(
      0,
          (total, item) => total + item.totalPrice,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDeliveryDetails();
  }

  Future<void> _loadDeliveryDetails() async {
    final prefs = await SharedPreferences.getInstance();

    _nameController.text = prefs.getString('delivery_name') ?? '';
    _phoneController.text = prefs.getString('delivery_phone') ?? '';
    _addressController.text = prefs.getString('delivery_address') ?? '';
    _cityController.text = prefs.getString('delivery_city') ?? '';
    _pincodeController.text = prefs.getString('delivery_pincode') ?? '';

    if (mounted) {
      setState(() {
        _isLoadingDetails = false;
      });
    }
  }

  Future<void> _saveDeliveryDetails() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('delivery_name', _nameController.text.trim());
    await prefs.setString('delivery_phone', _phoneController.text.trim());
    await prefs.setString('delivery_address', _addressController.text.trim());
    await prefs.setString('delivery_city', _cityController.text.trim());
    await prefs.setString('delivery_pincode', _pincodeController.text.trim());
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final checkoutItems = _getCheckoutItems(cart);

    if (checkoutItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty!')),
      );
      return;
    }

    if (_selectedPayment != 'Cash on Delivery') {
      _showPaymentMessage();
      return;
    }

    setState(() {
      _isPlacingOrder = true;
    });

    try {
      await _saveDeliveryDetails();

      final checkoutTotal = _getCheckoutTotal(checkoutItems);

      final order = OrderModel(
        orderId: 'BL${DateTime.now().millisecondsSinceEpoch}',
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        pincode: _pincodeController.text.trim(),
        paymentMethod: _selectedPayment,
        totalAmount: checkoutTotal,
        orderDate: DateTime.now(),
        products: checkoutItems.map((item) {
          return {
            'id': item.product.id,
            'title': item.product.title,
            'price': item.product.discountedPrice,
            'quantity': item.quantity,
            'image': item.product.thumbnail,
            'category': item.product.category,
          };
        }).toList(),
        status: 'Order Placed',
      );

      // IMPORTANT: Wait until order is saved in SharedPreferences.
      await orderProvider.addOrder(order);

      // Clear cart only after successful order save.
      // Direct Buy Now preserves the existing cart.
      if (!_isDirectBuy) {
        cart.clearCart();
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: order),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to place order: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlacingOrder = false;
        });
      }
    }
  }

  void _showPaymentMessage() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Payment Not Available'),
          content: const Text(
            'Online payment is not integrated yet. '
                'Please select Cash on Delivery to place your order.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFFE89AB5)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ??
                (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: const Color(0xFFE89AB5),
          ),
          filled: true,
          fillColor: const Color(0xFFFFF7F5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: Color(0xFFF2DCE4),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: Color(0xFFE89AB5),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedPayment == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFFEEF3)
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE89AB5)
                : const Color(0xFFF0E4E8),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFE89AB5),
              size: 25,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: const Color(0xFFE89AB5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
      String title,
      String value, {
        bool bold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 17 : 14,
              color: bold
                  ? const Color(0xFFE89AB5)
                  : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFFE89AB5),
          ),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productPlaceholder() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFFFFEEF3),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: Color(0xFFE89AB5),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final checkoutItems = _getCheckoutItems(cart);
        final checkoutTotal = _getCheckoutTotal(checkoutItems);

        return Scaffold(
          backgroundColor: const Color(0xFFFFF7F5),
          appBar: AppBar(
            title: const Text(
              'Checkout',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFFFFF7F5),
            elevation: 0,
            foregroundColor: const Color(0xFF51452F),
          ),
          body: _isLoadingDetails
              ? const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFE89AB5),
            ),
          )
              : checkoutItems.isEmpty
              ? const Center(
            child: Text(
              'Your cart is empty!',
              style: TextStyle(fontSize: 16),
            ),
          )
              : Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _buildSectionTitle(
                  'Delivery Details',
                  Icons.location_on_outlined,
                ),
                _buildTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  icon: Icons.person_outline,
                ),
                _buildTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[0-9]{10}$')
                            .hasMatch(value.trim())) {
                      return 'Enter a valid 10-digit phone number';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  label: 'Delivery Address',
                  controller: _addressController,
                  icon: Icons.home_outlined,
                  maxLines: 2,
                ),
                _buildTextField(
                  label: 'City',
                  controller: _cityController,
                  icon: Icons.location_city_outlined,
                ),
                _buildTextField(
                  label: 'Pincode',
                  controller: _pincodeController,
                  icon: Icons.pin_drop_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[0-9]{6}$')
                            .hasMatch(value.trim())) {
                      return 'Enter a valid 6-digit pincode';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildSectionTitle(
                  'Payment Method',
                  Icons.payment_outlined,
                ),
                _buildPaymentOption(
                  title: 'Cash on Delivery',
                  subtitle: 'Pay when your order arrives',
                  icon: Icons.money,
                ),
                _buildPaymentOption(
                  title: 'UPI Payment',
                  subtitle: 'Google Pay, PhonePe, Paytm',
                  icon: Icons.account_balance,
                ),
                _buildPaymentOption(
                  title: 'Credit / Debit Card',
                  subtitle: 'Pay using your bank card',
                  icon: Icons.credit_card,
                ),
                const SizedBox(height: 15),
                _buildSectionTitle(
                  'Order Summary',
                  Icons.shopping_bag_outlined,
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFF0E4E8),
                    ),
                  ),
                  child: Column(
                    children: [
                      ...checkoutItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 13,
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius:
                                BorderRadius.circular(10),
                                child: item.product.thumbnail
                                    .isNotEmpty
                                    ? Image.network(
                                  item.product.thumbnail,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) {
                                    return _productPlaceholder();
                                  },
                                )
                                    : _productPlaceholder(),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      'Qty: ${item.quantity}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${item.totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(),
                      _summaryRow(
                        'Subtotal',
                        '₹${checkoutTotal.toStringAsFixed(2)}',
                      ),
                      _summaryRow('Delivery', 'FREE'),
                      _summaryRow(
                        'Total Amount',
                        '₹${checkoutTotal.toStringAsFixed(2)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed:
                    _isPlacingOrder ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE89AB5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isPlacingOrder
                        ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Place Order',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Center(
                  child: Text(
                    '♡ Thank you for shopping with BLOOMY',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
