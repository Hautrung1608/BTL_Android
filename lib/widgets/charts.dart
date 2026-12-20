import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Biểu đồ tròn dạng vành khuyên, vẽ bằng CustomPainter.
class DonutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;
  final Widget? center;

  const DonutChart({
    super.key,
    required this.values,
    required this.colors,
    this.size = 200,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(
          values,
          colors,
          Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: SizedBox(width: size * 0.6, child: center),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color emptyColor;

  _DonutPainter(this.values, this.colors, this.emptyColor);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.16;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = emptyColor);
      return;
    }

    final gap = values.length > 1 ? 0.025 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      final drawSweep = sweep - gap;
      if (drawSweep > 0) {
        paint.color = colors[i % colors.length];
        canvas.drawArc(rect, start + gap / 2, drawSweep, false, paint);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.values != values || old.colors != colors || old.emptyColor != emptyColor;
}

/// Biểu đồ cột theo ngày trong tháng.
class DailyBarChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;

  const DailyBarChart({
    super.key,
    required this.values,
    required this.color,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold(0.0, math.max);
    final labelStyle = Theme.of(context).textTheme.bodySmall;
    final n = values.length;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: Tooltip(
                    message: 'Ngày ${i + 1}: ${Fmt.money(values[i])}',
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      height: maxValue == 0
                          ? 0
                          : math.max(values[i] / maxValue * height,
                              values[i] > 0 ? 3 : 0),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(3)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('1', style: labelStyle),
            Text('${(n / 2).round()}', style: labelStyle),
            Text('$n', style: labelStyle),
          ],
        ),
      ],
    );
  }
}
