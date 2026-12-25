import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/checkout_preferences.dart';
import '../services/order_service.dart';
import '../services/catalog_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cart = CartService.instance;
  final CheckoutPreferences _preferences = CheckoutPreferences.instance;
  final TextEditingController _promoController = TextEditingController();
  static const double _deliveryFee = 2;
  String? _promoCode;

  @override
  void initState() {
    super.initState();
    _cart.addListener(_refresh);
    _preferences.addListener(_refresh);
  }

  @override
  void dispose() {
    _cart.removeListener(_refresh);
    _preferences.removeListener(_refresh);
    _promoController.dispose();
    super.dispose();
  }

  void _refresh() { if (mounted) setState(() {}); }

  double _subtotal(List<({CartItem item, Product product})> items) =>
      items.fold(0, (sum, entry) => sum + entry.product.price * entry.item.quantity);

  void _editAddress() {
    final controller = TextEditingController(text: _preferences.deliveryAddress);
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Edit Delivery Address'),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Enter new address')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(onPressed: () {
          final address = controller.text.trim();
          if (address.length < 8) {
            ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Enter a delivery address with at least 8 characters.')));
            return;
          }
          _preferences.setDeliveryAddress(address);
          Navigator.pop(ctx);
        }, child: const Text('Save')),
      ],
    )).whenComplete(controller.dispose);
  }

  void _placeOrder(List<({CartItem item, Product product})> items) {
    final subtotal = _subtotal(items);
    final discount = _promoCode == 'SAVE10' ? subtotal * 0.10 : _promoCode == 'FREESHIP' ? _deliveryFee : 0.0;
    final deliveryFee = _promoCode == 'FREESHIP' ? 0.0 : _deliveryFee;
    final total = subtotal - (_promoCode == 'SAVE10' ? discount : 0) + deliveryFee;
    OrderService.instance.addOrder(Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      items: items.map((entry) => OrderItem(name: entry.product.name, price: entry.product.price, quantity: entry.item.quantity)).toList(),
      subtotal: subtotal, deliveryFee: deliveryFee, total: total,
      promoCode: _promoCode, discount: discount,
      paymentMethod: _preferences.paymentMethod,
      deliveryAddress: _preferences.deliveryAddress, createdAt: DateTime.now(),
    ));
    for (final entry in items) {
      CatalogService.instance.decreaseStock(entry.product.id, entry.item.quantity);
    }
    _cart.clear();
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Order Placed Successfully!'),
      content: Text('Total: \$${total.toStringAsFixed(2)}\nPayment: ${_preferences.paymentMethod}'),
      actions: [TextButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context); }, child: const Text('Back to Home'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final entries = _cart.resolvedItems;
    final subtotal = _subtotal(entries);
    final discount = _promoCode == 'SAVE10' ? subtotal * 0.10 : _promoCode == 'FREESHIP' ? _deliveryFee : 0.0;
    final deliveryFee = _promoCode == 'FREESHIP' ? 0.0 : _deliveryFee;
    final total = entries.isEmpty ? 0.0 : subtotal - (_promoCode == 'SAVE10' ? discount : 0) + deliveryFee;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart'), centerTitle: true,
        actions: [if (entries.isNotEmpty) IconButton(tooltip: 'Clear Cart', icon: const Icon(Icons.delete_sweep_outlined), onPressed: _cart.clear)]),
      body: entries.isEmpty
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.shopping_cart_outlined, size: 76, color: Colors.grey.shade400),
            const SizedBox(height: 12), const Text('Your Cart is Empty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ]))
        : ListView(padding: const EdgeInsets.all(16), children: [
            ...entries.map((entry) {
              final item = entry.item;
              final product = entry.product;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: ProductImage(product: product, width: 76, height: 76, fit: BoxFit.cover)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('\$${product.price.toStringAsFixed(2)} each'),
                        Text('Subtotal: \$${(product.price * item.quantity).toStringAsFixed(2)}'),
                      ])),
                    ]),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(tooltip: 'Decrease quantity', onPressed: () => _cart.updateQuantity(item.productId, -1), icon: const Icon(Icons.remove_circle_outline), visualDensity: VisualDensity.compact, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero),
                        SizedBox(width: 36, child: Center(child: Text('${item.quantity}'))),
                        IconButton(tooltip: 'Increase quantity', onPressed: () => _cart.updateQuantity(item.productId, 1), icon: const Icon(Icons.add_circle_outline), visualDensity: VisualDensity.compact, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero),
                      ]),
                      IconButton(tooltip: 'Delete item', onPressed: () => _cart.removeProduct(item.productId), icon: const Icon(Icons.delete_outline, color: Colors.red), visualDensity: VisualDensity.compact, constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero),
                    ]),
                  ]),
                ),
              );
            }),
            Card(child: ListTile(leading: const Icon(Icons.location_on_outlined), title: const Text('Delivery Address'), subtitle: Text(_preferences.deliveryAddress), trailing: TextButton(onPressed: _editAddress, child: const Text('Change')))),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(value: _preferences.paymentMethod, isExpanded: true,
                items: const [DropdownMenuItem(value: 'Cash on Delivery', child: Text('Pay in Cash (Cash on Delivery)')), DropdownMenuItem(value: 'Credit Card', child: Text('Credit / Debit Card')), DropdownMenuItem(value: 'QR Code', child: Text('Mobile Banking / QR Code'))],
                onChanged: (value) { if (value != null) _preferences.setPaymentMethod(value); }),
            ]))),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Promo Code', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                Expanded(child: TextField(controller: _promoController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'Enter code'))),
                const SizedBox(width: 8),
                TextButton(onPressed: () {
                  final code = _promoController.text.trim().toUpperCase();
                  if (code != 'SAVE10' && code != 'FREESHIP') {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid promo code. Try SAVE10 or FREESHIP.')));
                    return;
                  }
                  setState(() => _promoCode = code);
                }, child: const Text('Apply')),
              ]),
              if (_promoCode != null) Text('Applied: $_promoCode', style: const TextStyle(color: Colors.green)),
            ]))),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              _summaryRow('Subtotal', subtotal), _summaryRow('Delivery Fee', deliveryFee),
              if (_promoCode != null) _summaryRow('Discount ($_promoCode)', discount), const Divider(),
              _summaryRow('Total', total, bold: true, color: theme.primaryColor),
            ]))),
          ]),
      bottomNavigationBar: entries.isEmpty ? null : SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: ElevatedButton.icon(
        onPressed: () => _placeOrder(entries), icon: const Icon(Icons.local_shipping_outlined),
        label: Text('Place Order - \$${total.toStringAsFixed(2)}'),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
      ))),
    );
  }

  Widget _summaryRow(String title, double value, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
      Text('\$${value.toStringAsFixed(2)}', style: TextStyle(fontWeight: bold ? FontWeight.bold : null, color: color)),
    ]),
  );
}
