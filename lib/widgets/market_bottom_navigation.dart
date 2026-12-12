import 'package:flutter/material.dart';

class MarketBottomNavigation extends StatelessWidget {
  const MarketBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.cartCount,
    required this.onSelected,
  });

  final int selectedIndex;
  final int cartCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = theme.brightness == Brightness.dark
        ? const Color(0xFF62AD88)
        : const Color(0xFF163D32);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(2, (index) {
              final selected = selectedIndex == index;
              final color = selected ? active : scheme.onSurfaceVariant;
              final label = index == 0 ? 'Inicio' : 'Carrito';
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: index == 1 ? '$label, $cartCount artículos' : label,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onSelected(index),
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          if (selected)
                            Container(
                              width: 28,
                              height: 2,
                              decoration: BoxDecoration(
                                color: const Color(0xFF27865D),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Badge(
                                  isLabelVisible: index == 1 && cartCount > 0,
                                  backgroundColor: const Color(0xFFCF4B43),
                                  textColor: Colors.white,
                                  label: Text(
                                    cartCount > 99 ? '99+' : '$cartCount',
                                  ),
                                  child: Icon(
                                    index == 0
                                        ? Icons.home_outlined
                                        : Icons.shopping_bag_outlined,
                                    size: 25,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
