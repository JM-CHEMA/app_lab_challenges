import 'package:flutter/material.dart';

class EditorialImage extends StatelessWidget {
  const EditorialImage({super.key, required this.editorial});
  final bool editorial;

  @override
  Widget build(BuildContext context) {
    final path =
        'assets/images/market-lab-${editorial ? 'editorial' : 'campaign'}.jpg';
    return Image.asset(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) {
        debugPrint('Market Lab: $path: $error');
        return const ColoredBox(color: Color(0xFF163D32));
      },
    );
  }
}
