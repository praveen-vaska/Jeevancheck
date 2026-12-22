import 'package:material_ui/material_ui.dart';

abstract final class AnimationConfig {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration hero = Duration(milliseconds: 560);
  static const Duration splash = Duration(milliseconds: 1400);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve springCurve = Curves.easeOutBack;
  static const Curve emphasizedCurve = Curves.easeInOutCubicEmphasized;

  static bool reduceMotion(
    BuildContext context, {
    bool settingReduced = false,
  }) {
    return settingReduced || MediaQuery.disableAnimationsOf(context);
  }

  static Duration effectiveDuration(
    BuildContext context,
    Duration duration, {
    bool settingReduced = false,
  }) {
    if (reduceMotion(context, settingReduced: settingReduced)) {
      return Duration.zero;
    }
    return duration;
  }
}

/// Smooth staggered entrance animation combining fade and subtle vertical glide
/// synced to one AnimationController with zero timer jitter.
class JCStaggeredEntrance extends StatefulWidget {
  const JCStaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 12,
    this.reduceMotion = false,
  });

  final Widget child;
  final int index;
  final double offsetY;
  final bool reduceMotion;

  @override
  State<JCStaggeredEntrance> createState() => _JCStaggeredEntranceState();
}

class _JCStaggeredEntranceState extends State<JCStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final step = widget.index.clamp(0, 8);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 260 + step * 35),
    );
    final intervalStart = (step * 0.08).clamp(0.0, 0.55);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(intervalStart, 1.0, curve: AnimationConfig.standardCurve),
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 280),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    );
    if (reduced) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    )) {
      return widget.child;
    }
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

/// Zero-conflict press feedback wrapper using passive Listener so scrollables
/// and InkWell ripples respond immediately without gesture-arena lag.
class JCPressableScale extends StatefulWidget {
  const JCPressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.985,
    this.reduceMotion = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final bool reduceMotion;

  @override
  State<JCPressableScale> createState() => _JCPressableScaleState();
}

class _JCPressableScaleState extends State<JCPressableScale> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    );
    final active = widget.onTap != null;
    final scale = (reduced || !active)
        ? 1.0
        : _pressed
        ? widget.scaleDown
        : _hovered
        ? 1.01
        : 1.0;

    return MouseRegion(
      cursor: active ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: active ? (_) => setState(() => _hovered = true) : null,
      onExit: active
          ? (_) => setState(() {
              _hovered = false;
              _pressed = false;
            })
          : null,
      child: Listener(
        onPointerDown: active ? (_) => _setPressed(true) : null,
        onPointerUp: active ? (_) => _setPressed(false) : null,
        onPointerCancel: active ? (_) => _setPressed(false) : null,
        child: AnimatedScale(
          scale: scale,
          duration: reduced
              ? Duration.zero
              : const Duration(milliseconds: 115),
          curve: AnimationConfig.standardCurve,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Subtle pulsing scale/glow indicator for scanning & AI processing icons.
class JCPulseGlow extends StatefulWidget {
  const JCPulseGlow({
    super.key,
    required this.child,
    required this.glowColor,
    this.reduceMotion = false,
  });

  final Widget child;
  final Color glowColor;
  final bool reduceMotion;

  @override
  State<JCPulseGlow> createState() => _JCPulseGlowState();
}

class _JCPulseGlowState extends State<JCPulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    )) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    )) {
      return widget.child;
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Container(
            padding: EdgeInsets.all(3.0 + t * 4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.glowColor.withValues(alpha: 0.10 + (1 - t) * 0.12),
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Subtle floating/breathing animation for illustrations, hero emblems, and orbs.
class JCFloatingBob extends StatefulWidget {
  const JCFloatingBob({
    super.key,
    required this.child,
    this.distance = 6,
    this.duration = const Duration(milliseconds: 2600),
    this.reduceMotion = false,
  });

  final Widget child;
  final double distance;
  final Duration duration;
  final bool reduceMotion;

  @override
  State<JCFloatingBob> createState() => _JCFloatingBobState();
}

class _JCFloatingBobState extends State<JCFloatingBob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    );
    if (reduced) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AnimationConfig.reduceMotion(
      context,
      settingReduced: widget.reduceMotion,
    )) {
      return widget.child;
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dy = ((_controller.value - 0.5) * 2) * widget.distance;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: widget.child,
      ),
    );
  }
}

