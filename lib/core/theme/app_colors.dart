import 'package:material_ui/material_ui.dart';

/// Strict JeevanCheck brand design tokens with vibrant, accessible multi-hue
/// botanical emerald-teal, ocean cerulean, coral amber, and warm porcelain tones.
abstract final class AppColors {
  // Primary Palette — Vibrant Botanical Emerald & Fresh Teal (never muddy/dark)
  static const Color primaryGreen = Color(0xFF10876A);
  static const Color primaryDark = Color(0xFF0C6855);
  static const Color secondaryGreen = Color(0xFF1EA885);
  static const Color accentGreen = Color(0xFF3CD1A6);

  // Backward-compatible aliases
  static const Color primaryEmerald = primaryGreen;
  static const Color deepForest = primaryDark;
  static const Color secondaryMint = Color(0xFFD6F5EA);
  static const Color softMintBackground = Color(0xFFF1F7F4);
  static const Color accentTeal = Color(0xFF14B8A6);

  // Multi-hue feature accents (breaks monochrome dark-green look)
  static const Color auroraCyan = Color(0xFF06B6D4);
  static const Color oceanBlue = Color(0xFF2574C7);
  static const Color berryRose = Color(0xFFB83B66);
  static const Color coralWarm = Color(0xFFE0635A);
  static const Color royalIndigo = Color(0xFF4F4DB8);
  static const Color warmGold = Color(0xFFFFD166);

  // Light Backgrounds & Surfaces (luminous warm pearl porcelain)
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color mainBackground = lightBackground;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = surface;
  static const Color secondarySurface = Color(0xFFF0F4EF);
  static const Color subtleSurface = secondarySurface;

  // Dark Backgrounds & Surfaces
  static const Color darkBackground = Color(0xFF0E1715);
  static const Color darkSurface = Color(0xFF162320);
  static const Color darkElevatedSurface = Color(0xFF1E2F2B);

  // Status Colors
  static const Color safeGreen = Color(0xFF169464);
  static const Color safe = safeGreen;
  static const Color safeBackground = Color(0xFFE6F8EF);

  static const Color cautionAmber = Color(0xFFDE8B18);
  static const Color caution = cautionAmber;
  static const Color cautionBackground = Color(0xFFFFF4DC);

  static const Color warningRed = Color(0xFFD9444B);
  static const Color highConcern = Color(0xFFE06D22);
  static const Color criticalRecall = warningRed;
  static const Color warningBackground = Color(0xFFFCE9EC);
  static const Color information = Color(0xFF2672C2);

  // Neutral Colors
  static const Color primaryText = Color(0xFF1B2723);
  static const Color secondaryText = Color(0xFF5D6B65);
  static const Color mutedText = Color(0xFF8C9993);
  static const Color border = Color(0xFFE6E2D8);
  static const Color divider = border;

  static const Color darkPrimaryText = Color(0xFFF2F6F4);
  static const Color darkSecondaryText = Color(0xFFB3C3BC);
  static const Color darkPrimaryBrand = Color(0xFF3CD1A6);
  static const Color darkDivider = Color(0xFF2A3D37);
}

