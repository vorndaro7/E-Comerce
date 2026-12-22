import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final IconData icon;
  final String description;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    this.description = '',
  });

  Category copyWith({
    String? id,
    String? name,
    IconData? icon,
    String? description,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
    );
  }

  static List<Category> sampleCategories = [
    Category(
      id: 'cat_1',
      name: 'Electronics',
      icon: Icons.devices,
      description: 'Gadgets, devices, and electronic appliances',
    ),
    Category(
      id: 'cat_2',
      name: 'Fashion',
      icon: Icons.checkroom,
      description: 'Clothing, styles, and apparel',
    ),
    Category(
      id: 'cat_3',
      name: 'Shoes',
      icon: Icons.directions_run,
      description: 'Sports shoes, casual sneakers, and formal footwear',
    ),
    Category(
      id: 'cat_4',
      name: 'Accessories',
      icon: Icons.watch,
      description: 'Watches, jewelry, bags, and everyday carry items',
    ),
  ];
}
