import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final String image;
  final Uint8List? imageBytes;
  final IconData? icon;
  final Color color;
  final String description;
  final int stock;
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.image,
    this.imageBytes,
    this.icon,
    required this.color,
    required this.description,
    this.stock = 10,
    this.isFavorite = false,
  });

  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    double? rating,
    String? image,
    Uint8List? imageBytes,
    IconData? icon,
    Color? color,
    String? description,
    int? stock,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      description: description ?? this.description,
      stock: stock ?? this.stock,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  static List<Product> sampleProducts = [
    Product(
      id: '1',
      name: 'Wireless Headphones',
      category: 'Electronics',
      price: 99.99,
      rating: 4.8,
      image: 'assets/images/headphones.jpg',
      icon: Icons.headphones,
      color: Colors.indigo.shade100,
      description: 'High-quality wireless headphones with active noise cancellation and 30-hour battery life.',
    ),
    Product(
      id: '2',
      name: 'Smart Watch Series 7',
      category: 'Electronics',
      price: 249.99,
      rating: 4.6,
      image: 'assets/images/watch.jpg',
      icon: Icons.watch,
      color: Colors.blue.shade100,
      description: 'Advanced smartwatch featuring health tracking, heart rate monitor, and vibrant AMOLED display.',
    ),
    Product(
      id: '3',
      name: 'Running Sneakers',
      category: 'Shoes',
      price: 79.50,
      rating: 4.7,
      image: 'assets/images/sneakers.jpg',
      icon: Icons.directions_run,
      color: Colors.orange.shade100,
      description: 'Lightweight and breathable running shoes designed for maximum comfort and durability.',
    ),
    Product(
      id: '4',
      name: 'Leather Backpack',
      category: 'Fashion',
      price: 120.00,
      rating: 4.9,
      image: 'assets/images/backpack.jpg',
      icon: Icons.backpack,
      color: Colors.brown.shade100,
      description: 'Stylish premium leather backpack with dedicated laptop compartment and water resistance.',
    ),
    Product(
      id: '5',
      name: 'Modern Sunglasses',
      category: 'Accessories',
      price: 45.00,
      rating: 4.4,
      image: 'assets/images/sunglasses.jpg',
      icon: Icons.wb_sunny,
      color: Colors.amber.shade100,
      description: 'UV400 protection polarized sunglasses with sleek lightweight frame.',
    ),
    Product(
      id: '6',
      name: 'Gaming Laptop',
      category: 'Electronics',
      price: 1299.99,
      rating: 4.9,
      image: 'assets/images/laptop.jpg',
      icon: Icons.laptop_chromebook,
      color: Colors.purple.shade100,
      description: 'High performance gaming laptop with high refresh rate display and powerful GPU.',
    ),
  ];
}

class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    String imagePath = product.image.trim();

    if (product.imageBytes != null) {
      return Image.memory(product.imageBytes!, width: width, height: height,
          fit: fit, errorBuilder: (context, error, stackTrace) => _buildFallback());
    }

    if (imagePath.isEmpty) {
      return _buildFallback();
    }

    // 1. Web URL / Blob / Data URI
    if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://') ||
        imagePath.startsWith('blob:') ||
        imagePath.startsWith('data:')) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: product.color,
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      );
    }

    // 2. Absolute or Relative Local Disk File (e.g. C:/..., D:/..., assets/images/new_file.jpg)
    if (!kIsWeb) {
      try {
        File file = File(imagePath);
        if (!file.existsSync()) {
          file = File('${Directory.current.path}/$imagePath');
        }
        if (file.existsSync()) {
          return Image.file(
            file,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          );
        }
      } catch (_) {
        // Fallback to asset loading if file check fails
      }
    }

    // 3. Project Asset Image (e.g. assets/images/...)
    if (!imagePath.startsWith('assets/')) {
      imagePath = 'assets/images/$imagePath';
    }

    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: product.color,
      child: Center(
        child: Icon(
          product.icon ?? Icons.shopping_bag,
          size: (height != null) ? height! * 0.4 : 32,
          color: Colors.black87,
        ),
      ),
    );
  }
}
