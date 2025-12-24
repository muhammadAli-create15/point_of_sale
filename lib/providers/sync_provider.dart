import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';

class SyncProvider extends ChangeNotifier {
  bool _isSyncing = false;
  String _status = "Idle";
  DateTime? _lastSyncTime;

  bool get isSyncing => _isSyncing;
  String get status => _status;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Replace with your Laravel API base URL
  final String _apiBaseUrl = "https://yourserver.com/api";

  Future<void> syncAll() async {
    var connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      _status = "Offline – waiting for connection";
      notifyListeners();
      return;
    }

    _isSyncing = true;
    _status = "Syncing with server...";
    notifyListeners();

    try {
      await _syncProducts();
      await _syncSales();

      _status = "Sync completed successfully";
      _lastSyncTime = DateTime.now();
    } catch (e) {
      _status = "Sync failed: $e";
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncProducts() async {
    final box = await Hive.openBox('products');
    final unsynced = box.values.where((p) => p['synced'] == false).toList();

    // Upload unsynced products
    for (var product in unsynced) {
      final response = await http.post(
        Uri.parse("$_apiBaseUrl/products"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(product),
      );

      if (response.statusCode == 201) {
        product['synced'] = true;
        await box.put(product['id'], product);
      }
    }

    // Download updated products
    final response = await http.get(Uri.parse("$_apiBaseUrl/products"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var p in data) {
        await box.put(p['id'], p);
      }
    }
  }

  Future<void> _syncSales() async {
    final box = await Hive.openBox('sales');
    final unsynced = box.values.where((s) => s['synced'] == false).toList();

    for (var sale in unsynced) {
      final response = await http.post(
        Uri.parse("$_apiBaseUrl/sales"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(sale),
      );

      if (response.statusCode == 201) {
        sale['synced'] = true;
        await box.put(sale['id'], sale);
      }
    }

    // Download latest sales
    final response = await http.get(Uri.parse("$_apiBaseUrl/sales"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      for (var s in data) {
        await box.put(s['id'], s);
      }
    }
  }
}
