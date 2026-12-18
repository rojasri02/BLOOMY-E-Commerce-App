
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  static const String _storageKey = 'bloomy_orders';

  List<OrderModel> _orders = [];

  List<OrderModel> get orders => List.unmodifiable(_orders);

  OrderModel? get latestOrder =>
      _orders.isEmpty ? null : _orders.first;

  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final savedOrders = prefs.getString(_storageKey);

    if (savedOrders == null || savedOrders.isEmpty) {
      _orders = [];
    } else {
      final List<dynamic> decoded = jsonDecode(savedOrders);

      _orders = decoded
          .map(
            (item) => OrderModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    }

    notifyListeners();
  }

  Future<void> addOrder(OrderModel order) async {
    _orders.insert(0, order);
    await _saveOrders();
    notifyListeners();
  }

  Future<void> updateOrderStatus(
      String orderId,
      String newStatus,
      ) async {
    final index = _orders.indexWhere(
          (order) => order.orderId == orderId,
    );

    if (index == -1) return;

    final oldOrder = _orders[index];

    _orders[index] = OrderModel(
      orderId: oldOrder.orderId,
      customerName: oldOrder.customerName,
      phone: oldOrder.phone,
      address: oldOrder.address,
      city: oldOrder.city,
      pincode: oldOrder.pincode,
      paymentMethod: oldOrder.paymentMethod,
      totalAmount: oldOrder.totalAmount,
      orderDate: oldOrder.orderDate,
      products: oldOrder.products,
      status: newStatus,
    );

    await _saveOrders();
    notifyListeners();
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      _orders.map((order) => order.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encoded);
  }
}
