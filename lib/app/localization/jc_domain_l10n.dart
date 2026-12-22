import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../features/history/domain/history_repository.dart';
import '../../features/history/presentation/bloc/history_bloc.dart';
import '../../features/products/domain/product_repository.dart';
import '../../features/scanner/domain/scanner_repository.dart';
import '../../mock_data/mock_ingredients.dart';
import '../../shared/models/analysis_models.dart';
import '../../shared/models/health_profile.dart';
import '../../shared/models/product_models.dart';
import '../../shared/models/user_and_alert_models.dart';
import 'jc_catalog_l10n.dart';
import 'l10n_ext.dart';

/// Domain localization helpers translating categories, products, ingredients,
/// risk findings, enum labels, dates, Q&A answers, and full start-to-end
/// spoken analysis scripts in English, Telugu (తెలుగు), and Hindi (हिन्दी).
abstract final class JCDomainL10n {
  static String langCode(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return locale?.languageCode ?? 'en';
  }

  static String codeFromLanguageName(String languageName) {
    return switch (languageName) {
      'Telugu' => 'te',
      'Hindi' => 'hi',
      _ => 'en',
    };
  }

  static String localizedLanguageName(BuildContext context, String canonical) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (canonical) {
        'Telugu' => 'తెలుగు',
        'Hindi' => 'హిందీ',
        _ => 'ఇంగ్లీష్',
      };
    }
    if (code == 'hi') {
      return switch (canonical) {
        'Telugu' => 'तेलुगु',
        'Hindi' => 'हिन्दी',
        _ => 'अंग्रेज़ी',
      };
    }
    return canonical;
  }

  static String category(BuildContext context, ProductCategory category) =>
      categoryByCode(langCode(context), category);

  static String categoryByCode(String code, ProductCategory category) {
    if (code == 'te') {
      return switch (category) {
        ProductCategory.food => 'ఆహారం',
        ProductCategory.beverages => 'పానీయాలు',
        ProductCategory.medicines => 'మందులు',
        ProductCategory.cosmetics => 'కాస్మెటిక్స్',
        ProductCategory.personalCare => 'వ్యక్తిగత సంరక్షణ',
      };
    }
    if (code == 'hi') {
      return switch (category) {
        ProductCategory.food => 'खाद्य पदार्थ',
        ProductCategory.beverages => 'पेय पदार्थ',
        ProductCategory.medicines => 'दवाइयाँ',
        ProductCategory.cosmetics => 'कॉस्मेटिक्स',
        ProductCategory.personalCare => 'पर्सनल केयर',
      };
    }
    return category.label;
  }

  static String safetyShort(BuildContext context, SafetyLevel level) =>
      safetyShortByCode(langCode(context), level);

  static String safetyShortByCode(String code, SafetyLevel level) {
    if (code == 'te') {
      return switch (level) {
        SafetyLevel.safe => 'సురక్షితం',
        SafetyLevel.caution => 'జాగ్రత్త',
        SafetyLevel.highConcern => 'అధిక జాగ్రత్త',
        SafetyLevel.critical => 'వద్దు / అలర్జీ',
        SafetyLevel.incomplete => 'పూర్తి సమాచారం లేదు',
      };
    }
    if (code == 'hi') {
      return switch (level) {
        SafetyLevel.safe => 'कम जोखिम',
        SafetyLevel.caution => 'सावधानी',
        SafetyLevel.highConcern => 'ज़्यादा ध्यान',
        SafetyLevel.critical => 'उपयोग न करें',
        SafetyLevel.incomplete => 'अधूरी जानकारी',
      };
    }
    return switch (level) {
      SafetyLevel.safe => 'Low Risk',
      SafetyLevel.caution => 'Be Careful',
      SafetyLevel.highConcern => 'High Caution',
      SafetyLevel.critical => 'Avoid Alert',
      SafetyLevel.incomplete => 'Incomplete Info',
    };
  }

  static String safetyVerdictBanner(BuildContext context, SafetyLevel level) {
    final l10n = context.l10n;
    return switch (level) {
      SafetyLevel.safe => l10n.verdictSafe,
      SafetyLevel.caution => l10n.verdictCaution,
      SafetyLevel.highConcern ||
      SafetyLevel.critical =>
        l10n.verdictNotRecommended,
      SafetyLevel.incomplete => l10n.verdictIncomplete,
    };
  }

  static String diet(BuildContext context, DietaryPreference diet) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (diet) {
        DietaryPreference.none => 'ఏదీ లేదు',
        DietaryPreference.vegetarian => 'శాకాహారం',
        DietaryPreference.vegan => 'వేగన్',
        DietaryPreference.eggetarian => 'గుడ్డు శాకాహారం',
        DietaryPreference.nonVegetarian => 'మాంసాహారం',
        DietaryPreference.jain => 'జైన ఆహారం',
        DietaryPreference.glutenFree => 'గ్లూటెన్ లేనిది',
        DietaryPreference.lowSugar => 'తక్కువ చక్కెర',
        DietaryPreference.other => 'ఇతర',
      };
    }
    if (code == 'hi') {
      return switch (diet) {
        DietaryPreference.none => 'कोई नहीं',
        DietaryPreference.vegetarian => 'शाकाहारी',
        DietaryPreference.vegan => 'वीगन',
        DietaryPreference.eggetarian => 'एगिटेरियन',
        DietaryPreference.nonVegetarian => 'मांसाहारी',
        DietaryPreference.jain => 'जैन आहार',
        DietaryPreference.glutenFree => 'ग्लूटेन मुक्त',
        DietaryPreference.lowSugar => 'कम चीनी वाला',
        DietaryPreference.other => 'अन्य',
      };
    }
    return diet.label;
  }

  static String allergen(BuildContext context, String raw) {
    final code = langCode(context);
    final k = raw.trim().toLowerCase();
    if (code == 'te') {
      return switch (k) {
        'peanuts' || 'peanut' => 'వేరుశనగ',
        'tree nuts' || 'nuts' => 'గింజలు',
        'dairy' || 'milk' => 'పాలు / డెయిరీ',
        'soy' => 'సోయా',
        'gluten' || 'wheat' => 'గోధుమ / గ్లూటెన్',
        'eggs' || 'egg' => 'గుడ్లు',
        'seafood' || 'fish' => 'చేపలు / సీఫుడ్',
        'sesame' => 'నువ్వులు',
        'fragrance' => 'సువాసన / పర్ఫ్యూమ్',
        _ => raw,
      };
    }
    if (code == 'hi') {
      return switch (k) {
        'peanuts' || 'peanut' => 'मूंगफली',
        'tree nuts' || 'nuts' => 'मेवे',
        'dairy' || 'milk' => 'दूध / डेयरी',
        'soy' => 'सोया',
        'gluten' || 'wheat' => 'गेहूं / ग्लूटेन',
        'eggs' || 'egg' => 'अंडे',
        'seafood' || 'fish' => 'सीफूड / मछली',
        'sesame' => 'तिल',
        'fragrance' => 'खुशबू / परफ्यूम',
        _ => raw,
      };
    }
    return raw;
  }

  static String ingredientConcern(
    BuildContext context,
    IngredientConcernLevel level,
  ) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (level) {
        IngredientConcernLevel.low => 'సాధారణం',
        IngredientConcernLevel.moderate => 'మోస్తరు జాగ్రత్త',
        IngredientConcernLevel.elevated => 'ఎక్కువ జాగ్రత్త',
      };
    }
    if (code == 'hi') {
      return switch (level) {
        IngredientConcernLevel.low => 'सामान्य',
        IngredientConcernLevel.moderate => 'मध्यम ध्यान',
        IngredientConcernLevel.elevated => 'विशेष ध्यान',
      };
    }
    return level.label;
  }

  static String ageGroup(BuildContext context, AgeGroup group) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (group) {
        AgeGroup.child => 'పిల్లలు (12 ఏళ్లలోపు)',
        AgeGroup.teen => 'కిశోరులు (12–17)',
        AgeGroup.adult => 'పెద్దవారు (18–59)',
        AgeGroup.senior => 'సీనియర్లు (60+)',
      };
    }
    if (code == 'hi') {
      return switch (group) {
        AgeGroup.child => 'बच्चे (12 से कम)',
        AgeGroup.teen => 'किशोर (12–17)',
        AgeGroup.adult => 'वयस्क (18–59)',
        AgeGroup.senior => 'वरिष्ठ (60+)',
      };
    }
    return group.label;
  }

  static String allergySeverity(BuildContext context, AllergySeverity sev) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (sev) {
        AllergySeverity.mild => 'స్వల్పం',
        AllergySeverity.moderate => 'మోస్తరు',
        AllergySeverity.severe => 'తీవ్రం',
      };
    }
    if (code == 'hi') {
      return switch (sev) {
        AllergySeverity.mild => 'हल्की',
        AllergySeverity.moderate => 'मध्यम',
        AllergySeverity.severe => 'गंभीर',
      };
    }
    return sev.label;
  }

  static String intolerance(BuildContext context, String raw) {
    final code = langCode(context);
    final k = raw.trim().toLowerCase();
    if (code == 'te') {
      return switch (k) {
        'lactose intolerance' || 'lactose' => 'పాల అసహనం (లాక్టోస్)',
        'gluten sensitivity' => 'గ్లూటెన్ సున్నితత్వం',
        'caffeine sensitivity' => 'కెఫీన్ సున్నితత్వం',
        'fructose sensitivity' => 'ఫ్రక్టోజ్ అసహనం',
        'artificial colors' || 'synthetic dyes' => 'కృత్రిమ రంగులు',
        'msg / flavor enhancers' => 'రుచి పెంచేవి (ఎంఎస్‌జీ)',
        _ => raw,
      };
    }
    if (code == 'hi') {
      return switch (k) {
        'lactose intolerance' || 'lactose' => 'लैक्टोज़ असहिष्णुता (दूध)',
        'gluten sensitivity' => 'ग्लूटेन संवेदनशीलता',
        'caffeine sensitivity' => 'कैफीन संवेदनशीलता',
        'fructose sensitivity' => 'फ्रक्टोज़ असहिष्णुता',
        'artificial colors' || 'synthetic dyes' => 'कृत्रिम रंग',
        'msg / flavor enhancers' => 'स्वाद बढ़ाने वाले (एमएसजी)',
        _ => raw,
      };
    }
    return raw;
  }

  static String sortOption(BuildContext context, ProductSortOption opt) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (opt) {
        ProductSortOption.popular => 'ప్రసిద్ధమైనవి',
        ProductSortOption.recentlyUpdated => 'ఇటీవల చూసినవి',
        ProductSortOption.lowestSugar => 'తక్కువ చక్కెర',
        ProductSortOption.nameAsc => 'పేరు వరుసలో',
      };
    }
    if (code == 'hi') {
      return switch (opt) {
        ProductSortOption.popular => 'लोकप्रिय',
        ProductSortOption.recentlyUpdated => 'ताज़ा अपडेट',
        ProductSortOption.lowestSugar => 'सबसे कम चीनी',
        ProductSortOption.nameAsc => 'नाम के क्रम से',
      };
    }
    return opt.label;
  }

  static String historyDateFilter(
    BuildContext context,
    HistoryDateFilter filter,
  ) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (filter) {
        HistoryDateFilter.all => 'అన్ని తేదీలు',
        HistoryDateFilter.today => 'గత 24 గం.',
        HistoryDateFilter.week => 'గత 7 రోజులు',
        HistoryDateFilter.month => 'గత 30 రోజులు',
      };
    }
    if (code == 'hi') {
      return switch (filter) {
        HistoryDateFilter.all => 'सभी तिथियाँ',
        HistoryDateFilter.today => 'पिछले 24 घं.',
        HistoryDateFilter.week => 'पिछले 7 दिन',
        HistoryDateFilter.month => 'पिछले 30 दिन',
      };
    }
    return filter.label;
  }

  static String historySortOrder(
    BuildContext context,
    HistorySortOrder order,
  ) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (order) {
        HistorySortOrder.newestFirst => 'కొత్తవి ముందుగా',
        HistorySortOrder.oldestFirst => 'పాతవి ముందుగా',
      };
    }
    if (code == 'hi') {
      return switch (order) {
        HistorySortOrder.newestFirst => 'नए पहले',
        HistorySortOrder.oldestFirst => 'पुराने पहले',
      };
    }
    return order.label;
  }

  static String scanInputMode(BuildContext context, ScanInputMode mode) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (mode) {
        ScanInputMode.barcode => 'బార్‌కోడ్',
        ScanInputMode.labelOcr => 'లేబుల్ స్కాన్',
        ScanInputMode.uploadImage => 'ఫోటో అప్‌లోడ్',
        ScanInputMode.manualName => 'పేరుతో వెతకండి',
      };
    }
    if (code == 'hi') {
      return switch (mode) {
        ScanInputMode.barcode => 'बारकोड',
        ScanInputMode.labelOcr => 'लेबल स्कैन',
        ScanInputMode.uploadImage => 'फोटो अपलोड',
        ScanInputMode.manualName => 'नाम से खोजें',
      };
    }
    return mode.label;
  }

  static String simulateCategoryScanLabel(
    BuildContext context,
    ProductCategory category,
  ) {
    final code = langCode(context);
    final cat = categoryByCode(code, category);
    if (code == 'te') return 'నమూనా $cat స్కాన్';
    if (code == 'hi') return 'नमूना $cat स्कैन';
    return 'Simulate ${category.label} Scan';
  }

  static String expiryStatusLabel(BuildContext context, ExpiryStatus status) {
    final code = langCode(context);
    if (code == 'te') {
      return switch (status) {
        ExpiryStatus.valid => 'చెల్లుబాటు అయ్యే ప్యాక్',
        ExpiryStatus.expiringSoon => 'త్వరలో గడువు ముగుస్తుంది',
        ExpiryStatus.expired => 'గడువు ముగిసింది',
        ExpiryStatus.notDetected => 'తేదీ స్పష్టంగా లేదు',
      };
    }
    if (code == 'hi') {
      return switch (status) {
        ExpiryStatus.valid => 'वैध पैक',
        ExpiryStatus.expiringSoon => 'जल्द समाप्त होने वाला',
        ExpiryStatus.expired => 'समाप्त (एक्सपायर्ड)',
        ExpiryStatus.notDetected => 'तारीख स्पष्ट नहीं',
      };
    }
    return status.label;
  }

  static String formattedDaysRemaining(BuildContext context, DateTime expiry) {
    final code = langCode(context);
    final days = expiry.difference(DateTime.now()).inDays;
    if (code == 'te') {
      if (days < 0) return '${days.abs()} రోజుల క్రితం గడువు ముగిసింది';
      if (days == 0) return 'ఈ రోజే గడువు ముగుస్తుంది';
      return 'ఇంకా $days రోజులు మిగిలి ఉన్నాయి';
    }
    if (code == 'hi') {
      if (days < 0) return '${days.abs()} दिन पहले समाप्त';
      if (days == 0) return 'आज समाप्त हो रहा है';
      return '$days दिन शेष हैं';
    }
    if (days < 0) return 'Expired ${days.abs()} days ago';
    if (days == 0) return 'Expires today';
    return '$days days remaining';
  }

  static String localizedRelativeDate(BuildContext context, DateTime date) {
    final code = langCode(context);
    final diff = DateTime.now().difference(date);
    if (code == 'te') {
      if (diff.inMinutes < 1) return 'ఇప్పుడే';
      if (diff.inMinutes < 60) return '${diff.inMinutes} ని. క్రితం';
      if (diff.inHours < 24) return '${diff.inHours} గం. క్రితం';
      if (diff.inDays == 1) return 'నిన్న';
      if (diff.inDays < 7) return '${diff.inDays} రోజుల క్రితం';
      return localizedShortDate(context, date);
    }
    if (code == 'hi') {
      if (diff.inMinutes < 1) return 'अभी';
      if (diff.inMinutes < 60) return '${diff.inMinutes} मि. पहले';
      if (diff.inHours < 24) return '${diff.inHours} घं. पहले';
      if (diff.inDays == 1) return 'कल';
      if (diff.inDays < 7) return '${diff.inDays} दिन पहले';
      return localizedShortDate(context, date);
    }
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return localizedShortDate(context, date);
  }

  static String localizedShortDate(BuildContext context, DateTime date) =>
      localizedShortDateByCode(langCode(context), date);

  static String localizedShortDateByCode(String code, DateTime date) {
    const monthsEn = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    if (code == 'te' || code == 'hi') {
      final d = date.day.toString().padLeft(2, '0');
      final m = date.month.toString().padLeft(2, '0');
      return '$d/$m/${date.year}';
    }
    return '${date.day.toString().padLeft(2, '0')} ${monthsEn[date.month - 1]} ${date.year}';
  }

  // Product / Ingredient / Finding / Alert delegates
  static String productName(BuildContext context, Product p) =>
      JCCatalogL10n.productName(langCode(context), p);

  static String productBrand(BuildContext context, Product p) =>
      JCCatalogL10n.productBrand(langCode(context), p);

  static String productSummary(BuildContext context, Product p) =>
      JCCatalogL10n.productSummary(langCode(context), p);

  static String? productUsage(BuildContext context, Product p) =>
      JCCatalogL10n.productUsageGuidance(langCode(context), p);

  static List<String> productMissing(BuildContext context, Product p) =>
      JCCatalogL10n.productMissingInfo(langCode(context), p);

  static String? servingSize(BuildContext context, Product p) =>
      JCCatalogL10n.servingSize(langCode(context), p);

  static String dataSource(BuildContext context, Product p) =>
      JCCatalogL10n.dataSource(langCode(context), p);

  static String ingredientName(BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientName(langCode(context), i);

  static String ingredientPurpose(BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientPurpose(langCode(context), i);

  static String ingredientExplanation(BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientExplanation(langCode(context), i);

  static List<String> ingredientConcerns(
          BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientConcerns(langCode(context), i);

  static String ingredientGuidance(BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientGuidance(langCode(context), i);

  static String ingredientSource(BuildContext context, IngredientInfo i) =>
      JCCatalogL10n.ingredientSource(langCode(context), i);

  static String generalHeadline(BuildContext context, GeneralAssessment g) =>
      JCCatalogL10n.generalHeadline(langCode(context), g);

  static String generalSummary(BuildContext context, GeneralAssessment g) =>
      JCCatalogL10n.generalSummary(langCode(context), g);

  static String personalizedSummary(
    BuildContext context,
    PersonalizedAssessment p,
    HealthProfile profile,
  ) =>
      JCCatalogL10n.personalizedSummary(langCode(context), p, profile);

  static String findingTitle(
    BuildContext context,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
  }) =>
      JCCatalogL10n.findingTitle(
        langCode(context),
        f,
        product: product,
        ingredients: ingredients,
      );

  static String findingExplanation(
    BuildContext context,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
  }) =>
      JCCatalogL10n.findingExplanation(
        langCode(context),
        f,
        product: product,
        ingredients: ingredients,
      );

  static String findingSupportingFact(
    BuildContext context,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
  }) =>
      JCCatalogL10n.findingSupportingFact(
        langCode(context),
        f,
        product: product,
        ingredients: ingredients,
      );

  static String regulatoryStatus(
          BuildContext context, RegulatoryStatusType s) =>
      JCCatalogL10n.regulatoryStatus(langCode(context), s);

  static String regulatoryNote(BuildContext context, RegulatoryAssessment r) =>
      JCCatalogL10n.regulatoryNote(langCode(context), r);

  static String verificationLabel(
          BuildContext context, DataVerificationStatus s) =>
      JCCatalogL10n.verificationLabel(langCode(context), s);

  static List<String> recommendationQuestions(
    BuildContext context,
    Product p,
    ProductAnalysisResult a,
  ) =>
      JCCatalogL10n.recommendationQuestions(langCode(context), p, a);

  static String localizedAskAiAnswer(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required HealthProfile profile,
    required String question,
    required String englishFallback,
  }) =>
      JCCatalogL10n.localizedAskAiAnswer(
        code: langCode(context),
        product: product,
        analysis: analysis,
        profile: profile,
        question: question,
        englishFallback: englishFallback,
      );

  static String alertTitle(BuildContext context, SafetyAlertItem a) =>
      JCCatalogL10n.alertTitle(langCode(context), a);

  static String alertDescription(BuildContext context, SafetyAlertItem a) =>
      JCCatalogL10n.alertDescription(langCode(context), a);

  static String alertSource(BuildContext context, SafetyAlertItem a) =>
      JCCatalogL10n.alertSource(langCode(context), a);

  static String alertType(BuildContext context, SafetyAlertType t) =>
      JCCatalogL10n.alertTypeLabel(langCode(context), t);

  /// Cleans Latin abbreviations and symbols into natural spoken Telugu/Hindi
  /// so on-device Android TTS reads calmly without skipping or mispronouncing.
  static String _sanitizeForSpeech(String code, String raw) {
    if (code == 'te') {
      return raw
          .replaceAll('(E322)', '')
          .replaceAll('(E621)', '')
          .replaceAll('(E102)', '')
          .replaceAll('(E211)', '')
          .replaceAll('(E338)', '')
          .replaceAll('(E407)', '')
          .replaceAll('(E500)', '')
          .replaceAll('(E330)', '')
          .replaceAll('(E306)', '')
          .replaceAll('(డెమో)', '')
          .replaceAll('SPF 50+', 'ఎస్ పీ ఎఫ్ యాభై ప్లస్')
          .replaceAll('500mg', '500 మిల్లీగ్రాములు')
          .replaceAll('D3', 'డి మూడు')
          .replaceAll('(SLES)', '')
          .replaceAll('(BHA)', '')
          .replaceAll('మి.గ్రా', 'మిల్లీగ్రాములు')
          .replaceAll('గ్రా.', 'గ్రాములు')
          .replaceAll('మి.లీ.', 'మిల్లీలీటర్లు')
          .replaceAll('%', ' శాతం')
          .replaceAll('•', ',')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
    if (code == 'hi') {
      return raw
          .replaceAll('(E322)', '')
          .replaceAll('(E621)', '')
          .replaceAll('(E102)', '')
          .replaceAll('(E211)', '')
          .replaceAll('(E338)', '')
          .replaceAll('(E407)', '')
          .replaceAll('(E500)', '')
          .replaceAll('(E330)', '')
          .replaceAll('(E306)', '')
          .replaceAll('(डेमो)', '')
          .replaceAll('SPF 50+', 'एस पी एफ पचास प्लस')
          .replaceAll('500mg', 'पांच सौ मिलीग्राम')
          .replaceAll('D3', 'डी तीन')
          .replaceAll('(SLES)', '')
          .replaceAll('(BHA)', '')
          .replaceAll('मिग्रा', 'मिलीग्राम')
          .replaceAll('मिली ', 'मिलीलीटर ')
          .replaceAll('%', ' प्रतिशत')
          .replaceAll('•', ',')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
    return raw.replaceAll('•', ',').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _formatCleanNum(double val) {
    final rounded = val.roundToDouble();
    return (val - rounded).abs() < 0.05
        ? val.round().toString()
        : val.toStringAsFixed(1);
  }

  /// Generates a complete, start-to-end spoken report split cleanly into
  /// 6 sequential sections covering every displayed detail:
  /// 1. Product intro + Verdict + Clarity Score + Missing data
  /// 2. Personalized health reasons & allergens
  /// 3. Key label takeaways + Expiry/Batch + Regulatory notice
  /// 4. Complete nutrition breakdown (incl. carbs & AI nutrition commentary)
  /// 5. ALL ingredients explained (no artificial 5-item cap)
  /// 6. AI recommendations, actions, medicine/cosmetic care, questions & disclaimer
  static List<String> buildFullSpokenReportSegments({
    required String languageName,
    required Product product,
    required ProductAnalysisResult analysis,
    HealthProfile profile = const HealthProfile(),
    List<IngredientInfo>? resolvedIngredients,
  }) {
    final code = codeFromLanguageName(languageName);
    final level = analysis.overallDisplayLevel;
    final pName = JCCatalogL10n.speakableProductName(code, product);
    final pBrand = JCCatalogL10n.productBrand(code, product);
    final pSummary = JCCatalogL10n.productSummary(code, product);
    final pCategory = categoryByCode(code, product.category);
    final n = product.nutrition;

    // Merge catalog resolved ingredients + AI-explained ingredients cleanly.
    final catalogIngs = MockIngredients.resolve(product.ingredientIds);
    final sourceIngs = resolvedIngredients ??
        (analysis.aiIngredients.isNotEmpty
            ? [...catalogIngs, ...analysis.aiIngredients]
            : catalogIngs);
    final seenNames = <String>{};
    final ings = <IngredientInfo>[];
    for (final ing in sourceIngs) {
      if (seenNames.add(ing.name.toLowerCase())) {
        ings.add(ing);
      }
    }
    final remainingRaw = product.rawIngredientLabels
        .where((r) => !seenNames.any((s) => s.contains(r.toLowerCase()) || r.toLowerCase().contains(s)))
        .toList();

    final segments = <String>[];

    if (code == 'te') {
      final verdict = switch (level) {
        SafetyLevel.safe =>
          'మొత్తం ఫలితం: ఈ ఉత్పత్తి మీ ఆరోగ్య ప్రాధాన్యతలకు అనుకూలంగా ఉంది.',
        SafetyLevel.caution =>
          'మొత్తం ఫలితం: ఈ ఉత్పత్తిని జాగ్రత్తతో మాత్రమే ఉపయోగించండి.',
        SafetyLevel.highConcern || SafetyLevel.critical =>
          'ముఖ్య హెచ్చరిక: ఈ ఉత్పత్తి మీ ఆరోగ్య ప్రొఫైల్‌కు సిఫార్సు చేయబడదు.',
        SafetyLevel.incomplete =>
          'గమనిక: ఈ ప్యాకెట్ లేబుల్ వివరాలు అసంపూర్తిగా ఉన్నాయి. అసలు ప్యాక్ చదవండి.',
      };

      // Segment 1: Product, Verdict & Completeness
      final seg1 = StringBuffer(
        'జీవన్‌చెక్ పూర్తి విశ్లేషణ. $pName. బ్రాండ్: $pBrand. విభాగం: $pCategory. $pSummary $verdict లేబుల్ స్పష్టత స్కోర్ 100 కు ${analysis.general.clarityScore} పాయింట్లు. ',
      );
      if (product.missingInformation.isNotEmpty) {
        final missingTe =
            JCCatalogL10n.productMissingInfo(code, product).join(', ');
        seg1.write('లేబుల్‌లో లేని వివరాలు: $missingTe. ');
      }
      segments.add(_sanitizeForSpeech(code, seg1.toString()));

      // Segment 2: Personalized Health & Allergies
      final persBuf = StringBuffer('వ్యక్తిగత ఆరోగ్య విశ్లేషణ. ');
      if (analysis.personalized.matchedAllergens.isNotEmpty) {
        final list = analysis.personalized.matchedAllergens
            .map((e) => JCCatalogL10n.allergenName(code, e))
            .join(', ');
        persBuf.write('అలర్జీ హెచ్చరిక: $list. ');
      }
      if (analysis.personalized.findings.isEmpty) {
        persBuf.write(
            '${JCCatalogL10n.personalizedSummary(code, analysis.personalized, profile)} ');
      } else {
        for (final f in analysis.personalized.findings) {
          final t = JCCatalogL10n.findingTitle(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          final e = JCCatalogL10n.findingExplanation(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          persBuf.write('$t. $e ');
        }
      }
      segments.add(_sanitizeForSpeech(code, persBuf.toString()));

      // Segment 3: General Takeaways, Batch/Expiry & Recall Notice
      final genBuf = StringBuffer('ప్రధాన లేబుల్ అంశాలు. ');
      if (analysis.general.findings.isEmpty) {
        genBuf.write('${JCCatalogL10n.generalSummary(code, analysis.general)} ');
      } else {
        for (final f in analysis.general.findings) {
          final t = JCCatalogL10n.findingTitle(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          final e = JCCatalogL10n.findingExplanation(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          genBuf.write('$t. $e ');
        }
      }
      if (product.expiryInfo?.batchNumber != null) {
        genBuf.write('బ్యాచ్ సంఖ్య: ${product.expiryInfo!.batchNumber}. ');
      }
      if (product.expiryInfo?.expiryDate != null) {
        genBuf.write(
          'గడువు తేదీ: ${localizedShortDateByCode(code, product.expiryInfo!.expiryDate!)}. ',
        );
      }
      if (analysis.regulatory.status != RegulatoryStatusType.noActiveNotice) {
        genBuf.write('${JCCatalogL10n.regulatoryNote(code, analysis.regulatory)} ');
      }
      segments.add(_sanitizeForSpeech(code, genBuf.toString()));

      // Segment 4: Full Nutrition Breakdown
      if (n != null && n.hasAnyNutrition) {
        final nutBuf = StringBuffer('పోషక విలువల వివరాలు. ');
        final serv = JCCatalogL10n.servingSize(code, product);
        if (serv != null) nutBuf.write('ఒక్క మోతాదు పరిమాణం: $serv. ');
        if (n.caloriesPerServing != null) {
          nutBuf.write(
              'శక్తి ${n.caloriesPerServing!.round()} కేలరీలు. ');
        }
        if (n.carbsPerServingG != null) {
          nutBuf.write(
              'కార్బోహైడ్రేట్లు ${_formatCleanNum(n.carbsPerServingG!)} గ్రాములు. ');
        }
        final sug = n.sugarPerServingG ?? n.sugarPer100G;
        if (sug != null) {
          nutBuf.write('మొత్తం చక్కెర ${_formatCleanNum(sug)} గ్రాములు. ');
        }
        final sod = n.sodiumPerServingMg ?? n.sodiumPer100Mg;
        if (sod != null) {
          nutBuf.write('సోడియం లేదా ఉప్పు ${sod.round()} మిల్లీగ్రాములు. ');
        }
        if (n.proteinPerServingG != null) {
          nutBuf.write(
              'ప్రోటీన్ ${_formatCleanNum(n.proteinPerServingG!)} గ్రాములు. ');
        }
        if (n.totalFatPerServingG != null) {
          nutBuf.write(
              'మొత్తం కొవ్వు ${_formatCleanNum(n.totalFatPerServingG!)} గ్రాములు. ');
        }
        if (n.saturatedFatPerServingG != null) {
          nutBuf.write(
              'సంతృప్త కొవ్వు ${_formatCleanNum(n.saturatedFatPerServingG!)} గ్రాములు. ');
        }
        if (n.fiberPerServingG != null) {
          nutBuf.write(
              'పీచు పదార్థం ${_formatCleanNum(n.fiberPerServingG!)} గ్రాములు. ');
        }
        if (n.caffeinePerServingMg != null) {
          nutBuf.write(
              'కెఫీన్ ${n.caffeinePerServingMg!.round()} మిల్లీగ్రాములు. ');
        }
        if (analysis.nutritionInterpretation != null &&
            analysis.nutritionInterpretation!.isNotEmpty) {
          nutBuf.write('${analysis.nutritionInterpretation} ');
        }
        segments.add(_sanitizeForSpeech(code, nutBuf.toString()));
      }

      // Segment 5: ALL Ingredients Breakdown
      if (ings.isNotEmpty || remainingRaw.isNotEmpty) {
        final ingBuf = StringBuffer('ప్రధాన పదార్థాల వివరణ. ');
        for (final ing in ings) {
          ingBuf.write(
              '${JCCatalogL10n.ingredientName(code, ing)}: ${JCCatalogL10n.ingredientExplanation(code, ing)} ');
        }
        if (remainingRaw.isNotEmpty) {
          ingBuf.write('అదనపు పదార్థాలు: ${remainingRaw.join(', ')}. ');
        }
        segments.add(_sanitizeForSpeech(code, ingBuf.toString()));
      }

      // Segment 6: AI Recommendations, Medicine/Cosmetic Guidance, Actions, Questions & Disclaimer
      final recBuf = StringBuffer('ఏఐ సిఫార్సులు మరియు తదుపరి సూచనలు. ');
      recBuf.write('${JCCatalogL10n.generalSummary(code, analysis.general)} ');
      final usage = JCCatalogL10n.productUsageGuidance(code, product);
      if (usage != null) {
        recBuf.write('వినియోగ సూచన: $usage ');
      }
      if (product.category == ProductCategory.medicines) {
        recBuf.write(
            'మందుల గమనిక: డాక్టర్ లేదా ఫార్మసిస్ట్ సలహా లేకుండా మోతాదును మార్చకండి. ');
      } else if (product.category == ProductCategory.cosmetics ||
          product.category == ProductCategory.personalCare) {
        recBuf.write(
            'చర్మ జాగ్రత్త: ఉపయోగించే ముందు చిన్న భాగంలో ప్యాచ్ టెస్ట్ చేసుకోండి. ');
      }
      if (analysis.suggestedActions.isNotEmpty) {
        recBuf.write(
            'సూచించిన చర్యలు: ${analysis.suggestedActions.join('. ')}. ');
      }
      final qs = analysis.questionsForProfessional.isNotEmpty
          ? analysis.questionsForProfessional
          : JCCatalogL10n.recommendationQuestions(code, product, analysis);
      recBuf.write('డాక్టర్ లేదా నిపుణుడిని అడగవలసిన ప్రశ్నలు: ${qs.join(' ')} ');
      recBuf.write(
          'ఇది కేవలం సమాచారం మాత్రమే, వైద్య నిర్ధారణ లేదా చికిత్స సలహా కాదు.');
      segments.add(_sanitizeForSpeech(code, recBuf.toString()));

      return segments;
    }

    if (code == 'hi') {
      final verdict = switch (level) {
        SafetyLevel.safe =>
          'मुख्य परिणाम: यह उत्पाद आपकी स्वास्थ्य पसंद के अनुकूल दिखता है।',
        SafetyLevel.caution =>
          'मुख्य परिणाम: इस उत्पाद का उपयोग करते समय सावधानी बरतें।',
        SafetyLevel.highConcern || SafetyLevel.critical =>
          'महत्वपूर्ण चेतावनी: यह उत्पाद आपकी स्वास्थ्य प्रोफ़ाइल के लिए उचित नहीं है।',
        SafetyLevel.incomplete =>
          'ध्यान दें: पैकेट की पूरी जानकारी उपलब्ध नहीं है। असली लेबल ज़रूर देखें।',
      };

      // Segment 1
      final seg1 = StringBuffer(
        'जीवनचेक पूरा विश्लेषण। $pName। ब्रांड: $pBrand। श्रेणी: $pCategory। $pSummary $verdict लेबल स्पष्टता स्कोर 100 में से ${analysis.general.clarityScore} अंक है। ',
      );
      if (product.missingInformation.isNotEmpty) {
        final missingHi =
            JCCatalogL10n.productMissingInfo(code, product).join(', ');
        seg1.write('पैकेट पर अनुपलब्ध जानकारी: $missingHi। ');
      }
      segments.add(_sanitizeForSpeech(code, seg1.toString()));

      // Segment 2
      final persBuf = StringBuffer('व्यक्तिगत स्वास्थ्य विश्लेषण। ');
      if (analysis.personalized.matchedAllergens.isNotEmpty) {
        final list = analysis.personalized.matchedAllergens
            .map((e) => JCCatalogL10n.allergenName(code, e))
            .join(', ');
        persBuf.write('एलर्जी चेतावनी: $list। ');
      }
      if (analysis.personalized.findings.isEmpty) {
        persBuf.write(
            '${JCCatalogL10n.personalizedSummary(code, analysis.personalized, profile)} ');
      } else {
        for (final f in analysis.personalized.findings) {
          final t = JCCatalogL10n.findingTitle(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          final e = JCCatalogL10n.findingExplanation(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          persBuf.write('$t। $e ');
        }
      }
      segments.add(_sanitizeForSpeech(code, persBuf.toString()));

      // Segment 3
      final genBuf = StringBuffer('मुख्य लेबल बिंदु। ');
      if (analysis.general.findings.isEmpty) {
        genBuf.write('${JCCatalogL10n.generalSummary(code, analysis.general)} ');
      } else {
        for (final f in analysis.general.findings) {
          final t = JCCatalogL10n.findingTitle(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          final e = JCCatalogL10n.findingExplanation(
            code,
            f,
            product: product,
            ingredients: ings,
          );
          genBuf.write('$t। $e ');
        }
      }
      if (product.expiryInfo?.batchNumber != null) {
        genBuf.write('बैच नंबर: ${product.expiryInfo!.batchNumber}। ');
      }
      if (product.expiryInfo?.expiryDate != null) {
        genBuf.write(
          'समाप्ति तिथि: ${localizedShortDateByCode(code, product.expiryInfo!.expiryDate!)}। ',
        );
      }
      if (analysis.regulatory.status != RegulatoryStatusType.noActiveNotice) {
        genBuf.write('${JCCatalogL10n.regulatoryNote(code, analysis.regulatory)} ');
      }
      segments.add(_sanitizeForSpeech(code, genBuf.toString()));

      // Segment 4
      if (n != null && n.hasAnyNutrition) {
        final nutBuf = StringBuffer('पोषण संबंधी जानकारी। ');
        final serv = JCCatalogL10n.servingSize(code, product);
        if (serv != null) nutBuf.write('सर्विंग आकार: $serv। ');
        if (n.caloriesPerServing != null) {
          nutBuf.write('ऊर्जा ${n.caloriesPerServing!.round()} कैलोरी। ');
        }
        if (n.carbsPerServingG != null) {
          nutBuf.write(
              'कार्बोहाइड्रेट ${_formatCleanNum(n.carbsPerServingG!)} ग्राम। ');
        }
        final sug = n.sugarPerServingG ?? n.sugarPer100G;
        if (sug != null) {
          nutBuf.write('कुल चीनी ${_formatCleanNum(sug)} ग्राम। ');
        }
        final sod = n.sodiumPerServingMg ?? n.sodiumPer100Mg;
        if (sod != null) {
          nutBuf.write('नमक या सोडियम ${sod.round()} मिलीग्राम। ');
        }
        if (n.proteinPerServingG != null) {
          nutBuf.write(
              'प्रोटीन ${_formatCleanNum(n.proteinPerServingG!)} ग्राम। ');
        }
        if (n.totalFatPerServingG != null) {
          nutBuf.write(
              'कुल वसा ${_formatCleanNum(n.totalFatPerServingG!)} ग्राम। ');
        }
        if (n.saturatedFatPerServingG != null) {
          nutBuf.write(
              'संतृप्त वसा ${_formatCleanNum(n.saturatedFatPerServingG!)} ग्राम। ');
        }
        if (n.fiberPerServingG != null) {
          nutBuf.write(
              'फाइबर ${_formatCleanNum(n.fiberPerServingG!)} ग्राम। ');
        }
        if (n.caffeinePerServingMg != null) {
          nutBuf.write(
              'कैफीन ${n.caffeinePerServingMg!.round()} मिलीग्राम। ');
        }
        if (analysis.nutritionInterpretation != null &&
            analysis.nutritionInterpretation!.isNotEmpty) {
          nutBuf.write('${analysis.nutritionInterpretation} ');
        }
        segments.add(_sanitizeForSpeech(code, nutBuf.toString()));
      }

      // Segment 5: ALL Ingredients
      if (ings.isNotEmpty || remainingRaw.isNotEmpty) {
        final ingBuf = StringBuffer('मुख्य सामग्री की जानकारी। ');
        for (final ing in ings) {
          ingBuf.write(
              '${JCCatalogL10n.ingredientName(code, ing)}: ${JCCatalogL10n.ingredientExplanation(code, ing)} ');
        }
        if (remainingRaw.isNotEmpty) {
          ingBuf.write('अतिरिक्त सामग्री: ${remainingRaw.join(', ')}। ');
        }
        segments.add(_sanitizeForSpeech(code, ingBuf.toString()));
      }

      // Segment 6
      final recBuf = StringBuffer('एआई सिफारिशें और अगले कदम। ');
      recBuf.write('${JCCatalogL10n.generalSummary(code, analysis.general)} ');
      final usage = JCCatalogL10n.productUsageGuidance(code, product);
      if (usage != null) {
        recBuf.write('उपयोग निर्देश: $usage ');
      }
      if (product.category == ProductCategory.medicines) {
        recBuf.write(
            'दवा चेतावनी: डॉक्टर या फार्मासिस्ट की सलाह के बिना दवा या खुराक न बदलें। ');
      } else if (product.category == ProductCategory.cosmetics ||
          product.category == ProductCategory.personalCare) {
        recBuf.write(
            'त्वचा देखभाल नोट: उपयोग से पहले पैच टेस्ट अवश्य करें। ');
      }
      if (analysis.suggestedActions.isNotEmpty) {
        recBuf.write('मुख्य सुझाव: ${analysis.suggestedActions.join('. ')}। ');
      }
      final qs = analysis.questionsForProfessional.isNotEmpty
          ? analysis.questionsForProfessional
          : JCCatalogL10n.recommendationQuestions(code, product, analysis);
      recBuf.write('डॉक्टर या विशेषज्ञ से पूछने योग्य प्रश्न: ${qs.join(' ')} ');
      recBuf.write(
          'यह केवल जानकारी के लिए है, चिकित्सा सलाह या निदान नहीं है।');
      segments.add(_sanitizeForSpeech(code, recBuf.toString()));

      return segments;
    }

    // English complete start-to-end segments
    final verdictEn = switch (level) {
      SafetyLevel.safe => 'Overall verdict: Suitable for your saved preferences.',
      SafetyLevel.caution => 'Overall verdict: Use with caution.',
      SafetyLevel.highConcern || SafetyLevel.critical =>
        'Alert: Not recommended for your current health profile.',
      SafetyLevel.incomplete =>
        'Note: Some label information is incomplete. Please verify the physical pack.',
    };

    final seg1En = StringBuffer(
      'JeevanCheck full product analysis. ${product.name}, by ${product.brand}. Category: ${product.category.label}. ${product.summary} $verdictEn Label clarity index is ${analysis.general.clarityScore} out of 100. ',
    );
    if (product.missingInformation.isNotEmpty) {
      seg1En.write(
        'Missing label fields: ${product.missingInformation.join(', ')}. ',
      );
    }
    segments.add(seg1En.toString().trim());

    final persEn = StringBuffer('Personalized health analysis. ');
    if (analysis.personalized.matchedAllergens.isNotEmpty) {
      persEn.write(
        'Allergen match alert: ${analysis.personalized.matchedAllergens.join(', ')}. ',
      );
    }
    if (analysis.personalized.findings.isEmpty) {
      persEn.write('${analysis.personalized.summary} ');
    } else {
      for (final f in analysis.personalized.findings) {
        persEn.write('${f.title}. ${f.explanation} ');
      }
    }
    segments.add(persEn.toString().trim());

    final genEn = StringBuffer('Key label takeaways. ');
    if (analysis.general.findings.isEmpty) {
      genEn.write('${analysis.general.summary} ');
    } else {
      for (final f in analysis.general.findings) {
        genEn.write('${f.title}. ${f.explanation} ');
      }
    }
    if (product.expiryInfo?.batchNumber != null) {
      genEn.write('Batch number: ${product.expiryInfo!.batchNumber}. ');
    }
    if (product.expiryInfo?.expiryDate != null) {
      genEn.write(
        'Expiry date: ${localizedShortDateByCode(code, product.expiryInfo!.expiryDate!)}. ',
      );
    }
    if (analysis.regulatory.status != RegulatoryStatusType.noActiveNotice) {
      genEn.write('${analysis.regulatory.note} ');
    }
    segments.add(genEn.toString().trim());

    if (n != null && n.hasAnyNutrition) {
      final nutEn = StringBuffer('Nutrition breakdown. ');
      if (n.servingSizeText != null) {
        nutEn.write('Serving size ${n.servingSizeText}. ');
      }
      if (n.caloriesPerServing != null) {
        nutEn.write('Calories ${n.caloriesPerServing!.round()}. ');
      }
      if (n.carbsPerServingG != null) {
        nutEn.write(
            'Carbohydrates ${_formatCleanNum(n.carbsPerServingG!)} grams. ');
      }
      final sug = n.sugarPerServingG ?? n.sugarPer100G;
      if (sug != null) {
        nutEn.write('Total sugar ${_formatCleanNum(sug)} grams. ');
      }
      final sod = n.sodiumPerServingMg ?? n.sodiumPer100Mg;
      if (sod != null) {
        nutEn.write('Sodium ${sod.round()} milligrams. ');
      }
      if (n.proteinPerServingG != null) {
        nutEn.write(
            'Protein ${_formatCleanNum(n.proteinPerServingG!)} grams. ');
      }
      if (n.totalFatPerServingG != null) {
        nutEn.write(
            'Total fat ${_formatCleanNum(n.totalFatPerServingG!)} grams. ');
      }
      if (n.saturatedFatPerServingG != null) {
        nutEn.write(
            'Saturated fat ${_formatCleanNum(n.saturatedFatPerServingG!)} grams. ');
      }
      if (n.fiberPerServingG != null) {
        nutEn.write(
            'Dietary fiber ${_formatCleanNum(n.fiberPerServingG!)} grams. ');
      }
      if (n.caffeinePerServingMg != null) {
        nutEn.write(
            'Caffeine ${n.caffeinePerServingMg!.round()} milligrams. ');
      }
      if (analysis.nutritionInterpretation != null &&
          analysis.nutritionInterpretation!.isNotEmpty) {
        nutEn.write('${analysis.nutritionInterpretation} ');
      }
      segments.add(nutEn.toString().trim());
    }

    if (ings.isNotEmpty || remainingRaw.isNotEmpty) {
      final ingEn = StringBuffer('Key ingredients explained. ');
      for (final ing in ings) {
        ingEn.write('${ing.name}: ${ing.simpleExplanation} ');
      }
      if (remainingRaw.isNotEmpty) {
        ingEn.write('Additional listed ingredients: ${remainingRaw.join(', ')}. ');
      }
      segments.add(ingEn.toString().trim());
    }

    final recEn = StringBuffer('AI recommendations and next steps. ');
    recEn.write('${analysis.general.summary} ');
    if (product.usageGuidance != null) {
      recEn.write('Usage guidance: ${product.usageGuidance} ');
    }
    if (product.category == ProductCategory.medicines) {
      recEn.write(
          'Never change prescribed medication or dosage without consulting a doctor or pharmacist. ');
    } else if (product.category == ProductCategory.cosmetics ||
        product.category == ProductCategory.personalCare) {
      recEn.write(
          'Consider a small patch test before full application on sensitive skin. ');
    }
    if (analysis.suggestedActions.isNotEmpty) {
      recEn.write('Suggested actions: ${analysis.suggestedActions.join('. ')}. ');
    }
    final qs = analysis.questionsForProfessional.isNotEmpty
        ? analysis.questionsForProfessional
        : JCCatalogL10n.recommendationQuestions(code, product, analysis);
    recEn.write('Questions for your healthcare professional: ${qs.join(' ')} ');
    recEn.write(
        'Informational only, not a medical diagnosis or safety guarantee.');
    segments.add(recEn.toString().trim());

    return segments;
  }

  /// Returns localized user-facing label for a [JCAppThemePalette].
  static String themePaletteName(
    BuildContext context,
    JCAppThemePalette palette,
  ) {
    final l10n = context.l10n;
    return switch (palette) {
      JCAppThemePalette.emerald => l10n.colorThemeEmerald,
      JCAppThemePalette.ocean => l10n.colorThemeOcean,
      JCAppThemePalette.royal => l10n.colorThemeRoyal,
      JCAppThemePalette.berry => l10n.colorThemeBerry,
      JCAppThemePalette.teal => l10n.colorThemeTeal,
      JCAppThemePalette.amber => l10n.colorThemeAmber,
    };
  }

  /// Generates a complete spoken script by joining [buildFullSpokenReportSegments].
  static String buildSpokenProductSummary({
    required String languageName,
    required Product product,
    required ProductAnalysisResult analysis,
    HealthProfile profile = const HealthProfile(),
  }) {
    return buildFullSpokenReportSegments(
      languageName: languageName,
      product: product,
      analysis: analysis,
      profile: profile,
    ).join(' ');
  }
}
