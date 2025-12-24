import 'package:flutter/material.dart';
import '../services/api/api_client.dart';

class SaleProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<Map<String, dynamic>> _sales = [];
  Map<String, dynamic> _todaySummary = {};
  Map<String, dynamic>? _latestSale;
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get sales => List.unmodifiable(_sales);
  Map<String, dynamic> get todaySummary => _todaySummary;
  Map<String, dynamic>? get latestSale => _latestSale;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSales({Map<String, dynamic>? params}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.getSales(params: params);

      if (response.statusCode == 200) {
        _sales = List<Map<String, dynamic>>.from(response.data['data']['data']);
      } else {
        _error = 'Failed to load sales';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTodaySales() async {
    try {
      final response = await _apiClient.getTodaySales();

      if (response.statusCode == 200) {
        final data = response.data['data'];
        _todaySummary = data['summary'];
        _sales = List<Map<String, dynamic>>.from(data['sales']);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createSale(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.createSale(data);

      if (response.statusCode == 201) {
        _latestSale = response.data['data']; // Capture the latest sale
        await loadTodaySales(); // Refresh today's sales
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to create sale';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> getSale(int id) async {
    try {
      final response = await _apiClient.getSale(id);

      if (response.statusCode == 200) {
        return response.data['data'];
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return null;
  }

  Future<bool> refundSale(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.refundSale(id, data);

      if (response.statusCode == 200) {
        await loadSales();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }

    return false;
  }

  double getTotalSales() {
    return _sales.fold(0.0, (sum, sale) => sum + (sale['total'] ?? 0.0));
  }

  int getTotalTransactions() {
    return _sales.length;
  }

  double getAverageTransaction() {
    if (_sales.isEmpty) return 0.0;
    return getTotalSales() / _sales.length;
  }
}
