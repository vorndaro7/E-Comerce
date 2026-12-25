import 'package:flutter/foundation.dart';
import '../models/order.dart';

class OrderService extends ChangeNotifier {
  OrderService._();
  static final OrderService instance = OrderService._();
  final List<Order> _orders = [];
  List<Order> get orders => List.unmodifiable(_orders);

  void addOrder(Order order) { _orders.add(order); notifyListeners(); }
  void updateStatus(String id, String status) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index >= 0) { _orders[index] = _orders[index].copyWith(status: status); notifyListeners(); }
  }
}
