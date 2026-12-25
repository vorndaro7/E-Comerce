import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/catalog_service.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final CatalogService _catalogService = CatalogService.instance;

  final List<IconData> _availableIcons = [
    Icons.devices,
    Icons.checkroom,
    Icons.directions_run,
    Icons.watch,
    Icons.shopping_bag,
    Icons.home,
    Icons.sports_esports,
    Icons.book,
    Icons.fitness_center,
    Icons.kitchen,
    Icons.toys,
    Icons.headset,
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

  void _showCategoryDialog({Category? categoryToEdit}) {
    final isEditing = categoryToEdit != null;
    final nameController =
        TextEditingController(text: isEditing ? categoryToEdit.name : '');
    final descController = TextEditingController(
        text: isEditing ? categoryToEdit.description : '');
    IconData selectedIcon =
        isEditing ? categoryToEdit.icon : _availableIcons.first;

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(isEditing ? 'Edit Category' : 'Add New Category'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category Name',
                          hintText: 'e.g., Electronics',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter category name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Short description of this category',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Select Icon:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableIcons.map((iconData) {
                          final isSelected = selectedIcon == iconData;
                          return InkWell(
                            onTap: () {
                              setDialogState(() {
                                selectedIcon = iconData;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Icon(
                                iconData,
                                color: isSelected ? Colors.white : Colors.black87,
                                size: 24,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      if (isEditing) {
                        _catalogService.updateCategory(
                          categoryToEdit.id,
                          nameController.text.trim(),
                          selectedIcon,
                          descController.text.trim(),
                        );
                      } else {
                        final newCategory = Category(
                          id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameController.text.trim(),
                          icon: selectedIcon,
                          description: descController.text.trim(),
                        );
                        _catalogService.addCategory(newCategory);
                      }
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.pop(context);

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(isEditing
                              ? 'Category updated successfully!'
                              : 'Category added successfully!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Text(isEditing ? 'Save Changes' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      descController.dispose();
    });
  }

  void _confirmDeleteCategory(Category category) {
    final count = _catalogService.getProductCountForCategory(category.name);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Category'),
          content: Text(
            count > 0
                ? 'Move or delete its $count ${count == 1 ? 'product' : 'products'} first.'
                : 'Are you sure you want to delete category "${category.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(count > 0 ? 'Close' : 'Cancel'),
            ),
            if (count == 0) ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                final deleted = _catalogService.deleteCategory(category.id);
                Navigator.pop(context);
                if (!deleted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Category "${category.name}" deleted.'),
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
    final categories = _catalogService.categories;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: categories.isEmpty
          ? const Center(child: Text('No categories available.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final productCount =
                    _catalogService.getProductCountForCategory(cat.name);

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(cat.icon, color: primaryColor),
                    ),
                    title: Text(
                      cat.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (cat.description.isNotEmpty)
                          Text(cat.description,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(
                          '$productCount product(s)',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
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
                              _showCategoryDialog(categoryToEdit: cat),
                          tooltip: 'Edit Category',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          onPressed: () => _confirmDeleteCategory(cat),
                          tooltip: 'Delete Category',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
