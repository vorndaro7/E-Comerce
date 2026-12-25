import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../services/catalog_service.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final CatalogService _catalogService = CatalogService.instance;
  String _searchQuery = '';
  String _selectedCategoryFilter = 'All';
  Uint8List? _pickedImageBytes;

  final List<String> _availableAssetImages = [
    'assets/images/headphones.jpg',
    'assets/images/watch.jpg',
    'assets/images/sneakers.jpg',
    'assets/images/backpack.jpg',
    'assets/images/sunglasses.jpg',
    'assets/images/laptop.jpg',
    'assets/images/iphone14.jpg',
    'assets/images/bike.jpg',
  ];

  final List<Color> _presetColors = [
    Colors.indigo.shade100,
    Colors.blue.shade100,
    Colors.orange.shade100,
    Colors.brown.shade100,
    Colors.amber.shade100,
    Colors.purple.shade100,
    Colors.green.shade100,
    Colors.teal.shade100,
  ];

  @override
  void initState() {
    super.initState();
    _catalogService.addListener(_onCatalogChanged);
  }

  @override
  void dispose() {
    _catalogService.removeListener(_onCatalogChanged);
    super.dispose();
  }

  void _onCatalogChanged() {
    if (mounted) setState(() {});
  }

  List<Product> get _filteredProducts {
    return _catalogService.products.where((p) {
      final matchesCategory = _selectedCategoryFilter == 'All' ||
          p.category == _selectedCategoryFilter;
      final matchesSearch =
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> _pickImageFromComputer(
      StateSetter setDialogState, TextEditingController imageController) async {
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.image,
      );

      if (pickedFiles.isNotEmpty) {
        final pickedFile = pickedFiles.first;
        final bytes = await pickedFile.readAsBytes();
        final fileName = pickedFile.name;
        String finalPath = '';

        if (kIsWeb) {
          final base64Str = base64Encode(bytes);
          final ext = fileName.toLowerCase();
          final mimeType = ext.endsWith('.png')
              ? 'image/png'
              : ext.endsWith('.gif')
                  ? 'image/gif'
                  : ext.endsWith('.webp')
                      ? 'image/webp'
                      : 'image/jpeg';
          finalPath = 'data:$mimeType;base64,$base64Str';
        } else {
          _pickedImageBytes = bytes;
          finalPath = fileName;
        }

        if (finalPath.isNotEmpty) {
          if (kIsWeb && !_availableAssetImages.contains(finalPath)) {
            _availableAssetImages.insert(0, finalPath);
          }

          setDialogState(() {
            imageController.text = finalPath;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  void _showProductDialog({Product? productToEdit}) {
    _pickedImageBytes = productToEdit?.imageBytes;
    final isEditing = productToEdit != null;
    final nameController =
        TextEditingController(text: isEditing ? productToEdit.name : '');
    final priceController = TextEditingController(
        text: isEditing ? productToEdit.price.toString() : '');
    final ratingController = TextEditingController(
        text: isEditing ? productToEdit.rating.toString() : '4.5');
    final stockController = TextEditingController(
        text: isEditing ? productToEdit.stock.toString() : '10');
    final descController = TextEditingController(
        text: isEditing ? productToEdit.description : '');
    final imageController = TextEditingController(
        text: isEditing ? productToEdit.image : _availableAssetImages.first);

    final availableCategories =
        _catalogService.categories.map((c) => c.name).toList();
    if (availableCategories.isEmpty) {
      availableCategories.add('General');
    }

    String selectedCategory = isEditing
        ? (availableCategories.contains(productToEdit.category)
            ? productToEdit.category
            : availableCategories.first)
        : availableCategories.first;

    Color selectedColor = isEditing ? productToEdit.color : _presetColors.first;

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (builderContext, setDialogState) {
            final currentImageStr = imageController.text.trim().isEmpty
                ? _availableAssetImages.first
                : imageController.text.trim();

            final tempProduct = Product(
              id: 'temp',
              name: nameController.text,
              category: selectedCategory,
              price: double.tryParse(priceController.text) ?? 0.0,
              rating: double.tryParse(ratingController.text) ?? 5.0,
              stock: int.tryParse(stockController.text) ?? 10,
              image: currentImageStr,
              color: selectedColor,
              description: descController.text,
            );

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(isEditing ? 'Edit Product' : 'Add New Product'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Live Product Image Preview Header
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: ProductImage(
                                    product: tempProduct,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Selected Image Preview',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Upload Picture from Computer Button
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.file_upload_outlined,
                                    size: 18),
                                label: const Text('Choose Picture from Computer'),
                                onPressed: () {
                                  _pickImageFromComputer(
                                      setDialogState, imageController);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Inline Asset Image Picker Gallery
                        const Text(
                          'Or Select from App Asset Gallery:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 65,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _availableAssetImages.length,
                            itemBuilder: (ctx, index) {
                              final assetPath = _availableAssetImages[index];
                              final isSelected =
                                  currentImageStr == assetPath ||
                                      currentImageStr ==
                                          assetPath.replaceFirst(
                                              'assets/images/', '');

                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: InkWell(
                                  onTap: () {
                                    setDialogState(() {
                                      imageController.text = assetPath;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey.shade300,
                                        width: isSelected ? 3 : 1,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: assetPath.startsWith('data:')
                                          ? Image.network(
                                              assetPath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, e, s) =>
                                                  const Icon(Icons.broken_image,
                                                      size: 20),
                                            )
                                          : assetPath.startsWith('http')
                                              ? Image.network(
                                                  assetPath,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (c, e, s) =>
                                                      const Icon(
                                                          Icons.broken_image,
                                                          size: 20),
                                                )
                                              : Image.asset(
                                                  assetPath,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (c, e, s) =>
                                                      const Icon(
                                                          Icons.broken_image,
                                                          size: 20),
                                                ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Product Name',
                            hintText: 'e.g., Wireless Mouse',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter product name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stock quantity',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final stock = int.tryParse(value?.trim() ?? '');
                            if (stock == null || stock < 0) {
                              return 'Enter a stock quantity of 0 or more';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Category Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: availableCategories.map((catName) {
                            return DropdownMenuItem(
                              value: catName,
                              child: Text(catName),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                selectedCategory = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: priceController,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Price (\$)',
                                  hintText: '29.99',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter price';
                                  }
                                  final price = double.tryParse(value.trim());
                                  if (price == null || !price.isFinite) {
                                    return 'Enter a valid price';
                                  }
                                  if (price <= 0) {
                                    return 'Price must be greater than 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: ratingController,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Rating (0-5)',
                                  hintText: '4.5',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter rating';
                                  }
                                  final r = double.tryParse(value);
                                  if (r == null || !r.isFinite || r < 0 || r > 5) {
                                    return '0 to 5';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: imageController,
                          decoration: InputDecoration(
                            labelText: 'Image URL / Asset Path',
                            hintText: 'https://example.com/product.jpg',
                            prefixIcon: const Icon(Icons.image),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.folder_open),
                              tooltip: 'Choose Picture from Computer',
                              onPressed: () {
                                _pickImageFromComputer(
                                    setDialogState, imageController);
                              },
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            setDialogState(() {});
                          },
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: descController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'Detailed product specs and description...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),

                        const Text(
                          'Card Theme Color:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _presetColors.map((color) {
                            final isSelected = selectedColor == color;
                            return InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedColor = color;
                                });
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : Colors.grey.shade400,
                                    width: isSelected ? 3 : 1,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final messenger = ScaffoldMessenger.of(context);
                      final price = double.parse(priceController.text.trim());
                      final rating = double.parse(ratingController.text.trim());
                      final stock = int.parse(stockController.text.trim());
                      var imgPath = imageController.text.trim().isEmpty
                          ? _availableAssetImages.first
                          : imageController.text.trim();

          final imageBytes = kIsWeb ? null : _pickedImageBytes;

                      if (isEditing) {
                        final updated = productToEdit.copyWith(
                          name: nameController.text.trim(),
                          category: selectedCategory,
                          price: price,
                          rating: rating,
                          stock: stock,
                          image: imgPath,
                          imageBytes: imageBytes,
                          description: descController.text.trim(),
                          color: selectedColor,
                        );
                        _catalogService.updateProduct(updated);
                      } else {
                        final newProd = Product(
                          id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameController.text.trim(),
                          category: selectedCategory,
                          price: price,
                          rating: rating,
                          stock: stock,
                          image: imgPath,
                          imageBytes: imageBytes,
                          icon: Icons.shopping_bag,
                          color: selectedColor,
                          description: descController.text.trim(),
                        );
                        _catalogService.addProduct(newProd);
                      }

                      Navigator.pop(dialogContext);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(isEditing
                              ? 'Product updated successfully!'
                              : 'Product added successfully!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Text(isEditing ? 'Save Changes' : 'Create Product'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      priceController.dispose();
      ratingController.dispose();
      stockController.dispose();
      descController.dispose();
      imageController.dispose();
    });
  }

  void _confirmDeleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Product'),
          content: Text('Are you sure you want to delete "${product.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                _catalogService.deleteProduct(product.id);
                Navigator.pop(dialogContext);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Product "${product.name}" deleted.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;
    final categoryNames = _catalogService.categoryNames;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Filter & Search Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search products by name or category...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categoryNames.length,
                    itemBuilder: (context, index) {
                      final catName = categoryNames[index];
                      final isSelected = catName == _selectedCategoryFilter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(catName),
                          selected: isSelected,
                          selectedColor: primaryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategoryFilter = catName;
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Product List
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products found.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: ProductImage(
                              product: product,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '\$${product.price.toStringAsFixed(2)} | Category: ${product.category}',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 12,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${product.rating}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.blue),
                                onPressed: () =>
                                    _showProductDialog(productToEdit: product),
                                tooltip: 'Edit Product',
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () =>
                                    _confirmDeleteProduct(product),
                                tooltip: 'Delete Product',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
