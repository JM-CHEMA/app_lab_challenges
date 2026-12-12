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
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(6, 8.5)
        ..lineTo(19, 3)
        ..lineTo(32, 8.5)
        ..lineTo(32, 28.5)
        ..lineTo(19, 35)
        ..lineTo(6, 28.5)
        ..close(),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(10, 11)
        ..lineTo(19, 26)
        ..lineTo(28, 11)
        ..moveTo(19, 26)
        ..lineTo(19, 8),
      p,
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
