import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/order_service.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: OrderService.instance,
      builder: (context, _) {
        final orders = OrderService.instance.orders.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                const Text('No Recent Orders',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Your orders will appear here.',
                    style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) => _orderCard(orders[index]),
        );
      },
    );
  }

  Widget _orderCard(Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(order.id,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            '${order.status} | \$${order.total.toStringAsFixed(2)} | ${order.paymentMethod}'),
        children: [
          ...order.items.map(
            (item) => ListTile(
              dense: true,
              title: Text(item.name),
              subtitle: Text('Qty: ${item.quantity}'),
              trailing: Text(
                  '\$${(item.price * item.quantity).toStringAsFixed(2)}'),
            ),
          ),
          ListTile(
              title: const Text('Delivery address'),
              subtitle: Text(order.deliveryAddress)),
        ],
      ),
    );
  }
}
