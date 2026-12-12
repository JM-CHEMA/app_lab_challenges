import 'package:flutter/material.dart';

import '../widgets/brand.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF163D32),
    body: Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final s in [230.0, 290.0])
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .045)),
              ),
            ),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandMark(color: Colors.white, size: 76),
              SizedBox(height: 18),
              Text(
                'Market Lab',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.8,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
