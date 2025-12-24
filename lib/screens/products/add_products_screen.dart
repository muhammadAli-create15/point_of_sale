import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:point_of_sale/screens/products/product_list_screen.dart';
import '../../services/api/api_client.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final costPriceController = TextEditingController();
  final sellPriceController = TextEditingController();
  final stockController = TextEditingController();
  final skuController = TextEditingController();
  final barcodeController = TextEditingController();
  bool trackStock = false;
  bool isSubmitting = false;
  File? _imageFile;
  String? selectedCategory;

  final List<Map<String, dynamic>> categories = [
    {'id': '1', 'name': 'Beverages'},
    {'id': '2', 'name': 'Snacks'},
    {'id': '3', 'name': 'Electronics'},
    {'id': '4', 'name': 'Groceries'},
    {'id': '5', 'name': 'Clothings'},
    // Add more categories or fetch from API
  ];

  Future<File> compressImage(File file) async {
    final targetPath = '${file.path}_compressed.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      format: CompressFormat.jpeg,
    );

    if (result != null) {
      return File(result.path); // ✅ Convert to File
    } else {
      throw Exception('Image compression failed');
    }
  }

  //A method to indicate image compression
  Future<File> compressWithIndicator(File file) async {
    File? compressed;

    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      compressed = await compressImage(file);
    } finally {
      Navigator.pop(context); // Close the dialog
    }

    return compressed;
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final file = File(picked.path);

      // 🗜️ Compress immediately after picking
      final compressed = await compressImage(file);

      setState(() {
        _imageFile = compressed; // store compressed version directly
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected & compressed')),
      );
    }
  }

  Future<void> _submitProduct() async {
    print('🔄 Add Product button pressed');

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product image')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      return;
    }

    print('✅ Form validation passed');
    setState(() => isSubmitting = true);

    final storeId = Hive.box('store').get('selected_id');

    final formData = FormData.fromMap({
      'name': nameController.text,
      'description': descriptionController.text,
      'cost_price': double.tryParse(costPriceController.text) ?? 0,
      'sell_price': double.tryParse(sellPriceController.text) ?? 0,
      'sku': skuController.text,
      'barcode': barcodeController.text,
      //'store_id': storeId.toString(),
      'store_id': int.tryParse(storeId.toString()) ?? 0, // ✅ ensure int
      'track_stock': trackStock ? '1' : '0',
      'reorder_level': trackStock ? int.tryParse(stockController.text) ?? 0 : 0,
      if (selectedCategory != null) 'category_id': selectedCategory,
      if (_imageFile != null)
        'image': await MultipartFile.fromFile(
          _imageFile!.path,
          filename: _imageFile!.path.split('/').last,
          contentType: MediaType.parse(
            lookupMimeType(_imageFile!.path) ?? 'image/jpeg',
          ),
        ),
    });

    try {
      print('📤 Sending product data to backend...');
      final response = await ApiClient().createProductMultipart(formData);

      if (response.statusCode == 201) {
        final product = response.data['product'];

        // ✅ Save product to Hive safely
        final box = Hive.isBoxOpen('products')
            ? Hive.box('products')
            : await Hive.openBox('products');

        await box.add({
          'id': product['id'],
          'name': product['name'],
          'sku': product['sku'],
          'barcode': product['barcode'],
          'category': product['category_id'],
          'description': product['description'],
          'costPrice': product['cost_price'],
          'sellPrice': product['sell_price'],
          'trackStock': product['track_stock'] == '1',
          'reorderLevel': product['reorder_level'],
          'imagePath': _imageFile?.path,
          'synced': false,
        });

        // Clear form
        _formKey.currentState?.reset();
        nameController.clear();
        skuController.clear();
        barcodeController.clear();
        descriptionController.clear();
        costPriceController.clear();
        sellPriceController.clear();
        stockController.clear();

        setState(() {
          _imageFile = null;
          selectedCategory = null;
          trackStock = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Product added successfully')),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ProductListScreen()),
        );
      } else {
        throw Exception(response.data.toString());
      }
    } catch (e) {
      print('❌ API error: $e');
      String errorMessage = 'Failed to add product';

      if (e is DioException && e.response?.statusCode == 422) {
        final errors = e.response?.data['errors'];
        if (errors != null && errors is Map) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMessage = firstError.first;
          }
        }
      }

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error'),
          content: Text(errorMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_formKey.currentState!.validate() || _imageFile != null) {
          return await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Discard changes?'),
              content: const Text('You have unsaved changes. Leave anyway?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Leave'),
                ),
              ],
            ),
          );
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Product')),
        body: isSubmitting
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.all(16.w),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Enter product name' : null,
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: skuController,
                        decoration: const InputDecoration(labelText: 'SKU'),
                        validator: (v) => v!.isEmpty ? 'Enter SKU' : null,
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: barcodeController,
                        decoration: const InputDecoration(labelText: 'Barcode'),
                      ),
                      SizedBox(height: 16.h),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat['id'] as String, // ✅ Explicit cast
                            child: Text(cat['name'] as String),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => selectedCategory = val),
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: costPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Cost Price',
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Enter cost price' : null,
                      ),
                      SizedBox(height: 16.h),
                      TextFormField(
                        controller: sellPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Sell Price',
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Enter sell price' : null,
                      ),
                      SizedBox(height: 16.h),
                      SwitchListTile(
                        title: const Text('Track Stock'),
                        value: trackStock,
                        onChanged: (val) => setState(() => trackStock = val),
                      ),
                      if (trackStock)
                        TextFormField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Reorder Level',
                          ),
                          validator: (v) =>
                              v!.isEmpty ? 'Enter reorder level' : null,
                        ),
                      SizedBox(height: 24.h),
                      TextButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.image),
                        label: const Text('Select Product Image'),
                      ),
                      if (_imageFile != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Image.file(_imageFile!, height: 150),
                        ),
                      SizedBox(height: 24.h),
                      ElevatedButton.icon(
                        onPressed: isSubmitting ? null : _submitProduct,
                        icon: const Icon(Icons.check),
                        label: const Text('Add Product'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
