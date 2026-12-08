import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class VinylDisc extends StatelessWidget {
  const VinylDisc({super.key, this.size = 260});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _DiscPainter()),
    );
  }
}

class _DiscPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius * 0.98,
      Paint()..color = AppColors.espresso,
    );

    final groovePaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(center, radius * (0.94 - i * 0.023), groovePaint);
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.82),
      -1.2,
      0.65,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.12,
    );

    canvas.drawCircle(
      center,
      radius * 0.34,
      Paint()..color = AppColors.burgundy,
    );

    canvas.drawCircle(center, radius * 0.28, groovePaint);

    canvas.drawCircle(center, radius * 0.045, Paint()..color = AppColors.cream);

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'VinylStack',
        style: TextStyle(
          fontFamily: 'PlayfairDisplay',
          fontSize: radius * 0.11,
          color: AppColors.ivory,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - radius * 0.19),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
