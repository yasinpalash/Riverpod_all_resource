// services/api_service.dart
// Handles all HTTP calls to https://fakestoreapi.com/

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  static const String _baseUrl = 'https://fakestoreapi.com';

  // ── Auth ──────────────────────────────────────────────────────────────────

  /// Returns a JWT token string on success, throws on failure.
  Future<String> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    print(response.statusCode);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['token'] as String;
    } else {
      throw Exception('Invalid credentials. Try: johnd / m38rmF\$');
    }
  }

  // ── Users ─────────────────────────────────────────────────────────────────

  Future<User> getUser(int userId) async {
    final response = await http.get(Uri.parse('$_baseUrl/users/$userId'));
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load user');
  }

  // ── Products ──────────────────────────────────────────────────────────────

  Future<List<Product>> getAllProducts() async {
    final response = await http.get(Uri.parse('$_baseUrl/products'));
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load products');
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/products/category/$category'));
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load products for $category');
  }

  Future<List<String>> getCategories() async {
    final response =
        await http.get(Uri.parse('$_baseUrl/products/categories'));
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list.cast<String>();
    }
    throw Exception('Failed to load categories');
  }
}
