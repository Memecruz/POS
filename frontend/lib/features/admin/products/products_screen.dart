import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List _products = [];
  bool _loading = true;

  final Map<String, Color> _categoryColors = {
    'chicken': const Color(0xFFFB8C00),
    'pork'   : const Color(0xFFE53935),
    'beef'   : const Color(0xFF1A237E),
    'other'  : const Color(0xFF43A047),
  };

  final Map<String, IconData> _categoryIcons = {
    'chicken': Icons.egg_alt,
    'pork'   : Icons.lunch_dining,
    'beef'   : Icons.set_meal,
    'other'  : Icons.fastfood,
  };

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final dio = await ApiClient.createDio();
      final response = await dio.get('/admin/products');
      setState(() {
        _products = response.data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }
  void _showAddDialog() {
    final nameController = TextEditingController();
    String selectedCategory = 'chicken';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'e.g. Chicken Breast',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['chicken', 'pork', 'beef', 'other']
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (val) =>
                    setDialogState(() => selectedCategory = val!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) return;
                try {
                  final dio = await ApiClient.createDio();
                  await dio.post('/admin/products', data: {
                    'name'    : nameController.text.trim(),
                    'category': selectedCategory,
                  });
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadProducts();
                } catch (e) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(dynamic product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "${product['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                final dio = await ApiClient.createDio();
                await dio.delete('/admin/products/${product['id']}');
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadProducts();
              } catch (e) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _showAddDialog,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProducts,
              child: _products.isEmpty
                  ? const Center(child: Text('No products yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        final p = _products[index];
                        final color = _categoryColors[p['category']] ?? Colors.grey;
                        final icon = _categoryIcons[p['category']] ?? Icons.fastfood;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade200,
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(icon, color: color),
                            ),
                            title: Text(
                              p['name'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              p['category'].toString().toUpperCase(),
                              style: TextStyle(color: color),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _showDeleteDialog(p),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}