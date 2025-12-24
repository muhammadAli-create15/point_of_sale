import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ProductEditScreen extends StatefulWidget {
  final String productId;

  const ProductEditScreen({Key? key, required this.productId})
    : super(key: key);

  @override
  _ProductEditScreenState createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  void loadProduct() async {
    var box = await Hive.openBox('products');
    var product = box.get(widget.productId);
    if (product != null) {
      _nameController.text = product['name'];
      _priceController.text = product['price'].toString();
    }
  }

  void saveProduct() async {
    var box = await Hive.openBox('products');
    await box.put(widget.productId, {
      'name': _nameController.text,
      'price': double.tryParse(_priceController.text) ?? 0,
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Product updated!')));
    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    loadProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Product")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Product Name'),
            ),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveProduct,
              child: const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }
}
