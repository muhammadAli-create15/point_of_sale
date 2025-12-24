import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;
  String? _baseUrl;
  String? _token;

  static get baseUrl => 'http://192.168.210.52:8000';
  // static get baseUrl => 'http://10.149.6.83:8000';

  void init({required String baseUrl}) {
    _baseUrl = baseUrl;
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 240),
        receiveTimeout: const Duration(seconds: 240),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _clearToken();
            // TODO: handle forced logout/navigation if needed
          }
          handler.next(error);
        },
      ),
    );
  }

  void setToken(String token) {
    _token = token;
  }

  Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ===== Generic HTTP Methods =====

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {Map<String, dynamic>? data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {Map<String, dynamic>? data}) {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path, {Map<String, dynamic>? data}) {
    return _dio.delete(path, data: data);
  }

  // ===== Auth endpoints =====
  Future<Response> register(Map<String, dynamic> data) {
    return _dio.post('/api/v1/auth/register', data: data);
  }

  Future<Response> login(Map<String, dynamic> data) {
    return _dio.post('/api/v1/auth/login', data: data);
  }

  Future<Response> logout() {
    return _dio.post('/api/v1/auth/logout');
  }

  Future<Response> refreshToken() {
    return _dio.post('/api/v1/auth/refresh');
  }

  Future<Response> getCurrentUser() {
    return _dio.get('/api/v1/auth/me');
  }

  // ===== Store endpoints =====
  Future<Response> getStores() {
    return _dio.get('/api/v1/stores');
  }

  // ===== Product endpoints =====
  Future<Response> getProducts({Map<String, dynamic>? params}) {
    return _dio.get('/api/v1/products', queryParameters: params);
  }

  Future<Response> createProduct(Map<String, dynamic> data) {
    return _dio.post('/api/v1/products', data: data);
  }

  Future<Response> updateProduct(int id, Map<String, dynamic> data) {
    return _dio.put('/api/v1/products/$id', data: data);
  }

  Future<Response> deleteProduct(int id) {
    return _dio.delete('/api/v1/products/$id');
  }

  Future<Response> searchProducts(String query) {
    return _dio.get('/api/v1/products/search', queryParameters: {'q': query});
  }

  // ===== Sales endpoints =====
  Future<Response> createSale(Map<String, dynamic> data) {
    return _dio.post('/api/v1/sales', data: data);
  }

  Future<Response> getSales({Map<String, dynamic>? params}) {
    return _dio.get('/api/v1/sales', queryParameters: params);
  }

  Future<Response> getSale(int id) {
    return _dio.get('/api/v1/sales/$id');
  }

  Future<Response> refundSale(int id, Map<String, dynamic> data) {
    return _dio.post('/api/v1/sales/$id/refund', data: data);
  }

  Future<Response> getTodaySales() {
    return _dio.get('/api/v1/sales/today');
  }

  // ===== Inventory endpoints =====
  Future<Response> getStockLevels({Map<String, dynamic>? params}) {
    return _dio.get('/api/v1/inventory/stock-levels', queryParameters: params);
  }

  Future<Response> createInventoryMovement(Map<String, dynamic> data) {
    return _dio.post('/api/v1/inventory/movements', data: data);
  }

  Future<Response> adjustStock(Map<String, dynamic> data) {
    return _dio.post('/api/v1/inventory/adjust', data: data);
  }

  Future<Response> getLowStock() {
    return _dio.get('/api/v1/inventory/low-stock');
  }

  Future<Response> createProductMultipart(FormData formData) {
    return _dio.post('/api/v1/products', data: formData);
  }

  //Receipt endpoints
  // ===== Receipt endpoint =====
  Future<Response> createReceipt(Map<String, dynamic> data) {
    return _dio.post('/api/v1/receipts', data: data);
  }

  // ===== Report endpoints =====
  Future<Response> getSalesReport({Map<String, dynamic>? params}) {
    return _dio.get('/api/v1/reports/sales', queryParameters: params);
  }

  Future<Response> getInventoryTurnoverReport({Map<String, dynamic>? params}) {
    return _dio.get(
      '/api/v1/reports/inventory/turnover',
      queryParameters: params,
    );
  }
}
