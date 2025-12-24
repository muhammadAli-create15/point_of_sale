import 'package:flutter/material.dart';
import '../services/api/api_client.dart';

class InventoryProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<Map<String, dynamic>> _stockLevels = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get stockLevels => List.unmodifiable(_stockLevels);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadStockLevels({Map<String, dynamic>? params}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.getStockLevels(params: params);

      if (response.statusCode == 200) {
        _stockLevels = List<Map<String, dynamic>>.from(response.data['data']);
      } else {
        _error = 'Failed to load stock levels';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createInventoryMovement(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.createInventoryMovement(data);

      if (response.statusCode == 201) {
        // Reload stock levels
        await loadStockLevels();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return false;
  }

  Future<bool> adjustStock(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.adjustStock(data);

      if (response.statusCode == 200) {
        // Reload stock levels
        await loadStockLevels();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return false;
  }

  Future<List<Map<String, dynamic>>> getLowStock() async {
    try {
      final response = await _apiClient.getLowStock();

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return [];
  }

  List<Map<String, dynamic>> getLowStockItems() {
    return _stockLevels
        .where((stock) => stock['is_low_stock'] == true)
        .toList();
  }

  int getLowStockCount() {
    return _stockLevels.where((stock) => stock['is_low_stock'] == true).length;
  }
}
