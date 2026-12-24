import 'package:flutter/material.dart';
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

  void deleteCategory(String id) {
    final index = _categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      final categoryName = _categories[index].name;
      _categories.removeAt(index);

      // Reassign or keep products under Uncategorized if their category is deleted
      for (int i = 0; i < _products.length; i++) {
        if (_products[i].category == categoryName) {
          _products[i] = _products[i].copyWith(category: 'Uncategorized');
        }
      }

      notifyListeners();
    }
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

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index].isFavorite = !_products[index].isFavorite;
      notifyListeners();
    }
  }

  int getProductCountForCategory(String categoryName) {
    return _products.where((p) => p.category == categoryName).length;
  }
}