/// Count-up animation for dashboard numbers.
class JCAnimatedCountUp extends StatelessWidget {
  const JCAnimatedCountUp({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
    this.reduceMotion = false,
  });

  final int value;
  final TextStyle? style;
  final String suffix;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    if (AnimationConfig.reduceMotion(context, settingReduced: reduceMotion)) {
      return Text('$value$suffix', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: AnimationConfig.hero,
      curve: AnimationConfig.standardCurve,
      builder: (context, val, _) {
        return Text('${val.round()}$suffix', style: style);
      },
    );
  }
}

/// Subtle diagonal specular sheen sweeping smoothly across highlighted cards
/// or CTAs without stressing frame budgets; disabled when reduceMotion is true.
class JCShimmerSheen extends StatefulWidget {
  const JCShimmerSheen({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 2800),
    this.sheenColor = Colors.white,
    this.enabled = true,
  });

  final Widget child;
  final Duration duration;
  final Color sheenColor;
  final bool enabled;

  @override
  State<JCShimmerSheen> createState() => _JCShimmerSheenState();
}

class _JCShimmerSheenState extends State<JCShimmerSheen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.enabled || AnimationConfig.reduceMotion(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AnimationConfig.reduceMotion(context)) {
      return widget.child;
    }
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final pos = (_controller.value * 2.6) - 1.3;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(pos - 0.5, -0.6),
                        end: Alignment(pos + 0.5, 0.6),
                        colors: [
                          Colors.transparent,
                          widget.sheenColor.withValues(alpha: 0.14),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Atmospheric multi-pastel aurora mesh backdrop for Onboarding, Auth, Splash,
/// and scrollable scaffolds so screens feel warm, luminous, and inviting.
class JCAmbientAuroraBackdrop extends StatefulWidget {
  const JCAmbientAuroraBackdrop({
    super.key,
    required this.child,
    this.primaryGlow = const Color(0xFF20B89E),
    this.secondaryGlow = const Color(0xFFF5A962),
    this.tertiaryGlow = const Color(0xFF6376E8),
    this.animate = true,
  });

  final Widget child;
  final Color primaryGlow;
  final Color secondaryGlow;
  final Color tertiaryGlow;
  final bool animate;

  @override
  State<JCAmbientAuroraBackdrop> createState() =>
      _JCAmbientAuroraBackdropState();
}

class _JCAmbientAuroraBackdropState extends State<JCAmbientAuroraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || AnimationConfig.reduceMotion(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduced = !widget.animate || AnimationConfig.reduceMotion(context);
    final a1 = isDark ? 0.22 : 0.16;
    final a2 = isDark ? 0.16 : 0.13;
    final a3 = isDark ? 0.14 : 0.10;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (reduced) ...[
          Positioned(
            top: -90,
            left: -60,
            child: _AuroraOrb(
              size: 270,
              color: widget.primaryGlow.withValues(alpha: a1),
            ),
          ),
          Positioned(
            top: 110,
            right: -80,
            child: _AuroraOrb(
              size: 240,
              color: widget.secondaryGlow.withValues(alpha: a2),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -40,
            child: _AuroraOrb(
              size: 250,
              color: widget.tertiaryGlow.withValues(alpha: a3),
            ),
          ),
        ] else
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final v = (_controller.value - 0.5) * 2;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: -90 + v * 16,
                      left: -60 - v * 12,
                      child: _AuroraOrb(
                        size: 270,
                        color: widget.primaryGlow.withValues(alpha: a1),
                      ),
                    ),
                    Positioned(
                      top: 110 - v * 14,
                      right: -80 + v * 10,
                      child: _AuroraOrb(
                        size: 240,
                        color: widget.secondaryGlow.withValues(alpha: a2),
                      ),
                    ),
                    Positioned(
                      bottom: -70 + v * 12,
                      left: -40 + v * 14,
                      child: _AuroraOrb(
                        size: 250,
                        color: widget.tertiaryGlow.withValues(alpha: a3),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        widget.child,
      ],
    );
  }
}

class _AuroraOrb extends StatelessWidget {
  const _AuroraOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
