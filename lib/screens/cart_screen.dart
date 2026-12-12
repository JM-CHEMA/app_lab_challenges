import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../widgets/category_card.dart';
import '../widgets/purchase_success.dart';

class CartScreen extends StatelessWidget {
  final List<ProductModel> cart;
  final ValueChanged<ProductModel> add, remove;
  const CartScreen({
    super.key,
    required this.cart,
    required this.add,
    required this.remove,
  });
  Future<void> _checkout(BuildContext context, String total) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final c = Theme.of(context).colorScheme;
        final accent = c.brightness == Brightness.dark
            ? const Color(0xFF62AD88)
            : const Color(0xFF163D32);
        return Dialog(
          backgroundColor: c.surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.receipt_long_outlined,
                        size: 30,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Confirma tu pedido',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      color: c.onSurface,
                      letterSpacing: -.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Revisa tu selección antes de continuar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        for (final product in {
                          for (final p in cart) p.id: p,
                        }.values) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  product.title,
                                  style: TextStyle(
                                    color: c.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'USD ${(product.price * cart.where((p) => p.id == product.id).length).toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${cart.where((p) => p.id == product.id).length} × USD ${product.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: c.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: List.generate(
                            24,
                            (_) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: Container(height: 1, color: c.outline),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Total',
                                style: TextStyle(
                                  color: c.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                total,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF163D32),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Confirmar compra'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.onSurface,
                      side: BorderSide(color: c.outlineVariant),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    for (final product in List<ProductModel>.of(cart)) {
      remove(product);
    }
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PurchaseSuccess(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final accent = c.brightness == Brightness.dark
        ? const Color(0xFF62AD88)
        : const Color(0xFF27865D);
    final products = {for (final p in cart) p.id: p}.values.toList();
    final total = cart.fold<double>(0, (sum, p) => sum + p.price);
    String money(double value) => 'USD ${value.toStringAsFixed(2)}';
    TextStyle muted(double size) =>
        TextStyle(color: c.onSurfaceVariant, fontSize: size);
    TextStyle ink(double size, [FontWeight weight = FontWeight.w500]) =>
        TextStyle(color: c.onSurface, fontSize: size, fontWeight: weight);
    TextStyle eyebrow() => TextStyle(
      color: accent,
      fontSize: 10,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w700,
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TU SELECCIÓN', style: eyebrow()),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text('Carrito', style: ink(29).copyWith(letterSpacing: -1.2)),
                  const SizedBox(width: 9),
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Color(0xFF163D32),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    if (cart.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 80),
                        child: Column(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 64,
                              color: accent,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Tu selección empieza aquí',
                              textAlign: TextAlign.center,
                              style: ink(22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Explora el catálogo y agrega tus productos.',
                              textAlign: TextAlign.center,
                              style: muted(13),
                            ),
                          ],
                        ),
                      ),
                    for (final p in products) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 94,
                                height: 115,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors:
                                        ProductCard.palettes[p.id.abs() %
                                            ProductCard.palettes.length],
                                  ),
                                ),
                                child: ProductImage(url: p.thumbnail),
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    categoryName(p.category).toUpperCase(),
                                    style: muted(9).copyWith(letterSpacing: .6),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    p.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: ink(13),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    money(p.price),
                                    style: ink(14, FontWeight.w700),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: c.outlineVariant,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed:
                                                  cart
                                                          .where(
                                                            (e) => e.id == p.id,
                                                          )
                                                          .length >
                                                      1
                                                  ? () => remove(p)
                                                  : null,
                                              icon: const Icon(
                                                Icons.remove,
                                                size: 17,
                                              ),
                                            ),
                                            Text(
                                              '${cart.where((e) => e.id == p.id).length}',
                                              style: ink(12),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () => add(p),
                                              icon: const Icon(
                                                Icons.add,
                                                size: 17,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'Eliminar producto',
                                        onPressed: () {
                                          final count = cart
                                              .where((e) => e.id == p.id)
                                              .length;
                                          for (var i = 0; i < count; i++) {
                                            remove(p);
                                          }
                                        },
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: c.onSurfaceVariant,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: c.outlineVariant),
                    ],
                  ],
                ),
              ),
              if (cart.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RESUMEN DEL PEDIDO', style: eyebrow()),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Artículos (${cart.length})', style: muted(12)),
                          Text(money(total), style: muted(12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Divider(color: c.outlineVariant),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: ink(17, FontWeight.w700)),
                          Text(money(total), style: ink(17, FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _checkout(context, money(total)),
                          child: const Text('Realizar compra'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
