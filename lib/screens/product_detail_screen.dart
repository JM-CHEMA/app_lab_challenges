import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../widgets/category_card.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  final ValueChanged<int> onAdd;
  final VoidCallback onCart;
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onCart,
  });
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1, imageIndex = 0;

  ProductModel get product => widget.product;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final images = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;
    final available = product.stock == null || product.stock! > 0;
    final maxQuantity = (product.stock ?? 99).clamp(1, 99);
    const green = Color(0xFF163D32);
    final accent = c.brightness == Brightness.dark
        ? const Color(0xFF62AD88)
        : const Color(0xFF27865D);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: (constraints.maxHeight - 350)
                      .clamp(130.0, 300.0)
                      .toDouble(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors:
                                ProductCard.palettes[product.id.abs() %
                                    ProductCard.palettes.length],
                          ),
                        ),
                        child: PageView(
                          onPageChanged: (i) => setState(() => imageIndex = i),
                          children: [
                            for (final url in images) ProductImage(url: url),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 17,
                        child: IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: green,
                          ),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, size: 21),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 17,
                        child: IconButton(
                          tooltip: 'Ver carrito',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: green,
                          ),
                          onPressed: widget.onCart,
                          icon: const Icon(Icons.shopping_bag_outlined),
                        ),
                      ),
                      Positioned(
                        bottom: 18,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < images.length; i++)
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: i == imageIndex ? 14 : 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i == imageIndex ? accent : c.outline,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 14,
                        right: 17,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${imageIndex + 1} / ${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(19, 10, 19, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              categoryName(product.category).toUpperCase(),
                              style: TextStyle(
                                color: accent,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFD69E2E),
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: TextStyle(
                              color: c.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onSurface,
                          fontSize: 23,
                          height: 1.1,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(
                            'USD ${product.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: c.onSurface,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (product.discount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE1F0E8),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '−${product.discount.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  color: green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Divider(color: c.outlineVariant),
                      const SizedBox(height: 5),
                      Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (context) => SafeArea(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: Text(product.description),
                              ),
                            ),
                          ),
                          child: Text(
                            'Leer más',
                            style: TextStyle(color: c.onSurface),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: c.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: available ? accent : c.error,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFDCEEE4),
                                  width: 3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    available ? 'Disponible' : 'Agotado',
                                    style: TextStyle(
                                      color: c.onSurface,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (product.stock != null)
                                    Text(
                                      '${product.stock} unidades',
                                      style: TextStyle(
                                        color: c.onSurfaceVariant,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Cantidad',
                              style: TextStyle(
                                color: c.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: c.outlineVariant),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: quantity > 1
                                      ? () => setState(() => quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 18),
                                ),
                                Text(
                                  '$quantity',
                                  style: TextStyle(color: c.onSurface),
                                ),
                                IconButton(
                                  onPressed: available && quantity < maxQuantity
                                      ? () => setState(() => quantity++)
                                      : null,
                                  icon: const Icon(Icons.add, size: 18),
                                ),
                              ],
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
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(color: c.onSurfaceVariant, fontSize: 11),
                    ),
                    Text(
                      'USD ${(product.price * quantity).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: c.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: available
                        ? () {
                            widget.onAdd(quantity);
                          }
                        : null,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text(
                      'Agregar al carrito',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
