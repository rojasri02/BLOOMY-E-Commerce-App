
class OrderModel {
  final String orderId;
  final String customerName;
  final String phone;
  final String address;
  final String city;
  final String pincode;
  final String paymentMethod;
  final double totalAmount;
  final DateTime orderDate;
  final List<Map<String, dynamic>> products;
  final String status;

  const OrderModel({
    required this.orderId,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.city,
    required this.pincode,
    required this.paymentMethod,
    required this.totalAmount,
    required this.orderDate,
    required this.products,
    this.status = 'Order Placed',
  });

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'city': city,
      'pincode': pincode,
      'paymentMethod': paymentMethod,
      'totalAmount': totalAmount,
      'orderDate': orderDate.toIso8601String(),
      'products': products,
      'status': status,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: json['orderId'] ?? '',
      customerName: json['customerName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      pincode: json['pincode'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      totalAmount: (json['totalAmount'] as num).toDouble(),
      orderDate: DateTime.parse(json['orderDate']),
      products: List<Map<String, dynamic>>.from(
        (json['products'] as List).map(
              (item) => Map<String, dynamic>.from(item),
        ),
      ),
      status: json['status'] ?? 'Order Placed',
    );
  }
}
