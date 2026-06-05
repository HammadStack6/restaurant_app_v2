import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';
import '../models/food.dart';
import '../models/order.dart';
import '../models/user.dart';

class ApiService {
  // Android emulator  → 10.0.2.2
  // iOS simulator     → localhost
  // Real device       → your machine's local IP e.g. 192.168.1.x
  static const String baseUrl = "http://10.227.141.73:3000";

  // ── Helpers ──────────────────────────────────────────────────────────────

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthStorage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decode(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw ApiException(
        body['message'] ?? 'Something went wrong',
        res.statusCode,
      );
    }
    return body;
  }

  // ── AUTH ─────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _decode(res);
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return _decode(res);
  }

  // ── FOODS ─────────────────────────────────────────────────────────────────

  static Future<List<Food>> getFoods({String? category, String? search}) async {
    String url = "$baseUrl/foods";
    final params = <String, String>{};
    if (category != null && category != 'All') params['category'] = category;
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (params.isNotEmpty) {
      url += '?${Uri(queryParameters: params).query}';
    }

    final res = await http.get(Uri.parse(url));
    final List data = _decode(res);
    return data.map((j) => Food.fromJson(j)).toList();
  }

  static Future<List<String>> getCategories() async {
    final res = await http.get(Uri.parse("$baseUrl/foods/categories"));
    final List data = _decode(res);
    return data.cast<String>();
  }

  // Admin: add food with optional image file (from image picker)
  static Future<void> addFood({
    required String name,
    required double price,
    required String description,
    required String category,
    File? imageFile,
    String? imageUrl,
  }) async {
    final token = await AuthStorage.getToken();

    if (imageFile != null) {
      // multipart/form-data for file upload
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/foods"),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['name']        = name;
      request.fields['price']       = price.toString();
      request.fields['description'] = description;
      request.fields['category']    = category;
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
      final streamed = await request.send();
      if (streamed.statusCode >= 400) {
        final body = await streamed.stream.bytesToString();
        throw ApiException(jsonDecode(body)['message'] ?? 'Upload failed', streamed.statusCode);
      }
    } else {
      // JSON with imageUrl
      final headers = await _authHeaders();
      final res = await http.post(
        Uri.parse("$baseUrl/foods"),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'price': price,
          'description': description,
          'category': category,
          'imageUrl': imageUrl ?? '',
        }),
      );
      _decode(res);
    }
  }

  // Admin: update food
  static Future<void> updateFood(
    int id, {
    String? name,
    double? price,
    String? description,
    String? category,
    File? imageFile,
    String? imageUrl,
  }) async {
    final token = await AuthStorage.getToken();

    if (imageFile != null) {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse("$baseUrl/foods/$id"),
      );
      request.headers['Authorization'] = 'Bearer $token';
      if (name != null)        request.fields['name']        = name;
      if (price != null)       request.fields['price']       = price.toString();
      if (description != null) request.fields['description'] = description;
      if (category != null)    request.fields['category']    = category;
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
      await request.send();
    } else {
      final headers = await _authHeaders();
      final body = <String, dynamic>{};
      if (name != null)        body['name']        = name;
      if (price != null)       body['price']       = price;
      if (description != null) body['description'] = description;
      if (category != null)    body['category']    = category;
      if (imageUrl != null)    body['imageUrl']    = imageUrl;
      final res = await http.put(
        Uri.parse("$baseUrl/foods/$id"),
        headers: headers,
        body: jsonEncode(body),
      );
      _decode(res);
    }
  }

  // Admin: delete food
  static Future<void> deleteFood(int id) async {
    final headers = await _authHeaders();
    final res = await http.delete(Uri.parse("$baseUrl/foods/$id"), headers: headers);
    _decode(res);
  }

  // ── ORDERS ────────────────────────────────────────────────────────────────

  // User: place order — items = [{ food_id, quantity }]
  static Future<void> placeOrder(List<Map<String, int>> items) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse("$baseUrl/orders"),
      headers: headers,
      body: jsonEncode({'items': items}),
    );
    _decode(res);
  }

  // User: my orders
  static Future<List<Order>> getMyOrders() async {
    final headers = await _authHeaders();
    final res = await http.get(Uri.parse("$baseUrl/orders/my"), headers: headers);
    final List data = _decode(res);
    return data.map((j) => Order.fromJson(j)).toList();
  }

  // Admin: all orders, optional status filter
  static Future<List<Order>> getAllOrders({String? status}) async {
    final headers = await _authHeaders();
    String url = "$baseUrl/orders";
    if (status != null && status != 'All') url += '?status=$status';
    final res = await http.get(Uri.parse(url), headers: headers);
    final List data = _decode(res);
    return data.map((j) => Order.fromJson(j)).toList();
  }

  // Admin: dashboard stats
  static Future<OrderStats> getOrderStats() async {
    final headers = await _authHeaders();
    final res = await http.get(Uri.parse("$baseUrl/orders/stats"), headers: headers);
    return OrderStats.fromJson(_decode(res));
  }

  // Admin: update order status
  static Future<void> updateOrderStatus(int orderId, String status) async {
    final headers = await _authHeaders();
    final res = await http.patch(
      Uri.parse("$baseUrl/orders/$orderId/status"),
      headers: headers,
      body: jsonEncode({'status': status}),
    );
    _decode(res);
  }
}

// Simple exception carrying message + HTTP status code
class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
