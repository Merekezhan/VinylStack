import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../collection/collection_status.dart';

class CollectionChart extends StatelessWidget {
  const CollectionChart({super.key, required this.counts});

  final Map<CollectionStatus, int> counts;

  static const colors = {
    CollectionStatus.inRotation: AppColors.burgundy,
    CollectionStatus.wishlist: AppColors.gold,
    CollectionStatus.unopened: AppColors.success,
    CollectionStatus.archived: AppColors.mutedBrown,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final total = counts.values.fold<int>(0, (sum, value) => sum + value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Collection Breakdown', style: theme.textTheme.titleLarge),

            const SizedBox(height: 24),

            Center(
              child: SizedBox.square(
                dimension: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ChartPainter(
                          counts: counts,
                          colors: colors,
                          emptyColor: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$total', style: theme.textTheme.displaySmall),
                        Text('Records', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            ...CollectionStatus.values.map((status) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[status],
                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(child: Text(status.label)),

                    Text(
                      '${counts[status] ?? 0}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.counts,
    required this.colors,
    required this.emptyColor,
  });

  final Map<CollectionStatus, int> counts;
  final Map<CollectionStatus, Color> colors;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = counts.values.fold<int>(0, (sum, value) => sum + value);

    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 14;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24;

    if (total == 0) {
      paint.color = emptyColor;

      canvas.drawCircle(center, radius, paint);

      return;
    }

    var startAngle = -pi / 2;

    for (final status in CollectionStatus.values) {
      final count = counts[status] ?? 0;

      if (count == 0) continue;

      final sweep = 2 * pi * count / total;

      paint.color = colors[status] ?? emptyColor;

      canvas.drawArc(rect, startAngle, sweep, false, paint);

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.counts != counts || oldDelegate.emptyColor != emptyColor;
  }
}
