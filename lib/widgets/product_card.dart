import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'category_card.dart' show categoryName;

/// Displays a product summary and opens its details.
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  const ProductCard({super.key, required this.product, required this.onTap});

  static const palettes = <List<Color>>[
    [Color(0xFFF8E8DF), Color(0xFFD8A99A)],
    [Color(0xFFF6EBD3), Color(0xFFD6BA83)],
    [Color(0xFFE8EEE5), Color(0xFFB0C3AF)],
    [Color(0xFFE9E5F1), Color(0xFFBFB4D5)],
    [Color(0xFFE5EDF1), Color(0xFFABC4D0)],
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = palettes[product.id.abs() % palettes.length];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: colors,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 12,
                    height: 26,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Colors.black.withValues(alpha: .17),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ProductImage(url: product.thumbnail),
                  ),
                  if (product.discount >= 1)
                    Positioned(
                      top: 9,
                      left: 9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF163D32),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '−${product.discount.round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            categoryName(product.category).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 1,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 34,
            child: Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 13,
                height: 1.25,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  'USD ${product.price.toStringAsFixed(2)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                size: 14,
                color: Color(0xFFD69E2E),
              ),
              Text(
                product.rating.toStringAsFixed(1),
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  final String url;
  const ProductImage({super.key, required this.url});
  @override
  Widget build(BuildContext context) => url.isEmpty
      ? const Icon(Icons.inventory_2_outlined)
      : Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              const Icon(Icons.shopping_bag_outlined, color: Colors.grey),
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
        );
}
