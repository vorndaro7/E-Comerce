import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import 'catalog_service.dart';

class CartService extends ChangeNotifier {
  CartService._() { CatalogService.instance.addListener(_syncProducts); }
  static final CartService instance = CartService._();
  final List<CartItem> _items = [];
  String? _activeUserId;
  List<CartItem> get items => List.unmodifiable(_items);
  List<({CartItem item, Product product})> get resolvedItems => [
    for (final item in _items)
      if (CatalogService.instance.products.any((p) => p.id == item.productId))
        (item: item, product: CatalogService.instance.products.firstWhere((p) => p.id == item.productId)),
  ];
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  Future<void> setActiveUser(String userId) async {
    _activeUserId = userId.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('cart_$_activeUserId');
    _items
      ..clear()
      ..addAll(data == null ? const <CartItem>[] : (jsonDecode(data) as List<dynamic>)
          .map((row) => CartItem(productId: row['productId'] as String, quantity: row['quantity'] as int)));
    notifyListeners();
  }

  Future<void> _save() async {
    final userId = _activeUserId;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_$userId', jsonEncode(_items.map((item) => {
      'productId': item.productId, 'quantity': item.quantity,
    }).toList()));
  }

  void clearInMemory() {
    _items.clear();
    _activeUserId = null;
    notifyListeners();
  }

  void _syncProducts() {
    final ids = CatalogService.instance.products.map((p) => p.id).toSet();
    _items.removeWhere((item) => !ids.contains(item.productId));
    notifyListeners();
    _save();
  }
  void addProduct(String id, [int quantity = 1]) {
    final index = _items.indexWhere((item) => item.productId == id);
    if (index >= 0) { _items[index].quantity += quantity; }
    else { _items.add(CartItem(productId: id, quantity: quantity)); }
    notifyListeners();
    _save();
  }
  void updateQuantity(String id, int delta) {
    final index = _items.indexWhere((item) => item.productId == id);
    if (index < 0) return;
    _items[index].quantity += delta;
    if (_items[index].quantity <= 0) _items.removeAt(index);
    notifyListeners();
    _save();
  }
  void removeProduct(String id) { _items.removeWhere((item) => item.productId == id); notifyListeners(); _save(); }
  void clear() { _items.clear(); notifyListeners(); _save(); }
}
