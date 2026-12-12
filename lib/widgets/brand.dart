import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.color, this.size = 30});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _Mark(color));
}

class _Mark extends CustomPainter {
  _Mark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 38, size.height / 38);

    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      Path()
        ..moveTo(21, 5)
        ..lineTo(19, 3.5)
        ..lineTo(4, 12)
        ..lineTo(4, 27)
        ..lineTo(19, 35)
        ..lineTo(34, 27)
        ..lineTo(34, 13),
      p,
    );

    canvas.drawPath(
      Path()
        ..moveTo(8, 14)
        ..lineTo(12, 14)
        ..lineTo(16, 24)
        ..lineTo(25, 24)
        ..lineTo(28, 17)
        ..lineTo(13.5, 17),
      p,
    );

    final solid = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(17, 28), 1.8, solid);
    canvas.drawCircle(const Offset(25, 28), 1.8, solid);

    final accent = Paint()
      ..color = const Color(0xFF65C466)
      ..style = PaintingStyle.fill;

    canvas.drawPath(
      Path()
        ..moveTo(23, 5)
        ..lineTo(32, 0.5)
        ..lineTo(32, 4.5)
        ..lineTo(23, 9)
        ..close(),
      accent,
    );

    canvas.drawPath(
      Path()
        ..moveTo(23, 11)
        ..lineTo(35, 5)
        ..lineTo(35, 9)
        ..lineTo(23, 15)
        ..close(),
      accent,
    );
  }

  @override
  bool shouldRepaint(covariant _Mark oldDelegate) => oldDelegate.color != color;
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(color: c),
        const SizedBox(width: 8),
        Text(
          'Market Lab',
          style: TextStyle(
            color: c,
            fontSize: 19,
            fontWeight: FontWeight.w600,
            letterSpacing: -.6,
          ),
        ),
      ],
    );
  }
}
