// providers/product_provider.dart
// Loads and caches products per category.
// Each tab reads from this provider — no per-tab state duplication.

import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

enum LoadStatus { idle, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  final ApiService _api;

  // Category-keyed cache so switching tabs is instant after first load.
  final Map<String, List<Product>> _cache = {};
  final Map<String, LoadStatus> _statusMap = {};
  final Map<String, String?> _errorMap = {};

  List<String> _categories = [];

  ProductProvider({ApiService? api}) : _api = api ?? ApiService();

  List<String> get categories => _categories;

  List<Product> productsFor(String category) => _cache[category] ?? [];
  LoadStatus statusFor(String category) =>
      _statusMap[category] ?? LoadStatus.idle;
  String? errorFor(String category) => _errorMap[category];

  // ── Bootstrap ─────────────────────────────────────────────────────────────

  Future<void> init() async {
    _categories = await _api.getCategories();
    notifyListeners();
    // Pre-load first category immediately.
    if (_categories.isNotEmpty) await loadCategory(_categories.first);
  }

  // ── Load (with refresh support) ───────────────────────────────────────────

  Future<void> loadCategory(String category, {bool forceRefresh = false}) async {
    if (!forceRefresh && _statusMap[category] == LoadStatus.loaded) return;

    _statusMap[category] = LoadStatus.loading;
    _errorMap[category] = null;
    notifyListeners();

    try {
      _cache[category] = await _api.getProductsByCategory(category);
      _statusMap[category] = LoadStatus.loaded;
    } catch (e) {
      _errorMap[category] = e.toString().replaceFirst('Exception: ', '');
      _statusMap[category] = LoadStatus.error;
    }

    notifyListeners();
  }

  // Called by pull-to-refresh gesture.
  Future<void> refresh(String category) => loadCategory(category, forceRefresh: true);
}
