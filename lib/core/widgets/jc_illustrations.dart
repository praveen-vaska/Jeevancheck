import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/animation_config.dart';
import '../theme/app_colors.dart';

enum JCIllustrationType {
  brandLogo,
  onboardingScan,
  onboardingHealth,
  onboardingRights,
  scannerHero,
  nyayaGuide,
  voiceAssistant,
  emptyState,
}

class JCIllustration extends StatelessWidget {
  const JCIllustration({
    super.key,
    required this.type,
    this.size = 180,
    this.animate = false,
  });

  final JCIllustrationType type;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final widgetTree = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IllustrationPainter(type: type, colors: colors),
        child: Center(child: _buildCenterBadge(colors)),
      ),
    );

    if (animate) {
      return JCFloatingBob(child: widgetTree);
    }
    return widgetTree;
  }

  Widget _buildCenterBadge(JCColorTokens colors) {
    if (type == JCIllustrationType.brandLogo) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            LucideIcons.shieldCheck,
            size: size * 0.46,
            color: Colors.white,
          ),
          Positioned(
            right: size * 0.16,
            bottom: size * 0.16,
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: BoxDecoration(
                color: colors.accentTeal,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(
                LucideIcons.sparkles,
                size: size * 0.12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    final badgeSize = size * 0.44;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(badgeSize * 0.34),
            border: Border.all(
              color: colors.brand.withValues(alpha: 0.18),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.brand.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(_centerIcon(type), size: size * 0.22, color: colors.brand),
        ),
        Positioned(
          top: -size * 0.06,
          right: -size * 0.08,
          child: Container(
            padding: EdgeInsets.all(size * 0.045),
            decoration: BoxDecoration(
              color: _accentColor(colors),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _accentColor(colors).withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              _secondaryIcon(type),
              size: size * 0.11,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Color _accentColor(JCColorTokens colors) {
    return switch (type) {
      JCIllustrationType.onboardingHealth => colors.safe,
      JCIllustrationType.onboardingRights => colors.caution,
      JCIllustrationType.voiceAssistant => colors.brandSecondary,
      _ => colors.brand,
    };
  }

  IconData _secondaryIcon(JCIllustrationType type) {
    return switch (type) {
      JCIllustrationType.onboardingScan => LucideIcons.utensils,
      JCIllustrationType.onboardingHealth => LucideIcons.shieldCheck,
      JCIllustrationType.onboardingRights => LucideIcons.fileCheck2,
      JCIllustrationType.scannerHero => LucideIcons.volume2,
      JCIllustrationType.nyayaGuide => LucideIcons.shieldCheck,
      JCIllustrationType.voiceAssistant => LucideIcons.volume2,
      _ => LucideIcons.sparkles,
    };
  }

  IconData _centerIcon(JCIllustrationType type) {
    return switch (type) {
      JCIllustrationType.brandLogo => LucideIcons.shieldCheck,
      JCIllustrationType.onboardingScan => LucideIcons.scanBarcode,
      JCIllustrationType.onboardingHealth => LucideIcons.heartPulse,
      JCIllustrationType.onboardingRights => LucideIcons.scale,
      JCIllustrationType.scannerHero => LucideIcons.scanLine,
      JCIllustrationType.nyayaGuide => LucideIcons.scale,
      JCIllustrationType.voiceAssistant => LucideIcons.mic,
      JCIllustrationType.emptyState => LucideIcons.packageSearch,
    };
  }
}

class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter({required this.type, required this.colors});

  final JCIllustrationType type;
  final JCColorTokens colors;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(size.width, size.height) / 2;

    if (type == JCIllustrationType.brandLogo) {
      final bg = Paint()
        ..shader = LinearGradient(
          colors: [colors.brandDeep, colors.brand, colors.accentTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(size.width * 0.28),
        ),
        bg,
      );
      final shine = Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx - r * 0.35, cy - r * 0.35), r * 0.45, shine);
      return;
    }

    // Soft ambient backdrop halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          colors.brandMint.withValues(alpha: 0.65),
          colors.brandSoft.withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, haloPaint);

    // Outer dashed-look orbital ring
    final ringPaint = Paint()
      ..color = colors.brand.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(cx, cy), r * 0.78, ringPaint);
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.58,
      Paint()
        ..color = colors.accentTeal.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Decorative orbiting status pills/dots
    final dotColors = [
      colors.safe,
      colors.caution,
      colors.info,
      colors.accentTeal,
    ];
    for (int i = 0; i < 4; i++) {
      final angle = (math.pi / 4) + (i * math.pi / 2);
      final px = cx + math.cos(angle) * r * 0.78;
      final py = cy + math.sin(angle) * r * 0.78;
      canvas.drawCircle(
        Offset(px, py),
        r * 0.085,
        Paint()..color = dotColors[i].withValues(alpha: 0.85),
      );
      canvas.drawCircle(
        Offset(px, py),
        r * 0.04,
        Paint()..color = Colors.white,
      );
    }

    // Scanner laser accent for scan illustrations
    if (type == JCIllustrationType.scannerHero ||
        type == JCIllustrationType.onboardingScan) {
      final beam = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            colors.accentTeal.withValues(alpha: 0.85),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(cx - r * 0.6, cy - 2, r * 1.2, 4))
        ..strokeWidth = 3;
      canvas.drawLine(
        Offset(cx - r * 0.55, cy + r * 0.34),
        Offset(cx + r * 0.55, cy + r * 0.34),
        beam,
      );
    }
  }

  @override
  bool shouldRepaint(_IllustrationPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.colors != colors;
}
