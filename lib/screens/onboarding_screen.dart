import 'package:flutter/material.dart';

import '../widgets/brand.dart';
import '../widgets/editorial_image.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});
  final VoidCallback onFinish;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int page = 0;
  final titles = [
    'Descubre algo nuevo',
    'Encuentra tu estilo',
    'Todo en un solo lugar',
  ];
  final descriptions = [
    'Una selección que reúne diseño, tecnología y estilo para tu día a día.',
    'Piezas con carácter elegidas para expresar lo que te hace diferente.',
    'Explora, elige y crea tu propia colección sin complicaciones.',
  ];
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(26),
                  ),
                  child: SizedBox(
                    height: box.maxHeight * .57,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        EditorialImage(editorial: page == 1),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.center,
                              colors: [Colors.black54, Colors.transparent],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 20,
                          left: 20,
                          right: 20,
                          child: Row(
                            children: [
                              const Brand(color: Colors.white),
                              const Spacer(),
                              TextButton(
                                onPressed: widget.onFinish,
                                child: const Text(
                                  'Omitir',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          right: 20,
                          child: Text(
                            '0${page + 1} / 03',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (int i = 0; i < 3; i++)
                            Container(
                              width: i == page ? 32 : 16,
                              height: 3,
                              margin: const EdgeInsets.only(right: 5),
                              color: i == page
                                  ? t.colorScheme.primary
                                  : t.colorScheme.outlineVariant,
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'CURADURÍA MARKET LAB',
                        style: TextStyle(
                          color: t.colorScheme.primary,
                          fontSize: 10,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(titles[page], style: t.textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      Text(descriptions[page], style: t.textTheme.bodyMedium),
                      const SizedBox(height: 24),
                      const Divider(),
                      Row(
                        children: [
                          Text(
                            page == 2 ? 'Comenzar' : 'Siguiente',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          IconButton.filled(
                            onPressed: page == 2
                                ? widget.onFinish
                                : () => setState(() => page++),
                            icon: const Icon(Icons.chevron_right),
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
    );
  }
}
