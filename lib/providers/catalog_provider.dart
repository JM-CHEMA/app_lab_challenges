import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/cache_service.dart';
import '../services/catalog_service.dart';

/// Manages catalog data and the cart for one catalog screen.
class CatalogProvider extends ChangeNotifier {
  final _service = CatalogService();
  final _cache = CacheService();
  final _cart = <ProductModel>[];
  Timer? _debounce;
  List<ProductModel> _items = const [];
  List<String> _categories = const [];
  String _category = '', _query = '', _stamp = '';
  bool _loading = true, _offline = false, _failed = false, _more = false;
  int _total = 0, _generation = 0, _categoryGeneration = 0;
  String? _activeKey;
  bool _disposed = false;

  /// Products loaded for the active filters.
  List<ProductModel> get items => _items;

  /// Category slugs available for filtering.
  List<String> get categories => _categories;

  /// The selected category slug, or an empty string for all categories.
  String get category => _category;

  /// The applied search query after debouncing.
  String get query => _query;

  /// The ISO 8601 timestamp of the displayed catalog data.
  String get stamp => _stamp;

  /// Whether products are being loaded or revalidated.
  bool get loading => _loading;

  /// Whether a failed request left previously loaded products on screen.
  bool get offline => _offline;

  /// Whether a request failed with no products available to display.
  bool get failed => _failed;

  /// Whether more products are available for the active filters.
  bool get more => _more;

  /// The total product count for the active filters.
  int get total => _total;

  /// A read-only view of the products in this session's cart.
  late final List<ProductModel> cart = UnmodifiableListView(_cart);

  /// Applies a search after 450 milliseconds without further edits.
  void search(String value) {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _query = value.trim();
      _category = '';
      unawaited(load());
    });
  }

  /// Selects a category and clears any pending or applied search.
  void selectCategory(String category) {
    _debounce?.cancel();
    _query = '';
    _category = category;
    unawaited(load());
  }

  /// Adds [quantity] units of [product] to the current cart.
  void addToCart(ProductModel product, {int quantity = 1}) {
    if (_disposed) return;
    _cart.addAll(List.filled(quantity, product));
    notifyListeners();
  }

  /// Removes one matching unit of [product] from the current cart.
  void removeFromCart(ProductModel product) {
    if (_disposed) return;
    if (_cart.remove(product)) notifyListeners();
  }

  /// Reloads the current products and available categories.
  Future<void> refresh() async {
    await Future.wait([load(), _loadCategories()]);
  }

  /// Restores cached categories before requesting fresh data.
  Future<void> _loadCategories() async {
    if (_disposed) return;
    final request = ++_categoryGeneration;
    try {
      final saved = await _cache.read('catalog_categories');
      if (_disposed || request != _categoryGeneration) return;
      final data = saved?['data'];
      if (data is Map && data['categories'] is List) {
        _categories = List.unmodifiable(
          (data['categories'] as List).whereType<String>(),
        );
        notifyListeners();
      }
      final fresh = await _service.categories();
      if (_disposed || request != _categoryGeneration) return;
      _categories = List.unmodifiable(fresh);
      notifyListeners();
      await _cache.save('catalog_categories', {'categories': fresh});
    } catch (_) {
      // Keep cached categories when the network is unavailable.
    }
  }

  /// Loads cached and fresh products, optionally appending the next page.
  Future<void> load({bool append = false}) async {
    if (_disposed) return;
    final request = ++_generation;
    final q = _query, c = _category;
    final skip = append ? _items.length : 0;
    final key = 'catalog:$c:$q:$skip';
    final filterKey = 'catalog:$c:$q';
    final changed = _activeKey != filterKey;
    _activeKey = filterKey;
    _loading = true;
    _failed = false;
    _offline = false;
    if (!append && changed) {
      _items = const [];
      _total = 0;
      _stamp = '';
      _more = false;
    }
    notifyListeners();

    bool isCurrent() => !_disposed && request == _generation;

    void apply(Map<String, dynamic> data, String stamp) {
      final products = (data['products'] as List).map(
        (e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)),
      );
      final total = data['total'] as int;
      _items = List.unmodifiable([..._items.take(skip), ...products]);
      _total = total;
      _more = _items.length < total;
      _stamp = stamp;
    }

    try {
      final saved = await _cache.read(key);
      if (!isCurrent()) return;
      if (saved != null) {
        try {
          apply(
            Map<String, dynamic>.from(saved['data'] as Map),
            saved['time'] as String,
          );
          notifyListeners();
        } catch (_) {
          // Ignore malformed cached catalog data and revalidate.
        }
      }
      final fresh = await _service.products(q, c, skip);
      if (!isCurrent()) return;
      try {
        await _cache.save(key, fresh);
      } catch (_) {
        // A storage failure must not hide a successful network response.
      }
      if (!isCurrent()) return;
      apply(fresh, DateTime.now().toIso8601String());
    } catch (_) {
      if (isCurrent()) {
        _offline = _items.isNotEmpty;
        _failed = _items.isEmpty;
      }
    } finally {
      if (isCurrent()) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
