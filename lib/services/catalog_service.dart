import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category.dart';
import '../models/product.dart';

class CatalogService extends ChangeNotifier {
  static final CatalogService instance = CatalogService._internal();

  factory CatalogService() {
    return instance;
  }

  CatalogService._internal() {
    _categories = List.from(Category.sampleCategories);
    _products = List.from(Product.sampleProducts);
  }

  late List<Category> _categories;
  late List<Product> _products;
  String? _activeUserId;

  Future<void> loadUserFavorites(String userId) async {
    _activeUserId = userId.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('favorites_$_activeUserId') ?? const <String>[];
    for (final product in _products) {
      product.isFavorite = ids.contains(product.id);
    }
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final userId = _activeUserId;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites_$userId',
        _products.where((product) => product.isFavorite).map((product) => product.id).toList());
  }

  void clearInMemoryFavorites() {
    for (final product in _products) { product.isFavorite = false; }
    _activeUserId = null;
    notifyListeners();
  }

  List<Category> get categories => List.unmodifiable(_categories);
  List<Product> get products => List.unmodifiable(_products);

  List<String> get categoryNames => [
        'All',
        ..._categories.map((c) => c.name),
      ];

  // ==================== Category CRUD ====================

  void addCategory(Category category) {
    _categories.add(category);
    notifyListeners();
  }

  void updateCategory(String id, String newName, IconData newIcon, String newDescription) {
    final index = _categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      final oldName = _categories[index].name;
      _categories[index] = _categories[index].copyWith(
        name: newName,
        icon: newIcon,
        description: newDescription,
      );

      // If category name changed, update products that belong to old category name
      if (oldName != newName) {
        for (int i = 0; i < _products.length; i++) {
          if (_products[i].category == oldName) {
            _products[i] = _products[i].copyWith(category: newName);
          }
        }
      }

      notifyListeners();
    }
  }

  bool deleteCategory(String id) {
    final index = _categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      final categoryName = _categories[index].name;
      if (getProductCountForCategory(categoryName) > 0) return false;
      _categories.removeAt(index);
      notifyListeners();
      return true;
    }
    return false;
  }

  // ==================== Product CRUD ====================

  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(Product updatedProduct) {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      notifyListeners();
    }
  }

  void decreaseStock(String productId, int quantity) {
    final index = _products.indexWhere((product) => product.id == productId);
    if (index < 0) return;
    final product = _products[index];
    _products[index] = product.copyWith(
        stock: (product.stock - quantity).clamp(0, product.stock).toInt());
    notifyListeners();
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index].isFavorite = !_products[index].isFavorite;
      notifyListeners();
      _saveFavorites();
    }
  }

  int getProductCountForCategory(String categoryName) {
    return _products.where((p) => p.category == categoryName).length;
  }
}
