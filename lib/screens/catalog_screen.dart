import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/catalog_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/market_bottom_navigation.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import '../widgets/brand.dart';
import '../widgets/editorial_image.dart';
import '../widgets/category_card.dart';
import 'product_detail_screen.dart';

/// Catalog with stale-while-revalidate caching and pagination.
class CatalogScreen extends StatelessWidget {
  /// Creates a catalog with a cart scoped to this screen.
  const CatalogScreen({
    super.key,
    required this.profile,
    required this.onLogout,
  });

  /// The signed-in user's profile.
  final Map<String, dynamic> profile;

  /// Signs out the current user.
  final Future<void> Function() onLogout;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CatalogProvider()..refresh(),
      child: _CatalogView(profile: profile, onLogout: onLogout),
    );
  }
}

class _CatalogView extends StatefulWidget {
  const _CatalogView({required this.profile, required this.onLogout});

  final Map<String, dynamic> profile;
  final Future<void> Function() onLogout;

  @override
  State<_CatalogView> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<_CatalogView> {
  final search = TextEditingController();
  final searchFocus = FocusNode();
  int tab = 0;

  @override
  void dispose() {
    search.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  void detail(ProductModel p) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (ctx) => ProductDetailScreen(
          product: p,
          onCart: () {
            if (!mounted) return;
            Navigator.pop(ctx);
            setState(() => tab = 1);
          },
          onAdd: (quantity) {
            if (!mounted || !ctx.mounted) return;
            context.read<CatalogProvider>().addToCart(p, quantity: quantity);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();
    final category = catalog.category;
    final query = catalog.query;
    final stamp = catalog.stamp;
    final items = catalog.items;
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
                                if (!mounted) return;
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
                    onChanged: catalog.search,
                  ),
                ),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final c in ['', ...catalog.categories])
                        CategoryCard(
                          slug: c,
                          selected: category == c,
                          onTap: () {
                            search.clear();
                            catalog.selectCategory(c);
                          },
                        ),
                    ],
                  ),
                ),
                if (catalog.offline) const _OfflineBanner(),
                if (stamp.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Actualizado · ${stamp.length >= 16 ? stamp.substring(0, 16).replaceAll('T', '  ') : stamp}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                if (catalog.loading) const LinearProgressIndicator(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: catalog.refresh,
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
                                      '${catalog.total} productos',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                if (catalog.failed)
                                  TextButton(
                                    onPressed: () => catalog.load(),
                                    child: const Text(
                                      'Error de conexión. Reintentar',
                                    ),
                                  ),
                                if (!catalog.loading &&
                                    !catalog.failed &&
                                    items.isEmpty)
                                  TextButton(
                                    onPressed: () {
                                      search.clear();
                                      catalog.selectCategory('');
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
                        if (catalog.more && !catalog.loading)
                          SliverToBoxAdapter(
                            child: TextButton(
                              onPressed: () => catalog.load(append: true),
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
            cart: catalog.cart,
            add: catalog.addToCart,
            remove: catalog.removeFromCart,
          ),
        ],
      ),
      bottomNavigationBar: MarketBottomNavigation(
        selectedIndex: tab,
        cartCount: catalog.cart.length,
        onSelected: (i) => setState(() => tab = i),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sin conexión a Internet',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Mostrando productos guardados',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
