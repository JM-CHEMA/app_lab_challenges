import 'package:flutter/material.dart';

import 'product_card.dart';

const categoryNames = <String, String>{
  '': 'Todos',
  'beauty': 'Belleza',
  'fragrances': 'Perfumes',
  'furniture': 'Muebles',
  'groceries': 'Despensa',
  'home-decoration': 'Decoración',
  'kitchen-accessories': 'Cocina',
  'laptops': 'Computadoras',
  'mens-shirts': 'Camisas',
  'mens-shoes': 'Calzado',
  'mens-watches': 'Relojes',
  'mobile-accessories': 'Accesorios',
  'motorcycle': 'Motos',
  'skin-care': 'Cuidado facial',
  'smartphones': 'Celulares',
  'sports-accessories': 'Deportes',
  'sunglasses': 'Lentes',
  'tablets': 'Tabletas',
  'tops': 'Blusas',
  'vehicle': 'Vehículos',
  'womens-bags': 'Bolsos',
  'womens-dresses': 'Vestidos',
  'womens-jewellery': 'Joyería',
  'womens-shoes': 'Zapatos',
  'womens-watches': 'Relojes',
};
String categoryName(String value) =>
    categoryNames[value] ?? value.replaceAll('-', ' ');
const categoryImages = <String, String>{
  'beauty': 'beauty/essence-mascara-lash-princess',
  'fragrances': 'fragrances/chanel-coco-noir-eau-de',
  'furniture': 'furniture/annibale-colombo-sofa',
  'groceries': 'groceries/apple',
  'home-decoration': 'home-decoration/decoration-swing',
  'kitchen-accessories': 'kitchen-accessories/black-whisk',
  'laptops': 'laptops/apple-macbook-pro-14-inch-space-grey',
  'mens-shirts': 'mens-shirts/blue-&-black-check-shirt',
  'smartphones': 'smartphones/iphone-5s',
  'womens-bags': 'womens-bags/blue-women\'s-handbag',
  'sports-accessories': 'sports-accessories/basketball',
};
String productArt(String path) =>
    'https://cdn.dummyjson.com/product-images/$path/thumbnail.webp';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.slug,
    required this.selected,
    required this.onTap,
  });
  final String slug;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final palette = ProductCard.palettes;
    final index =
        slug.codeUnits.fold<int>(0, (sum, code) => sum + code) % palette.length;
    final colors = slug.isEmpty
        ? [const Color(0xFFF0F5F0), const Color(0xFFD6E5DA)]
        : palette[index];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Container(
              height: 62,
              width: 62,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: categoryImages.containsKey(slug)
                  ? ProductImage(url: productArt(categoryImages[slug]!))
                  : Icon(
                      slug.isEmpty
                          ? Icons.grid_view_rounded
                          : Icons.category_outlined,
                      color: const Color(0xFF163D32),
                    ),
            ),
            const SizedBox(height: 5),
            Text(
              categoryName(slug),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
