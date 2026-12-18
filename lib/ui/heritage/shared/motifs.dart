import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'animations.dart';

/// CustomPainter ornamen Melayu khas Kepulauan Riau: Pucuk Rebung.
class PucukRebungPainter extends CustomPainter {
  final Color color;
  final Color innerColor;
  final bool flip;
  final double triangleWidth;

  const PucukRebungPainter({
    this.color = AppColors.antiqueGold,
    this.innerColor = AppColors.darkGreen,
    this.flip = false,
    this.triangleWidth = 24,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Paint innerPaint = Paint()
      ..color = innerColor
      ..style = PaintingStyle.fill;

    final int count = (size.width / triangleWidth).ceil();
    final double step = size.width / count;

    for (int i = 0; i < count; i++) {
      final double sx = i * step;
      final double mx = sx + step / 2;
      final double ex = sx + step;

      final Path outer = Path();
      final Path inner = Path();
      if (!flip) {
        outer
          ..moveTo(sx + 1, size.height)
          ..lineTo(mx, 0)
          ..lineTo(ex - 1, size.height)
          ..close();
        inner
          ..moveTo(sx + step * 0.25, size.height)
          ..lineTo(mx, size.height * 0.42)
          ..lineTo(ex - step * 0.25, size.height)
          ..close();
      } else {
        outer
          ..moveTo(sx + 1, 0)
          ..lineTo(mx, size.height)
          ..lineTo(ex - 1, 0)
          ..close();
        inner
          ..moveTo(sx + step * 0.25, 0)
          ..lineTo(mx, size.height * 0.58)
          ..lineTo(ex - step * 0.25, 0)
          ..close();
      }
      canvas.drawPath(outer, outerPaint);
      canvas.drawPath(inner, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PucukRebungPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.innerColor != innerColor ||
        oldDelegate.flip != flip ||
        oldDelegate.triangleWidth != triangleWidth;
  }
}

class PucukRebungBorder extends StatelessWidget {
  final double height;
  final Color color;
  final Color innerColor;
  final bool flip;

  const PucukRebungBorder({
    super.key,
    this.height = 12,
    this.color = AppColors.antiqueGold,
    this.innerColor = AppColors.darkGreen,
    this.flip = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: PucukRebungPainter(
          color: color,
          innerColor: innerColor,
          flip: flip,
          triangleWidth: height * 1.9,
        ),
      ),
    );
  }
}

/// CustomPainter pola tenun Songket diagonal halus untuk latar kartu atau header.
class SongketPatternPainter extends CustomPainter {
  final Color color;
  final double step;

  const SongketPatternPainter({
    required this.color,
    this.step = 34,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final Paint fill = Paint()
      ..color = alphaColor(color, 0.4)
      ..style = PaintingStyle.fill;

    for (double y = -step; y <= size.height + step; y += step) {
      for (double x = -step; x <= size.width + step; x += step) {
        final double r = step * 0.42;
        final Path diamond = Path()
          ..moveTo(x, y - r)
          ..lineTo(x + r, y)
          ..lineTo(x, y + r)
          ..lineTo(x - r, y)
          ..close();
        canvas.drawPath(diamond, stroke);

        final double r2 = step * 0.12;
        final Path dot = Path()
          ..moveTo(x, y - r2)
          ..lineTo(x + r2, y)
          ..lineTo(x, y + r2)
          ..lineTo(x - r2, y)
          ..close();
        canvas.drawPath(dot, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SongketPatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.step != step;
  }
}

class SongketBackground extends StatelessWidget {
  final Widget child;
  final Color patternColor;
  final double step;

  const SongketBackground({
    super.key,
    required this.child,
    this.patternColor = const Color(0x18C59A3D),
    this.step = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: SongketPatternPainter(color: patternColor, step: step),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Garis pemisah berornamen belah ketupat Melayu warna Antique Gold.
class MalayArchDivider extends StatelessWidget {
  final Color color;
  final double verticalPadding;

  const MalayArchDivider({
    super.key,
    this.color = AppColors.antiqueGold,
    this.verticalPadding = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.scale(scaleX: v, child: child),
        ),
        child: Row(
        children: [
          Expanded(child: Container(height: 1, color: alphaColor(color, 0.5))),
          const SizedBox(width: 8),
          Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                border: Border.all(color: color, width: 1.4),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: alphaColor(color, 0.5))),
        ],
      ),
      ),
    );
  }
}

/// Emblem monogram PinangMate bernuansa modern heritage.
class PinangMateCrest extends StatelessWidget {
  final double size;

  /// Bila true, bingkai belah ketupat berputar pelan.
  final bool animated;

  const PinangMateCrest({super.key, this.size = 76, this.animated = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emerald, AppColors.darkGreen],
        ),
        border: Border.all(color: AppColors.antiqueGold, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: alphaColor(AppColors.deepNight, 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (animated)
              SpinForever(
                initialTurns: 0.125,
                child: Container(
                  width: size * 0.56,
                  height: size * 0.56,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.lightGold, width: 1.4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              )
            else
              Transform.rotate(
                angle: 0.785398,
                child: Container(
                  width: size * 0.56,
                  height: size * 0.56,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.lightGold, width: 1.4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            Icon(
              Icons.mosque_outlined,
              color: AppColors.paleGold,
              size: size * 0.42,
            ),
          ],
        ),
      ),
    );
  }
}
