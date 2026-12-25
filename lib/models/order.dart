class OrderItem {
  final String name;
  final double price;
  final int quantity;

  const OrderItem({required this.name, required this.price, required this.quantity});
}

class Order {
  final String id;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String paymentMethod;
  final String deliveryAddress;
  final DateTime createdAt;
  final String status;
  final String? promoCode;
  final double discount;

  const Order({required this.id, required this.items, required this.subtotal,
    required this.deliveryFee, required this.total, required this.paymentMethod,
    required this.deliveryAddress, required this.createdAt, this.status = 'Processing',
    this.promoCode, this.discount = 0});

  Order copyWith({String? status}) => Order(id: id, items: items, subtotal: subtotal,
    deliveryFee: deliveryFee, total: total, paymentMethod: paymentMethod,
    deliveryAddress: deliveryAddress, createdAt: createdAt, status: status ?? this.status,
    promoCode: promoCode, discount: discount);
}
