import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api/api_client.dart';

class ProductProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProducts({Map<String, dynamic>? params}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.getProducts(params: params);

      if (response.statusCode == 200) {
        final data = response.data['data']['data'] as List;
        _products = data.map((json) => Product.fromJson(json)).toList();
      } else {
        _error = 'Failed to load products';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    if (query.length < 2) return [];

    try {
      final response = await _apiClient.searchProducts(query);

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        return data.map((json) => Product.fromJson(json)).toList();
      }
    } catch (e) {
      // Handle error silently for search
    }

    return [];
  }

  Future<Product?> createProduct(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.createProduct(data);

      if (response.statusCode == 201) {
        final product = Product.fromJson(response.data['data']);
        _products.add(product);
        notifyListeners();
        return product;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return null;
  }

  Future<bool> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.updateProduct(id, data);

      if (response.statusCode == 200) {
        final updatedProduct = Product.fromJson(response.data['data']);
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = updatedProduct;
          notifyListeners();
        }
        return true;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return false;
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final response = await _apiClient.deleteProduct(id);

      if (response.statusCode == 200) {
        _products.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return false;
  }

  Product? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Product> getLowStockProducts() {
    return _products.where((p) => p.isLowStock).toList();
  }

  List<Product> getProductsByCategory(int categoryId) {
    return _products.where((p) => p.categoryId == categoryId).toList();
  }
}
