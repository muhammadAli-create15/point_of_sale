import 'package:flutter/material.dart';
import '../services/api/api_client.dart';

class StoreProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _stores = [];
  bool isLoading = false;
  String? error;

  List<Map<String, dynamic>> get stores => _stores;

  Future<void> fetchStores() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await ApiClient().getStores();
      _stores = List<Map<String, dynamic>>.from(response.data['data']);
      print('Fetched stores: $_stores'); // ✅ Debug log
    } catch (e) {
      error = 'Failed to load stores';
    }

    isLoading = false;
    notifyListeners();
  }
}
