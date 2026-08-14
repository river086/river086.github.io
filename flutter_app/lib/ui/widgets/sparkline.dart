import 'package:flutter/material.dart';

// Lightweight line+area chart via CustomPainter -- no charting package
// dependency. Empty/single-point series render a flat baseline so the
// widget never disappears (consistent layout slot).
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.data, this.height = 80});

  final List<double> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(data, Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.data, this.color);

  final List<double> data;
  final Color color;
  static const _padding = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final points = _points(size);
    if (points.isEmpty) return;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(size.width - _padding, size.height - _padding)
      ..lineTo(_padding, size.height - _padding)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(linePath, linePaint);
  }

  List<Offset> _points(Size size) {
    if (data.isEmpty) return const [];
    if (data.length == 1) {
      final y = size.height / 2;
      return [Offset(_padding, y), Offset(size.width - _padding, y)];
    }
    final min = data.reduce((a, b) => a < b ? a : b);
    final max = data.reduce((a, b) => a > b ? a : b);
    final range = (max - min) == 0 ? 1 : (max - min);
    final innerW = size.width - _padding * 2;
    final innerH = size.height - _padding * 2;
    return [
      for (var i = 0; i < data.length; i++)
        Offset(
          _padding + (i / (data.length - 1)) * innerW,
          _padding + innerH - ((data[i] - min) / range) * innerH,
        ),
    ];
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.color != color;
}
