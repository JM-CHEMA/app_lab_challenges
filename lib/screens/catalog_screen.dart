import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/catalog_service.dart';
import '../services/cache_service.dart';
import '../widgets/product_card.dart';
import '../widgets/market_bottom_navigation.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import '../widgets/brand.dart';
import '../widgets/editorial_image.dart';
import '../widgets/category_card.dart';
import 'product_detail_screen.dart';

/// Catalog with stale-while-revalidate caching and pagination.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.profile,
    required this.onLogout,
  });
  final Map<String, dynamic> profile;
  final Future<void> Function() onLogout;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final service = CatalogService();
  final cache = CacheService();
  final search = TextEditingController();
  final searchFocus = FocusNode();
  Timer? debounce;
  final cart = <ProductModel>[];
  List<ProductModel> items = [];
  List<String> categories = [];
  String category = '', query = '', stamp = '';
  bool loading = true, offline = false, failed = false, more = false;
  int total = 0, generation = 0;
  String? activeKey;
  @override
  void initState() {
    super.initState();
    load();
    loadCategories();
  }

  /// Restores cached categories before requesting fresh data.
  Future<void> loadCategories() async {
    try {
      final saved = await cache.read('catalog_categories');
      final data = saved?['data'];
      if (mounted && data is Map && data['categories'] is List) {
        setState(
          () => categories = (data['categories'] as List)
              .whereType<String>()
              .toList(),
        );
      }
      final fresh = await service.categories();
      if (mounted) {
        setState(() => categories = fresh);
      }
      await cache.save('catalog_categories', {'categories': fresh});
    } catch (_) {
      // Keep cached categories when the network is unavailable.
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  Future<void> load({bool append = false}) async {
    final request = ++generation;
    final q = query, c = category;
    final skip = append ? items.length : 0;
    final key = 'catalog:$c:$q:$skip';
    final filterKey = 'catalog:$c:$q';
    final changed = activeKey != filterKey;
    activeKey = filterKey;
    setState(() {
      loading = true;
      failed = false;
      offline = false;
      if (!append && changed) {
        items = [];
        total = 0;
        stamp = '';
        more = false;
      }
    });
    void apply(Map<String, dynamic> data) {
      final products = (data['products'] as List)
          .map(
            (e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      items = [...items.take(skip), ...products];
      total = data['total'] as int;
      more = items.length < total;
    }

    try {
      final saved = await cache.read(key);
      if (!mounted || request != generation) return;
      if (saved != null) {
        try {
          setState(() {
            apply(Map<String, dynamic>.from(saved['data'] as Map));
            stamp = saved['time'] as String;
          });
        } catch (_) {
          // Ignore malformed cached catalog data and revalidate.
        }
      }
      final fresh = await service.products(q, c, skip);
      try {
        await cache.save(key, fresh);
      } catch (_) {
        // A storage failure must not hide a successful network response.
      }
      if (!mounted || request != generation) return;
      setState(() {
        apply(fresh);
        stamp = DateTime.now().toIso8601String();
      });
    } catch (_) {
      if (mounted && request == generation) {
        setState(() {
          offline = items.isNotEmpty;
          failed = items.isEmpty;
        });
      }
    } finally {
      if (mounted && request == generation) {
        setState(() => loading = false);
      }
    }
  }

  void detail(ProductModel p) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (ctx) => ProductDetailScreen(
          product: p,
          onCart: () {
            Navigator.pop(ctx);
            setState(() => tab = 1);
          },
          onAdd: (quantity) {
            setState(() => cart.addAll(List.filled(quantity, p)));
            final messenger = ScaffoldMessenger.of(ctx);
            messenger.clearSnackBars();
            messenger.showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                backgroundColor: const Color(0xFF163D32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                duration: const Duration(seconds: 2),
                content: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Agregado al carrito',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$quantity × ${p.title}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    children: [
                      const Brand(),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Cuenta',
                        icon: const Icon(Icons.person_outline_rounded),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ProfileScreen(
                              profile: widget.profile,
                              onLogout: () async {
                                Navigator.pop(context);
                                await widget.onLogout();
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: search,
                    focusNode: searchFocus,
                    decoration: const InputDecoration(
                      hintText: 'Buscar productos',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) {
                      debounce?.cancel();
                      debounce = Timer(const Duration(milliseconds: 450), () {
                        query = v.trim();
                        category = '';
                        load();
                      });
                    },
                  ),
                ),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final c in ['', ...categories])
                        CategoryCard(
                          slug: c,
                          selected: category == c,
                          onTap: () {
                            debounce?.cancel();
                            search.clear();
                            query = '';
                            category = c;
                            load();
                          },
                        ),
                    ],
                  ),
                ),
                if (offline)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Sin conexión · mostrando caché'),
                  ),
                if (stamp.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Actualizado · ${stamp.length >= 16 ? stamp.substring(0, 16).replaceAll('T', '  ') : stamp}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                if (loading) const LinearProgressIndicator(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await Future.wait([load(), loadCategories()]);
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (query.isEmpty && category.isEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: SizedBox(
                                      height: 171,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          const EditorialImage(
                                            editorial: false,
                                          ),
                                          const DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.black54,
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 18,
                                            top: 22,
                                            bottom: 12,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'EDICIÓN ESTUDIO',
                                                  style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 10,
                                                    letterSpacing: 1.3,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                const Text(
                                                  'Objetos que\ncambian el ritmo.',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 24,
                                                    height: 1.05,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      FocusScope.of(context)
                                                          .requestFocus(
                                                            searchFocus,
                                                          ),
                                                  child: const Text(
                                                    'Descubrir  ›',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 20),
                                if (query.isEmpty && category.isEmpty)
                                  const Text(
                                    'SELECCIÓN CURADA',
                                    style: TextStyle(
                                      color: Color(0xFF27865D),
                                      fontSize: 10,
                                      letterSpacing: 1.3,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        query.isNotEmpty
                                            ? 'Resultados'
                                            : category.isEmpty
                                            ? 'Recomendados para ti'
                                            : categoryName(category),
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      '$total productos',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                if (failed)
                                  TextButton(
                                    onPressed: () => load(),
                                    child: const Text(
                                      'Error de conexión. Reintentar',
                                    ),
                                  ),
                                if (!loading && !failed && items.isEmpty)
                                  TextButton(
                                    onPressed: () {
                                      search.clear();
                                      query = '';
                                      category = '';
                                      load();
                                    },
                                    child: const Text(
                                      'Sin productos · Limpiar filtros',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, i) => ProductCard(
                                product: items[i],
                                onTap: () => detail(items[i]),
                              ),
                              childCount: items.length,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 220,
                                  mainAxisExtent: 260,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 18,
                                ),
                          ),
                        ),
                        if (more && !loading)
                          SliverToBoxAdapter(
                            child: TextButton(
                              onPressed: () => load(append: true),
                              child: const Text('Cargar más'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          CartScreen(
            cart: cart,
            add: (p) => setState(() => cart.add(p)),
            remove: (p) => setState(() => cart.remove(p)),
          ),
        ],
      ),
      bottomNavigationBar: MarketBottomNavigation(
        selectedIndex: tab,
        cartCount: cart.length,
        onSelected: (i) => setState(() => tab = i),
      ),
    );
  }
}