@immutable
class JCColorTokens extends ThemeExtension<JCColorTokens> {
  const JCColorTokens({
    required this.brand,
    required this.brandDeep,
    required this.brandSecondary,
    required this.brandMint,
    required this.brandSoft,
    required this.accentTeal,
    required this.background,
    required this.surface,
    required this.elevatedSurface,
    required this.subtleSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.mutedText,
    required this.divider,
    required this.safe,
    required this.safeContainer,
    required this.caution,
    required this.cautionContainer,
    required this.highConcern,
    required this.highConcernContainer,
    required this.critical,
    required this.criticalContainer,
    required this.info,
    required this.infoContainer,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color brand;
  final Color brandDeep;
  final Color brandSecondary;
  final Color brandMint;
  final Color brandSoft;
  final Color accentTeal;
  final Color background;
  final Color surface;
  final Color elevatedSurface;
  final Color subtleSurface;
  final Color primaryText;
  final Color secondaryText;
  final Color mutedText;
  final Color divider;
  final Color safe;
  final Color safeContainer;
  final Color caution;
  final Color cautionContainer;
  final Color highConcern;
  final Color highConcernContainer;
  final Color critical;
  final Color criticalContainer;
  final Color info;
  final Color infoContainer;
  final Color heroStart;
  final Color heroEnd;

  /// Returns the palette tokens for a user-selected theme preset.
  static JCColorTokens forPalette(
    JCAppThemePalette palette,
    Brightness brightness, {
    bool highContrast = false,
  }) {
    final base = brightness == Brightness.dark
        ? palette._darkTokens
        : palette._lightTokens;
    if (!highContrast) return base;
    return brightness == Brightness.dark
        ? base.copyWith(
            divider: const Color(0xFF6B7D72),
            secondaryText: const Color(0xFFDCE5DF),
          )
        : base.copyWith(
            divider: const Color(0xFF8C9E93),
            secondaryText: const Color(0xFF36453C),
          );
  }

  static const light = JCColorTokens(
    brand: AppColors.primaryGreen,
    brandDeep: AppColors.primaryDark,
    brandSecondary: Color(0xFF19A080),
    brandMint: AppColors.secondaryMint,
    brandSoft: Color(0xFFEDF7F2),
    accentTeal: AppColors.accentTeal,
    background: AppColors.lightBackground,
    surface: AppColors.surface,
    elevatedSurface: AppColors.surface,
    subtleSurface: AppColors.secondarySurface,
    primaryText: AppColors.primaryText,
    secondaryText: AppColors.secondaryText,
    mutedText: AppColors.mutedText,
    divider: AppColors.border,
    safe: AppColors.safeGreen,
    safeContainer: AppColors.safeBackground,
    caution: AppColors.cautionAmber,
    cautionContainer: AppColors.cautionBackground,
    highConcern: AppColors.highConcern,
    highConcernContainer: Color(0xFFFDF0E4),
    critical: AppColors.warningRed,
    criticalContainer: AppColors.warningBackground,
    info: AppColors.information,
    infoContainer: Color(0xFFEAF2FA),
    heroStart: AppColors.primaryDark,
    heroEnd: AppColors.secondaryGreen,
  );

  static const dark = JCColorTokens(
    brand: AppColors.accentGreen,
    brandDeep: Color(0xFF0E6854),
    brandSecondary: Color(0xFF188B75),
    brandMint: Color(0xFF1C463B),
    brandSoft: Color(0xFF152D27),
    accentTeal: Color(0xFF2DD4BF),
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    elevatedSurface: AppColors.darkElevatedSurface,
    subtleSurface: Color(0xFF1D2D29),
    primaryText: AppColors.darkPrimaryText,
    secondaryText: AppColors.darkSecondaryText,
    mutedText: Color(0xFF7D918A),
    divider: AppColors.darkDivider,
    safe: Color(0xFF34D399),
    safeContainer: Color(0xFF143528),
    caution: Color(0xFFFBBF24),
    cautionContainer: Color(0xFF382A14),
    highConcern: Color(0xFFFB923C),
    highConcernContainer: Color(0xFF3A2415),
    critical: Color(0xFFF87171),
    criticalContainer: Color(0xFF3B1B20),
    info: Color(0xFF60A5FA),
    infoContainer: Color(0xFF182C42),
    heroStart: Color(0xFF0D5748),
    heroEnd: Color(0xFF157D6A),
  );

  @override
  JCColorTokens copyWith({
    Color? brand,
    Color? brandDeep,
    Color? brandSecondary,
    Color? brandMint,
    Color? brandSoft,
    Color? accentTeal,
    Color? background,
    Color? surface,
    Color? elevatedSurface,
    Color? subtleSurface,
    Color? primaryText,
    Color? secondaryText,
    Color? mutedText,
    Color? divider,
    Color? safe,
    Color? safeContainer,
    Color? caution,
    Color? cautionContainer,
    Color? highConcern,
    Color? highConcernContainer,
    Color? critical,
    Color? criticalContainer,
    Color? info,
    Color? infoContainer,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return JCColorTokens(
      brand: brand ?? this.brand,
      brandDeep: brandDeep ?? this.brandDeep,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandMint: brandMint ?? this.brandMint,
      brandSoft: brandSoft ?? this.brandSoft,
      accentTeal: accentTeal ?? this.accentTeal,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      mutedText: mutedText ?? this.mutedText,
      divider: divider ?? this.divider,
      safe: safe ?? this.safe,
      safeContainer: safeContainer ?? this.safeContainer,
      caution: caution ?? this.caution,
      cautionContainer: cautionContainer ?? this.cautionContainer,
      highConcern: highConcern ?? this.highConcern,
      highConcernContainer: highConcernContainer ?? this.highConcernContainer,
      critical: critical ?? this.critical,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  JCColorTokens lerp(ThemeExtension<JCColorTokens>? other, double t) {
    if (other is! JCColorTokens) return this;
    return JCColorTokens(
      brand: Color.lerp(brand, other.brand, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandMint: Color.lerp(brandMint, other.brandMint, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      safeContainer: Color.lerp(safeContainer, other.safeContainer, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      cautionContainer: Color.lerp(cautionContainer, other.cautionContainer, t)!,
      highConcern: Color.lerp(highConcern, other.highConcern, t)!,
      highConcernContainer:
          Color.lerp(highConcernContainer, other.highConcernContainer, t)!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalContainer:
          Color.lerp(criticalContainer, other.criticalContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

/// Curated user-selectable app color themes that unify every screen, header arch,
/// button, bottom navigation bar, and ambient gradient under one coherent look.
enum JCAppThemePalette {
  emerald('emerald', Color(0xFF0D7C64), Color(0xFF23B89A)),
  ocean('ocean', Color(0xFF1258A8), Color(0xFF2DA3E8)),
  royal('royal', Color(0xFF3C34B5), Color(0xFF7C6CF0)),
  berry('berry', Color(0xFF8C214C), Color(0xFFD8527B)),
  teal('teal', Color(0xFF086A66), Color(0xFF1ABAB0)),
  amber('amber', Color(0xFFA14210), Color(0xFFE37828));

  const JCAppThemePalette(this.id, this.previewStart, this.previewEnd);

  final String id;
  final Color previewStart;
  final Color previewEnd;

  static JCAppThemePalette fromId(String? id) {
    return JCAppThemePalette.values.firstWhere(
      (p) => p.id == id,
      orElse: () => JCAppThemePalette.emerald,
    );
  }

  JCColorTokens get _lightTokens => switch (this) {
    JCAppThemePalette.emerald => JCColorTokens.light,
    JCAppThemePalette.ocean => JCColorTokens.light.copyWith(
      brand: const Color(0xFF1464B8),
      brandDeep: const Color(0xFF0E4D92),
      brandSecondary: const Color(0xFF1E7AD6),
      brandMint: const Color(0xFFD6ECFF),
      brandSoft: const Color(0xFFECF5FD),
      accentTeal: const Color(0xFF0EA5E9),
      background: const Color(0xFFF6F9FC),
      subtleSurface: const Color(0xFFEDF3FA),
      divider: const Color(0xFFDCE6F2),
      heroStart: const Color(0xFF0E4D92),
      heroEnd: const Color(0xFF2288E0),
    ),
    JCAppThemePalette.royal => JCColorTokens.light.copyWith(
      brand: const Color(0xFF4338CA),
      brandDeep: const Color(0xFF332BA3),
      brandSecondary: const Color(0xFF5B50E2),
      brandMint: const Color(0xFFE5E2FF),
      brandSoft: const Color(0xFFF1EFFE),
      accentTeal: const Color(0xFF7C3AED),
      background: const Color(0xFFF8F7FC),
      subtleSurface: const Color(0xFFEFEFFB),
      divider: const Color(0xFFE2E0F2),
      heroStart: const Color(0xFF332BA3),
      heroEnd: const Color(0xFF6358E8),
    ),
    JCAppThemePalette.berry => JCColorTokens.light.copyWith(
      brand: const Color(0xFF9D2454),
      brandDeep: const Color(0xFF7D1B42),
      brandSecondary: const Color(0xFFB93568),
      brandMint: const Color(0xFFFFE0EC),
      brandSoft: const Color(0xFFFDF0F5),
      accentTeal: const Color(0xFFE11D48),
      background: const Color(0xFFFCF7F8),
      subtleSurface: const Color(0xFFF8ECEF),
      divider: const Color(0xFFEEDCE1),
      heroStart: const Color(0xFF7D1B42),
      heroEnd: const Color(0xFFC23C6F),
    ),
    JCAppThemePalette.teal => JCColorTokens.light.copyWith(
      brand: const Color(0xFF0B7A75),
      brandDeep: const Color(0xFF075956),
      brandSecondary: const Color(0xFF12918B),
      brandMint: const Color(0xFFD2F6F4),
      brandSoft: const Color(0xFFEAF9F8),
      accentTeal: const Color(0xFF06B6D4),
      background: const Color(0xFFF5FAFA),
      subtleSurface: const Color(0xFFEBF4F4),
      divider: const Color(0xFFDAE8E8),
      heroStart: const Color(0xFF075956),
      heroEnd: const Color(0xFF159A93),
    ),
    JCAppThemePalette.amber => JCColorTokens.light.copyWith(
      brand: const Color(0xFFB34D14),
      brandDeep: const Color(0xFF8F390C),
      brandSecondary: const Color(0xFFCA5E1C),
      brandMint: const Color(0xFFFFE8D4),
      brandSoft: const Color(0xFFFDF3EA),
      accentTeal: const Color(0xFFD97706),
      background: const Color(0xFFFCF9F4),
      subtleSurface: const Color(0xFFF6EFE6),
      divider: const Color(0xFFEAE0D2),
      heroStart: const Color(0xFF8F390C),
      heroEnd: const Color(0xFFCF6420),
    ),
  };

  JCColorTokens get _darkTokens => switch (this) {
    JCAppThemePalette.emerald => JCColorTokens.dark,
    JCAppThemePalette.ocean => JCColorTokens.dark.copyWith(
      brand: const Color(0xFF60A5FA),
      brandDeep: const Color(0xFF0F3E70),
      brandSecondary: const Color(0xFF1B68B3),
      brandMint: const Color(0xFF193759),
      brandSoft: const Color(0xFF132840),
      accentTeal: const Color(0xFF38BDF8),
      background: const Color(0xFF0D141C),
      surface: const Color(0xFF151F2B),
      elevatedSurface: const Color(0xFF1C2938),
      subtleSurface: const Color(0xFF1A2636),
      divider: const Color(0xFF283A4E),
      heroStart: const Color(0xFF114378),
      heroEnd: const Color(0xFF1961A3),
    ),
    JCAppThemePalette.royal => JCColorTokens.dark.copyWith(
      brand: const Color(0xFFA5B4FC),
      brandDeep: const Color(0xFF282275),
      brandSecondary: const Color(0xFF4C42B8),
      brandMint: const Color(0xFF272259),
      brandSoft: const Color(0xFF1D1A42),
      accentTeal: const Color(0xFF8B5CF6),
      background: const Color(0xFF11101C),
      surface: const Color(0xFF191828),
      elevatedSurface: const Color(0xFF232136),
      subtleSurface: const Color(0xFF211F33),
      divider: const Color(0xFF333152),
      heroStart: const Color(0xFF2E2785),
      heroEnd: const Color(0xFF453CA8),
    ),
    JCAppThemePalette.berry => JCColorTokens.dark.copyWith(
      brand: const Color(0xFFFB7185),
      brandDeep: const Color(0xFF5E1633),
      brandSecondary: const Color(0xFF992A56),
      brandMint: const Color(0xFF4A1C30),
      brandSoft: const Color(0xFF381524),
      accentTeal: const Color(0xFFF472B6),
      background: const Color(0xFF191015),
      surface: const Color(0xFF24181F),
      elevatedSurface: const Color(0xFF302029),
      subtleSurface: const Color(0xFF2B1C25),
      divider: const Color(0xFF452F3B),
      heroStart: const Color(0xFF6E1A3C),
      heroEnd: const Color(0xFF8E254F),
    ),
    JCAppThemePalette.teal => JCColorTokens.dark.copyWith(
      brand: const Color(0xFF2DD4BF),
      brandDeep: const Color(0xFF07413E),
      brandSecondary: const Color(0xFF117570),
      brandMint: const Color(0xFF133E3C),
      brandSoft: const Color(0xFF0F302F),
      accentTeal: const Color(0xFF22D3EE),
      background: const Color(0xFF0D1718),
      surface: const Color(0xFF142224),
      elevatedSurface: const Color(0xFF1B2E30),
      subtleSurface: const Color(0xFF182A2C),
      divider: const Color(0xFF284245),
      heroStart: const Color(0xFF094D4A),
      heroEnd: const Color(0xFF0E6964),
    ),
    JCAppThemePalette.amber => JCColorTokens.dark.copyWith(
      brand: const Color(0xFFFBBF24),
      brandDeep: const Color(0xFF662A0A),
      brandSecondary: const Color(0xFFA64C1A),
      brandMint: const Color(0xFF4A2811),
      brandSoft: const Color(0xFF381F0E),
      accentTeal: const Color(0xFFF59E0B),
      background: const Color(0xFF18130E),
      surface: const Color(0xFF241C16),
      elevatedSurface: const Color(0xFF30251D),
      subtleSurface: const Color(0xFF2A2019),
      divider: const Color(0xFF45362A),
      heroStart: const Color(0xFF7A320C),
      heroEnd: const Color(0xFF964416),
    ),
  };
}

extension JCThemeBuildContext on BuildContext {
  JCColorTokens get jcColors =>
      Theme.of(this).extension<JCColorTokens>() ?? JCColorTokens.light;
}

/// Visual gradient tokens derived dynamically from the active [JCColorTokens]
/// theme preset so the entire app shares a cohesive user-chosen color identity.
abstract final class JCGradients {
  static LinearGradient appArch(JCColorTokens c, bool isDark) {
    final mid = Color.lerp(c.heroStart, c.heroEnd, 0.55)!;
    return LinearGradient(
      colors: [c.heroStart, mid, c.heroEnd],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient heroBanner(JCColorTokens c, bool isDark) =>
      appArch(c, isDark);

  static LinearGradient homeSpotlightCard(JCColorTokens c, bool isDark) {
    return LinearGradient(
      colors: isDark
          ? [c.surface, Color.lerp(c.surface, c.heroStart, 0.34)!]
          : [
              const Color(0xFFFFFFFF),
              Color.lerp(Colors.white, c.brandSoft, 0.72)!,
              Color.lerp(Colors.white, c.brandMint, 0.52)!,
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient ctaPrimary(JCColorTokens c, bool isDark) {
    final mid = Color.lerp(c.heroStart, c.heroEnd, 0.52)!;
    return LinearGradient(
      colors: [c.heroStart, mid, c.heroEnd],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient categoryTile(
    Color accent,
    JCColorTokens c,
    bool isDark,
  ) {
    return LinearGradient(
      colors: isDark
          ? [c.surface, Color.lerp(c.surface, accent, 0.22)!]
          : [
              Color.lerp(Colors.white, accent, 0.14)!,
              Color.lerp(Colors.white, accent, 0.03)!,
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient iconSphere(Color start, Color end) {
    return LinearGradient(
      colors: [start, end],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient statusWash(
    Color accent,
    Color tintBg,
    JCColorTokens c,
    bool isDark,
  ) {
    return LinearGradient(
      colors: isDark
          ? [c.surface, Color.lerp(c.surface, accent, 0.18)!]
          : [Colors.white, Color.lerp(tintBg, Colors.white, 0.22)!],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient healthBanner(JCColorTokens c, bool isDark) {
    return LinearGradient(
      colors: isDark
          ? [c.surface, Color.lerp(c.surface, c.brandSoft, 0.72)!]
          : [
              Colors.white,
              Color.lerp(Colors.white, c.brandMint, 0.36)!,
              c.brandSoft,
            ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient warmHeaderArch(JCColorTokens c, bool isDark) =>
      appArch(c, isDark);

  /// Unified `[startColor, endColor]` gradient stops for the curved bottom bar
  /// matching the active user theme palette across every tab.
  static (Color, Color) navBarColors(JCColorTokens c, bool isDark) {
    final top = Color.lerp(c.heroStart, c.heroEnd, isDark ? 0.35 : 0.45)!;
    final bottom = isDark ? c.heroStart : Color.lerp(c.heroStart, Colors.black, 0.14)!;
    return (top, bottom);
  }
}
