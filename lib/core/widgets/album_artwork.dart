import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AlbumArtwork extends StatelessWidget {
  const AlbumArtwork({super.key, this.coverUrl, this.size = 150});

  final String? coverUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = coverUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        height: size,
        child: url == null || url.isEmpty
            ? _placeholder()
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => _placeholder(),
                errorWidget: (_, _, _) => _placeholder(),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return ColoredBox(
      color: AppColors.lightBorder,
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.85),
          painter: _VinylPainter(),
        ),
      ),
    );
  }
}

class _VinylPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(center, radius, Paint()..color = AppColors.espresso);

    final groovePaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var i = 0; i < 12; i++) {
      canvas.drawCircle(center, radius * (0.95 - i * 0.045), groovePaint);
    }

    canvas.drawCircle(
      center,
      radius * 0.30,
      Paint()..color = AppColors.burgundy,
    );

    canvas.drawCircle(center, radius * 0.20, groovePaint);

    canvas.drawCircle(center, radius * 0.045, Paint()..color = AppColors.cream);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
