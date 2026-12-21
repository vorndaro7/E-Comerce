import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  final List<Product> products;
  final Function(Product product) onToggleFavorite;
  final Function(Product product, int quantity)? onAddToCart;

  const FavoriteScreen({
    super.key,
    required this.products,
    required this.onToggleFavorite,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wishlist = products.where((p) => p.isFavorite).toList();

    if (wishlist.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'Your Wishlist is Empty',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap heart on products to save them for later.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: wishlist.length,
      itemBuilder: (context, index) {
        final product = wishlist[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(
                    product: product,
                    onAddToCart: onAddToCart,
                  ),
                ),
              );
            },
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ProductImage(
                product: product,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '\$${product.price.toStringAsFixed(2)} • ${product.category}',
              style: TextStyle(color: theme.primaryColor),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Remove from Wishlist',
              onPressed: () => onToggleFavorite(product),
            ),
          ),
        );
      },
    );
  }
}
