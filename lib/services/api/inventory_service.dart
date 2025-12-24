import '../../models/inventory_management.dart';
import 'api_client.dart';

class InventoryService {
  final ApiClient _apiClient = ApiClient();

  Future<List<InventoryMovement>> getStockLevels() async {
    final response = await _apiClient.getStockLevels();
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => InventoryMovement.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch stock levels');
    }
  }

  Future<InventoryMovement> createMovement(InventoryMovement movement) async {
    final response = await _apiClient.createInventoryMovement(
      movement.toJson(),
    );
    if (response.statusCode == 201) {
      return InventoryMovement.fromJson(response.data);
    } else {
      throw Exception('Failed to create inventory movement');
    }
  }

  Future<InventoryMovement> adjustStock(Map<String, dynamic> data) async {
    final response = await _apiClient.adjustStock(data);
    if (response.statusCode == 200) {
      return InventoryMovement.fromJson(response.data);
    } else {
      throw Exception('Failed to adjust stock');
    }
  }

  Future<List<InventoryMovement>> getLowStock() async {
    final response = await _apiClient.getLowStock();
    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((e) => InventoryMovement.fromJson(e)).toList();
    } else {
      throw Exception('Failed to get low stock items');
    }
  }
}
