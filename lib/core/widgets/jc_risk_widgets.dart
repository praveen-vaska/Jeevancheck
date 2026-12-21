import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/jc_domain_l10n.dart';
import '../../app/localization/l10n_ext.dart';
import '../../shared/models/analysis_models.dart';
import '../animations/animation_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

extension SafetyLevelVisuals on SafetyLevel {
  Color foreground(JCColorTokens colors) {
    return switch (this) {
      SafetyLevel.safe => colors.safe,
      SafetyLevel.caution => colors.caution,
      SafetyLevel.highConcern => colors.highConcern,
      SafetyLevel.critical => colors.critical,
      SafetyLevel.incomplete => colors.info,
    };
  }

  Color background(JCColorTokens colors) {
    return switch (this) {
      SafetyLevel.safe => colors.safeContainer,
      SafetyLevel.caution => colors.cautionContainer,
      SafetyLevel.highConcern => colors.highConcernContainer,
      SafetyLevel.critical => colors.criticalContainer,
      SafetyLevel.incomplete => colors.infoContainer,
    };
  }

  IconData get icon {
    return switch (this) {
      SafetyLevel.safe => LucideIcons.shieldCheck,
      SafetyLevel.caution => LucideIcons.triangleAlert,
      SafetyLevel.highConcern => LucideIcons.circleAlert,
      SafetyLevel.critical => LucideIcons.octagonAlert,
      SafetyLevel.incomplete => LucideIcons.circleHelp,
    };
  }

  String get simpleWord {
    return switch (this) {
      SafetyLevel.safe => 'Low Risk',
      SafetyLevel.caution => 'Moderate',
      SafetyLevel.highConcern => 'Be Careful',
      SafetyLevel.critical => 'Alert',
      SafetyLevel.incomplete => 'Incomplete',
    };
  }
}

/// Accessible status pill pairing icon and clear text.
class JCRiskBadge extends StatelessWidget {
  const JCRiskBadge({
    super.key,
    required this.level,
    this.customLabel,
    this.compact = false,
  });

  final SafetyLevel level;
  final String? customLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final fg = level.foreground(colors);
    final bg = level.background(colors);
    final label = customLabel ?? JCDomainL10n.safetyShort(context, level);

    return Semantics(
      label: 'Safety status: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.sm : AppSpacing.md,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: fg.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(level.icon, size: compact ? 13 : 15, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class JCRiskScoreCard extends StatelessWidget {
  const JCRiskScoreCard({
    super.key,
    required this.score,
    required this.level,
    required this.headline,
    required this.summary,
    this.subtitle = 'Demo Clarity Index',
    this.reduceMotion = false,
  });

  final int score;
  final SafetyLevel level;
  final String headline;
  final String summary;
  final String subtitle;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final ringColor = level == SafetyLevel.safe
        ? const Color(0xFF149E7D)
        : level.foreground(colors);
    final ringBg = level.background(colors);
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: reduceMotion,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: JCGradients.statusWash(ringColor, ringBg, colors, isDark),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ringColor.withValues(alpha: 0.24)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: ringColor.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 460;
          final gauge = TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: reduced ? score / 100 : 0,
              end: (score.clamp(0, 100)) / 100,
            ),
            duration: reduced ? Duration.zero : AnimationConfig.hero,
            curve: AnimationConfig.standardCurve,
            builder: (context, value, _) {
              return SizedBox(
                width: 224,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _SegmentedGaugePainter(
                          progress: value,
                          trackColor: isDark
                              ? colors.subtleSurface
                              : const Color(0xFFEBE4D6),
                          progressColor: ringColor,
                          knobFillColor: colors.surface,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 38,
                      child: Container(
                        width: 124,
                        height: 124,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? colors.elevatedSurface : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(value * 100).round()}',
                                style: textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.primaryText,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.of100Label,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.secondaryText,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: JCGradients.iconSphere(
                            ringColor,
                            Color.lerp(ringColor, Colors.black, 0.16)!,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 3),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: ringColor.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                        ),
                        child: Icon(level.icon, size: 17, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          );

          final info = Column(
            crossAxisAlignment: isNarrow
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              JCRiskBadge(level: level),
              const SizedBox(height: AppSpacing.sm),
              Text(
                headline,
                textAlign: isNarrow ? TextAlign.center : TextAlign.start,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                summary,
                textAlign: isNarrow ? TextAlign.center : TextAlign.start,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
            ],
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(child: gauge),
                const SizedBox(height: AppSpacing.sm),
                info,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              gauge,
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentedGaugePainter extends CustomPainter {
  const _SegmentedGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.knobFillColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color knobFillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 100);
    const radius = 84.0;
    const strokeWidth = 15.0;
    const startAngle = 5 * math.pi / 6; // 150 deg (bottom-left)
    const sweepTotal = 4 * math.pi / 3; // 240 deg arc to bottom-right
    const segmentCount = 5;
    const gapAngle = 0.095;
    const segAngle =
        (sweepTotal - (segmentCount - 1) * gapAngle) / segmentCount;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final startCol = Color.lerp(progressColor, const Color(0xFF2DD4BF), 0.35)!;
    final endCol = Color.lerp(progressColor, Colors.black, 0.10)!;
    final activePaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: 2 * math.pi,
        colors: [startCol, progressColor, endCol, startCol],
        transform: const GradientRotation(startAngle - 0.15),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final clamped = progress.clamp(0.0, 1.0);
    final activeSweepEnd = startAngle + sweepTotal * clamped;

    for (int i = 0; i < segmentCount; i++) {
      final segStart = startAngle + i * (segAngle + gapAngle);
      final segEnd = segStart + segAngle;
      canvas.drawArc(rect, segStart, segAngle, false, trackPaint);

      if (activeSweepEnd > segStart + 0.01) {
        final filledSweep = math.min(segEnd, activeSweepEnd) - segStart;
        if (filledSweep > 0.01) {
          canvas.drawArc(rect, segStart, filledSweep, false, activePaint);
        }
      }
    }

    // Active dot indicator smoothly riding the horseshoe circumference.
    final knobX = center.dx + radius * math.cos(activeSweepEnd);
    final knobY = center.dy + radius * math.sin(activeSweepEnd);
    final knobPos = Offset(knobX, knobY);

    canvas.drawCircle(
      knobPos,
      10.0,
      Paint()..color = progressColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(knobPos, 8.5, Paint()..color = knobFillColor);
    canvas.drawCircle(
      knobPos,
      8.5,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
  }

  @override
  bool shouldRepaint(_SegmentedGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.trackColor != trackColor;
}

class JCAnimatedProgress extends StatelessWidget {
  const JCAnimatedProgress({
    super.key,
    required this.value,
    required this.label,
    required this.valueLabel,
    this.color,
    this.reduceMotion = false,
  });

  final double value; // 0..1
  final String label;
  final String valueLabel;
  final Color? color;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final barColor = color ?? colors.brand;
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: reduceMotion,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 3,
              child: Text(
                valueLabel,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: barColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: reduced ? value.clamp(0.0, 1.0) : 0,
            end: value.clamp(0.0, 1.0),
          ),
          duration: reduced ? Duration.zero : AnimationConfig.medium,
          curve: AnimationConfig.standardCurve,
          builder: (context, progress, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor: colors.subtleSurface,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            );
          },
        ),
      ],
    );
  }
}
