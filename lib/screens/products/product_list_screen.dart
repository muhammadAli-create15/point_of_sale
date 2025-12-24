import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:point_of_sale/screens/products/add_products_screen.dart';

import '../../services/api/api_client.dart';
import '../../services/local_db/product_box.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({Key? key}) : super(key: key);

  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Map<String, dynamic>> products = [];
  bool useBackend = true; // For online
  bool isLoading = false;
  bool isFetchingMore = false;
  bool hasMore = true;
  int currentPage = 1;

  TextEditingController searchController = TextEditingController();
  String? selectedCategory;
  List<Map<String, dynamic>> allProducts = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var settingsBox = await Hive.openBox('settings');
      setState(() {
        useBackend = settingsBox.get('useBackend', defaultValue: true);
        searchController.text = settingsBox.get(
          'searchQuery',
          defaultValue: '',
        );
        selectedCategory = settingsBox.get('selectedCategory');
      });
      loadProducts();
      filterProducts(); // ✅ Apply saved filters after loading
    });
  }

  Future<void> syncUnsyncedProducts() async {
    final unsynced = ProductBox.getAll()
        .where((p) => p is Map && p['synced'] == false)
        .toList();

    for (var product in unsynced) {
      try {
        final formData = FormData.fromMap({
          'name': product['name'],
          'sku': product['sku'],
          'barcode': product['barcode'],
          'category_id': product['category'],
          'description': product['description'],
          'cost_price': product['costPrice'],
          'sell_price': product['sellPrice'],
          'track_stock': product['trackStock'] ? '1' : '0',
          'reorder_level': product['reorderLevel'] ?? 0,
        });

        final response = await ApiClient().createProductMultipart(formData);

        if (response.statusCode == 201) {
          final index = ProductBox.getAll().indexOf(product);
          if (index != -1) {
            final updated = Map<String, dynamic>.from(product);
            updated['synced'] = true;
            await ProductBox.box.putAt(index, updated);
          }
        }
      } catch (e) {
        print('❌ Sync failed for product ${product['name']}: $e');
      }
    }
  }

  Future<void> loadProducts({int page = 1}) async {
    if (!useBackend) {
      // ✅ Use ProductBox helper for offline mode
      setState(() {
        allProducts = ProductBox.getAll();
        products = allProducts;
      });
      return;
    }

    if (page == 1) {
      setState(() => isLoading = true);
    } else {
      setState(() => isFetchingMore = true);
    }

    try {
      final response = await ApiClient().getProducts(params: {'page': page});
      final paginated = response.data['data']; // Laravel pagination format

      // ✅ Safely cast each item to Map<String, dynamic>
      final newProducts = (paginated['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      setState(() {
        if (page == 1) {
          allProducts = newProducts;
        } else {
          allProducts.addAll(newProducts);
        }
        products = allProducts;
        currentPage = page;
        hasMore = paginated['next_page_url'] != null;
      });

      // ✅ Cache to Hive only on first page
      if (page == 1) {
        final box = ProductBox.box;
        await box.clear();
        for (var p in products) {
          await ProductBox.addProduct(p);
        }
        syncUnsyncedProducts();
      }
    } catch (e) {
      print('❌ Backend fetch failed: $e');
      if (page == 1) {
        setState(() {
          allProducts = ProductBox.getAll();
          products = allProducts;
        });
      }
    } finally {
      if (page == 1) {
        setState(() => isLoading = false);
      } else {
        setState(() => isFetchingMore = false);
      }
    }
  }

  void filterProducts() {
    final query = searchController.text.toLowerCase();
    setState(() {
      products = allProducts.where((p) {
        final name = (p['name'] ?? '').toLowerCase();
        final sku = (p['sku'] ?? '').toLowerCase();
        final category = p['category']?.toString();
        final matchesSearch = name.contains(query) || sku.contains(query);
        final matchesCategory =
            selectedCategory == null || category == selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  List<String> getCategoryList() {
    final categories = allProducts
        .map((p) => p['category']?['name']) // ✅ Safely extract name
        .where((c) => c != null)
        .toSet()
        .cast<String>()
        .toList();
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Text("Online Sync", style: TextStyle(fontSize: 12)),
                Switch(
                  value: useBackend,
                  onChanged: (val) async {
                    var settingsBox = await Hive.openBox('settings');
                    await settingsBox.put('useBackend', val);

                    setState(() {
                      useBackend = val;
                      loadProducts();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            useBackend
                                ? '🟢 Switched to Online Mode'
                                : '🟠 Switched to Offline Mode',
                          ),
                        ),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [buildFilterBar(), const Divider(), buildProductList()],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );
        },
      ),
    );
  }

  Widget buildFilterBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          decoration: const InputDecoration(
            labelText: 'Search by name or SKU',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (query) {
            Hive.box('settings').put('searchQuery', query);
            filterProducts();
          },
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedCategory,
          decoration: const InputDecoration(
            labelText: 'Filter by Category',
            border: OutlineInputBorder(),
          ),
          items: getCategoryList().map((cat) {
            return DropdownMenuItem<String>(value: cat, child: Text(cat));
          }).toList(),
          onChanged: (val) {
            Hive.box('settings').put('selectedCategory', val);
            setState(() {
              selectedCategory = val;
              filterProducts();
            });
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.clear),
            label: const Text("Clear Filters"),
            onPressed: () {
              searchController.clear();
              selectedCategory = null;
              Hive.box('settings').put('searchQuery', '');
              Hive.box('settings').delete('selectedCategory');
              filterProducts();
            },
          ),
        ),
      ],
    );
  }

  Widget buildProductImage(dynamic imageUrl) {
    final url = (imageUrl is String) ? imageUrl : null;

    if (url == null || url.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.image_not_supported, color: Colors.black54),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        // Optional: add headers if your server needs them
        // headers: const {'Accept': 'image/*'},
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: 60,
            height: 60,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Colors.blueGrey.shade700),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.broken_image, color: Colors.black54),
          );
        },
      ),
    );
  }

  Widget buildProductList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        var product = products[index];

        // 🔍 Debug image_url type and value
        print('image_url: ${product['image_url']}');
        print('image_url type: ${product['image_url'].runtimeType}');
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🖼️ Product Image
                buildProductImage(product['image_url']),
                const SizedBox(width: 12),
                // 📋 Product Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['name'] ?? 'Unnamed',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text("Inventory: ${product['current_stock'] ?? 'N/A'}"),
                      Text("Price: ${product['sell_price'] ?? 'N/A'}"),
                      Text(
                        "Status: ${product['is_active'] == true ? 'Active' : 'Inactive'}",
                      ),
                    ],
                  ),
                ),

                // 🛠️ Right-Aligned Actions
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      tooltip: "Edit Product",
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/product_edit',
                          arguments: product['id'],
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: "Delete Product",
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Confirm Delete"),
                            content: Text(
                              "Are you sure you want to delete '${product['name']}'?",
                            ),
                            actions: [
                              TextButton(
                                child: const Text("Cancel"),
                                onPressed: () => Navigator.pop(ctx),
                              ),
                              TextButton(
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(color: Colors.red),
                                ),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  try {
                                    final response = await ApiClient()
                                        .deleteProduct(product['id']);
                                    if (response.statusCode == 200) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text("Product deleted"),
                                        ),
                                      );
                                      loadProducts(); // Refresh list
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Failed to delete: ${response.statusMessage}",
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Error: $e")),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
