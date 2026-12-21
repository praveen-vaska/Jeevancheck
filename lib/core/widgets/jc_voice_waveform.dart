import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../animations/animation_config.dart';
import '../theme/app_colors.dart';

class JCVoiceWaveform extends StatefulWidget {
  const JCVoiceWaveform({
    super.key,
    required this.isActive,
    this.barCount = 24,
    this.height = 56,
    this.reduceMotion = false,
  });

  final bool isActive;
  final int barCount;
  final double height;
  final bool reduceMotion;

  @override
  State<JCVoiceWaveform> createState() => _JCVoiceWaveformState();
}

class _JCVoiceWaveformState extends State<JCVoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(JCVoiceWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    );

    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (index) {
              final phase = (index / widget.barCount) * math.pi * 2;
              final amplitude = !widget.isActive
                  ? 0.2
                  : reduced
                      ? 0.55
                      : (0.25 +
                          0.75 *
                              ((math.sin(_controller.value * math.pi * 2 + phase) +
                                      1) /
                                  2));
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  width: 4,
                  height: math.max(8, widget.height * amplitude),
                  decoration: BoxDecoration(
                    color: widget.isActive
                        ? colors.brand
                        : colors.secondaryText.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
