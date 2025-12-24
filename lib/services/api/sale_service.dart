import '../../models/sale.dart';
import 'api_client.dart';

class SaleService {
  final ApiClient _apiClient = ApiClient();

  Future<Sale> createSale(Sale sale) async {
    final response = await _apiClient.createSale(sale.toJson());
    if (response.statusCode == 201) {
      return Sale.fromJson(response.data);
    } else {
      throw Exception('Failed to create sale');
    }
  }

  Future<List<Sale>> getSales() async {
    final response = await _apiClient.getSales();
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => Sale.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load sales');
    }
  }

  Future<Sale> getSale(int id) async {
    final response = await _apiClient.getSale(id);
    if (response.statusCode == 200) {
      return Sale.fromJson(response.data);
    } else {
      throw Exception('Failed to get sale details');
    }
  }

  Future<Sale> refundSale(int id, Map<String, dynamic> refundData) async {
    final response = await _apiClient.refundSale(id, refundData);
    if (response.statusCode == 200) {
      return Sale.fromJson(response.data);
    } else {
      throw Exception('Failed to refund sale');
    }
  }

  Future<List<Sale>> getTodaySales() async {
    final response = await _apiClient.getTodaySales();
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => Sale.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load today’s sales');
    }
  }
}
