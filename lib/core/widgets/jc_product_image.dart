import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../shared/models/product_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Rich, tactile shaded vector product packaging visual with Hero support.
class JCProductImage extends StatelessWidget {
  const JCProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.borderRadius = AppRadius.lg,
    this.heroTag,
    this.aspectRatio = 1.0,
    this.showCategoryTag = true,
  });

  final Product product;
  final double? width;
  final double? height;
  final double borderRadius;
  final Object? heroTag;
  final double aspectRatio;
  final bool showCategoryTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final accent = Color(product.accentHex);

    final art = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0.05),
            colors.brandSoft.withValues(alpha: 0.55),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _ProductArtworkPainter(
                shape: product.visualShape,
                accentColor: accent,
                surfaceColor: colors.surface,
              ),
            ),
            if (showCategoryTag)
              Positioned(
                left: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    product.category.label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final sized = (width == null && height == null)
        ? AspectRatio(aspectRatio: aspectRatio, child: art)
        : art;

    if (heroTag != null) {
      return Hero(tag: heroTag!, child: sized);
    }
    return sized;
  }
}

class _ProductArtworkPainter extends CustomPainter {
  _ProductArtworkPainter({
    required this.shape,
    required this.accentColor,
    required this.surfaceColor,
  });

  final ProductVisualShape shape;
  final Color accentColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2 + 5;

    // Grounded contact shadow beneath the product silhouette
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + h * 0.29),
        width: w * 0.44,
        height: h * 0.08,
      ),
      Paint()..color = accentColor.withValues(alpha: 0.16),
    );

    final shadedBody = Paint()
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.85),
          accentColor,
          Color.lerp(accentColor, Colors.black, 0.24)!,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final lightPaint = Paint()
      ..color = surfaceColor
      ..style = PaintingStyle.fill;
    final glossPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    switch (shape) {
      case ProductVisualShape.chocolateBar:
      case ProductVisualShape.biscuitPack:
      case ProductVisualShape.chipsBag:
      case ProductVisualShape.trailMixPouch:
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.56,
            height: h * 0.50,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(rect, shadedBody);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - w * 0.24, cy - h * 0.21, w * 0.14, h * 0.42),
            const Radius.circular(6),
          ),
          glossPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: w * 0.44,
              height: h * 0.22,
            ),
            const Radius.circular(6),
          ),
          lightPaint,
        );
        break;
      case ProductVisualShape.noodleBowl:
        final bowl = Rect.fromCenter(
          center: Offset(cx, cy + 4),
          width: w * 0.58,
          height: h * 0.40,
        );
        canvas.drawArc(bowl, 0, math.pi, true, shadedBody);
        canvas.drawLine(
          Offset(cx - w * 0.26, cy + 4),
          Offset(cx + w * 0.26, cy + 4),
          strokePaint,
        );
        final steamPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.55)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        for (final dx in [-0.1, 0.0, 0.1]) {
          canvas.drawLine(
            Offset(cx + w * dx, cy - 2),
            Offset(cx + w * dx, cy - h * 0.14),
            steamPaint,
          );
        }
        break;
      case ProductVisualShape.juiceCarton:
      case ProductVisualShape.cerealBox:
        final box = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + 2),
            width: w * 0.44,
            height: h * 0.56,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(box, shadedBody);
        canvas.drawCircle(Offset(cx, cy), w * 0.13, lightPaint);
        canvas.drawCircle(
          Offset(cx, cy),
          w * 0.06,
          Paint()..color = accentColor.withValues(alpha: 0.5),
        );
        break;
      case ProductVisualShape.rehydrationBottle:
      case ProductVisualShape.dairyBottle:
      case ProductVisualShape.syrupBottle:
      case ProductVisualShape.antacidBottle:
      case ProductVisualShape.shampooBottle:
        final cap = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy - h * 0.24),
            width: w * 0.18,
            height: h * 0.09,
          ),
          const Radius.circular(4),
        );
        final bottle = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.05),
            width: w * 0.36,
            height: h * 0.48,
          ),
          const Radius.circular(12),
        );
        canvas.drawRRect(cap, shadedBody);
        canvas.drawRRect(bottle, shadedBody);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - w * 0.14, cy - h * 0.15, w * 0.07, h * 0.36),
            const Radius.circular(4),
          ),
          glossPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, cy + h * 0.06),
              width: w * 0.28,
              height: h * 0.22,
            ),
            const Radius.circular(5),
          ),
          lightPaint,
        );
        break;
      case ProductVisualShape.sodaCan:
      case ProductVisualShape.energyCan:
      case ProductVisualShape.powderCanister:
        final can = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.34,
            height: h * 0.54,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(can, shadedBody);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - w * 0.12, cy - h * 0.22, w * 0.06, h * 0.44),
            const Radius.circular(4),
          ),
          glossPaint,
        );
        canvas.drawLine(
          Offset(cx - w * 0.12, cy - h * 0.14),
          Offset(cx + w * 0.12, cy - h * 0.14),
          Paint()
            ..color = surfaceColor
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
        break;
      case ProductVisualShape.blisterPack:
        final card = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.52,
            height: h * 0.44,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(card, lightPaint);
        canvas.drawRRect(card, strokePaint);
        for (final dx in [-0.12, 0.0, 0.12]) {
          for (final dy in [-0.08, 0.08]) {
            canvas.drawCircle(
              Offset(cx + w * dx, cy + h * dy),
              w * 0.05,
              shadedBody,
            );
          }
        }
        break;
      case ProductVisualShape.gummyJar:
      case ProductVisualShape.moisturizerJar:
        final lid = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy - h * 0.16),
            width: w * 0.44,
            height: h * 0.11,
          ),
          const Radius.circular(5),
        );
        final jar = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.05),
            width: w * 0.48,
            height: h * 0.34,
          ),
          const Radius.circular(12),
        );
        canvas.drawRRect(jar, shadedBody);
        canvas.drawRRect(lid, lightPaint);
        canvas.drawRRect(lid, strokePaint);
        break;
      case ProductVisualShape.sunscreenTube:
      case ProductVisualShape.faceWashTube:
        final tube = Path()
          ..moveTo(cx - w * 0.22, cy - h * 0.24)
          ..lineTo(cx + w * 0.22, cy - h * 0.24)
          ..lineTo(cx + w * 0.14, cy + h * 0.18)
          ..lineTo(cx - w * 0.14, cy + h * 0.18)
          ..close();
        canvas.drawPath(tube, shadedBody);
        final tubeCap = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.23),
            width: w * 0.18,
            height: h * 0.09,
          ),
          const Radius.circular(4),
        );
        canvas.drawRRect(tubeCap, lightPaint);
        canvas.drawRRect(tubeCap, strokePaint);
        break;
    }
  }

  @override
  bool shouldRepaint(_ProductArtworkPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.surfaceColor != surfaceColor;
}
