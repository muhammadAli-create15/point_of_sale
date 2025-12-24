import '../../models/product.dart';
import 'api_client.dart';

class ProductService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Product>> getProducts() async {
    final response = await _apiClient.getProducts();
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<Product> createProduct(Product product) async {
    final response = await _apiClient.createProduct(product.toJson());
    if (response.statusCode == 201) {
      return Product.fromJson(response.data);
    } else {
      throw Exception('Failed to create product');
    }
  }

  Future<Product> updateProduct(int id, Product product) async {
    final response = await _apiClient.updateProduct(id, product.toJson());
    if (response.statusCode == 200) {
      return Product.fromJson(response.data);
    } else {
      throw Exception('Failed to update product');
    }
  }

  Future<void> deleteProduct(int id) async {
    final response = await _apiClient.deleteProduct(id);
    if (response.statusCode != 204) {
      throw Exception('Failed to delete product');
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    final response = await _apiClient.searchProducts(query);
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception('Product search failed');
    }
  }
}
