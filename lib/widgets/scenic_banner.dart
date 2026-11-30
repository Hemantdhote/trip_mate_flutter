import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ScenicBanner extends StatelessWidget {
  final String imageUrl;
  final String themeStyle;
  final double? width;
  final double? height;
  final double borderRadius;
  final Widget? child;

  const ScenicBanner({
    super.key,
    this.imageUrl = '',
    this.themeStyle = 'ocean',
    this.width,
    this.height,
    this.borderRadius = 20,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: AppColors.softSurface,
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryAction,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return CustomPaint(
                    painter: _ScenicPainter(style: themeStyle),
                  );
                },
              )
            else
              CustomPaint(
                painter: _ScenicPainter(style: themeStyle),
              ),
            ?child,
          ],
        ),
      ),
    );
  }
}

class _ScenicPainter extends CustomPainter {
  final String style;

  _ScenicPainter({required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    if (style == 'mountain') {
      _drawMountainScene(canvas, size);
    } else {
      _drawOceanScene(canvas, size);
    }
  }

  void _drawOceanScene(Canvas canvas, Size size) {
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.oceanLight, AppColors.oceanDark],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    final sunPaint = Paint()..color = AppColors.sunYellow;
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.28),
      size.shortestSide * 0.14,
      sunPaint,
    );

    final backWave = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.46,
        size.width * 0.60,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.73,
        size.width,
        size.height * 0.54,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backWave, Paint()..color = const Color(0xFF1E88E5));

    final frontWave = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.66,
        size.width * 0.65,
        size.height * 0.79,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.86,
        size.width,
        size.height * 0.72,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = const Color(0xFF1565C0));
  }

  void _drawMountainScene(Canvas canvas, Size size) {
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.peachSky, AppColors.cardSurface],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    final sunPaint = Paint()..color = AppColors.sunYellow;
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.30),
      size.shortestSide * 0.14,
      sunPaint,
    );

    final leftPeak = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.58)
      ..lineTo(size.width * 0.28, size.height * 0.34)
      ..lineTo(size.width * 0.68, size.height)
      ..close();
    canvas.drawPath(leftPeak, Paint()..color = AppColors.mountainLight);

    final rightPeak = Path()
      ..moveTo(size.width * 0.30, size.height)
      ..lineTo(size.width * 0.72, size.height * 0.40)
      ..lineTo(size.width, size.height * 0.66)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(rightPeak, Paint()..color = AppColors.mountainDark);
  }

  @override
  bool shouldRepaint(covariant _ScenicPainter oldDelegate) {
    return oldDelegate.style != style;
  }
}
