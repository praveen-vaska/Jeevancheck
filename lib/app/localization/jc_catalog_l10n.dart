import '../../mock_data/mock_ingredients.dart';
import '../../shared/models/analysis_models.dart';
import '../../shared/models/health_profile.dart';
import '../../shared/models/product_models.dart';
import '../../shared/models/user_and_alert_models.dart';

/// Complete Telugu (`te`) and Hindi (`hi`) domain catalog for products,
/// ingredients, risk-engine findings, safety alerts, and Q&A explanations.
abstract final class JCCatalogL10n {
  static String productName(String code, Product product) {
    if (code == 'te') {
      return _prodTe[product.id]?.name ?? product.name;
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.name ?? product.name;
    }
    return product.name;
  }

  /// Pronounceable product name for TTS (replaces ASCII symbols like 500mg / SPF 50+
  /// so Telugu/Hindi TTS reads cleanly without stuttering).
  static String speakableProductName(String code, Product product) {
    if (code == 'te') {
      return _prodTe[product.id]?.spokenName ??
          _prodTe[product.id]?.name ??
          product.name;
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.spokenName ??
          _prodHi[product.id]?.name ??
          product.name;
    }
    return product.name;
  }

  static String productBrand(String code, Product product) {
    if (code == 'te') {
      return _prodTe[product.id]?.brand ?? product.brand;
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.brand ?? product.brand;
    }
    return product.brand;
  }

  static String productSummary(String code, Product product) {
    if (code == 'te') {
      return _prodTe[product.id]?.summary ?? product.summary;
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.summary ?? product.summary;
    }
    return product.summary;
  }

  static String? productUsageGuidance(String code, Product product) {
    if (product.usageGuidance == null) return null;
    if (code == 'te') {
      return _prodTe[product.id]?.usage ?? product.usageGuidance;
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.usage ?? product.usageGuidance;
    }
    return product.usageGuidance;
  }

  static List<String> productMissingInfo(String code, Product product) {
    if (product.missingInformation.isEmpty) return const [];
    if (code == 'te') {
      return _prodTe[product.id]?.missing ??
          const [
            'లేబుల్ నుండి పోషక లేదా గడువు వివరాలు పూర్తిగా లభించలేదు.',
          ];
    }
    if (code == 'hi') {
      return _prodHi[product.id]?.missing ??
          const [
            'लेबल से पोषण या समाप्ति तिथि की पूरी जानकारी प्राप्त नहीं हुई।',
          ];
    }
    return product.missingInformation;
  }

  static String? servingSize(String code, Product product) {
    final raw = product.nutrition?.servingSizeText;
    if (raw == null) return null;
    if (code == 'te') return _prodTe[product.id]?.serving ?? raw;
    if (code == 'hi') return _prodHi[product.id]?.serving ?? raw;
    return raw;
  }

  static String dataSource(String code, Product product) {
    if (code == 'te') {
      if (product.verificationStatus == DataVerificationStatus.incomplete) {
        return 'కెమెరా ఓసీఆర్ స్కాన్ (ధృవీకరణ అవసరం)';
      }
      if (product.category == ProductCategory.medicines) {
        return 'జీవన్‌చెక్ మందుల నమూనా సమాచారం (డెమో)';
      }
      if (product.category == ProductCategory.cosmetics ||
          product.category == ProductCategory.personalCare) {
        return 'జీవన్‌చెక్ సౌందర్య ఉత్పత్తి డేటా (డెమో)';
      }
      return 'జీవన్‌చెక్ నమూనా లేబుల్ డేటాబేస్ (డెమో)';
    }
    if (code == 'hi') {
      if (product.verificationStatus == DataVerificationStatus.incomplete) {
        return 'कैमरा ओसीआर स्कैन (सत्यापन आवश्यक)';
      }
      if (product.category == ProductCategory.medicines) {
        return 'जीवनचेक दवा नमूना विवरण (डेमो)';
      }
      if (product.category == ProductCategory.cosmetics ||
          product.category == ProductCategory.personalCare) {
        return 'जीवनचेक कॉस्मेटिक नमूना डेटा (डेमो)';
      }
      return 'जीवनचेक नमूना लेबल डेटाबेस (डेमो)';
    }
    return product.dataSource;
  }

  static String ingredientName(String code, IngredientInfo ing) {
    if (code == 'te') return _ingTe[ing.id]?.name ?? ing.name;
    if (code == 'hi') return _ingHi[ing.id]?.name ?? ing.name;
    return ing.name;
  }

  static String ingredientPurpose(String code, IngredientInfo ing) {
    if (code == 'te') return _ingTe[ing.id]?.purpose ?? ing.purpose;
    if (code == 'hi') return _ingHi[ing.id]?.purpose ?? ing.purpose;
    return ing.purpose;
  }

  static String ingredientExplanation(String code, IngredientInfo ing) {
    if (code == 'te') return _ingTe[ing.id]?.explanation ?? ing.simpleExplanation;
    if (code == 'hi') return _ingHi[ing.id]?.explanation ?? ing.simpleExplanation;
    return ing.simpleExplanation;
  }

  static List<String> ingredientConcerns(String code, IngredientInfo ing) {
    if (code == 'te') return _ingTe[ing.id]?.concerns ?? ing.concerns;
    if (code == 'hi') return _ingHi[ing.id]?.concerns ?? ing.concerns;
    return ing.concerns;
  }

  static String ingredientGuidance(String code, IngredientInfo ing) {
    if (code == 'te') return _ingTe[ing.id]?.guidance ?? ing.detailedGuidance;
    if (code == 'hi') return _ingHi[ing.id]?.guidance ?? ing.detailedGuidance;
    return ing.detailedGuidance;
  }

  static String ingredientSource(String code, IngredientInfo ing) {
    if (code == 'te') {
      return _ingTe[ing.id]?.source ?? 'పోషకాహార మరియు పదార్థాల సూచన (డెమో)';
    }
    if (code == 'hi') {
      return _ingHi[ing.id]?.source ?? 'पोषण एवं सामग्री संदर्भ (डेमो)';
    }
    return ing.evidenceSource;
  }

  static String generalHeadline(String code, GeneralAssessment g) {
    if (code == 'te') {
      return switch (g.level) {
        SafetyLevel.safe => 'తక్కువ జాగ్రత్త అంశాలు మాత్రమే',
        SafetyLevel.caution => 'కొన్ని జాగ్రత్త అంశాలు గుర్తించబడ్డాయి',
        SafetyLevel.highConcern => 'అధిక పోషక / పదార్థ హెచ్చరికలు',
        SafetyLevel.critical => 'ముఖ్యమైన అలర్జీ / భద్రతా హెచ్చరిక',
        SafetyLevel.incomplete => 'లేబుల్ సమాచారం అసంపూర్తిగా ఉంది — తనిఖీ అవసరం',
      };
    }
    if (code == 'hi') {
      return switch (g.level) {
        SafetyLevel.safe => 'कम चिंता वाले संकेत',
        SafetyLevel.caution => 'मध्यम सावधानी के बिंदु मिले',
        SafetyLevel.highConcern => 'अधिक पोषण या सामग्री चेतावनी',
        SafetyLevel.critical => 'महत्वपूर्ण एलर्जी या सुरक्षा चेतावनी',
        SafetyLevel.incomplete => 'लेबल की जानकारी अधूरी है — जांच ज़रूरी है',
      };
    }
    return g.headline;
  }

  static String generalSummary(String code, GeneralAssessment g) {
    if (code == 'te') {
      if (!g.dataComplete) {
        return 'కొన్ని లేబుల్ వివరాలు అసంపూర్తిగా లేదా అస్పష్టంగా ఉన్నాయి. నిర్ణయం తీసుకునే ముందు అసలు ప్యాకెట్‌ను పరిశీలించండి.';
      }
      if (g.findings.isEmpty) {
        return 'జాబితాలోని పదార్థాలు మరియు పోషక విలువలు సాధారణ డెమో పరిమితులలో ఉన్నాయి.';
      }
      return 'నమూనా లేబుల్ ప్రమాణాల ఆధారంగా ${g.findings.length} సాధారణ గమనికలు గుర్తించబడ్డాయి.';
    }
    if (code == 'hi') {
      if (!g.dataComplete) {
        return 'लेबल के कुछ विवरण अधूरे या अस्पष्ट हैं। उपयोग से पहले असली पैकेट ध्यान से देखें।';
      }
      if (g.findings.isEmpty) {
        return 'सूचीबद्ध सामग्री और पोषण मान सामान्य डेमो सीमा के भीतर हैं।';
      }
      return 'नमूना लेबल मानकों के अनुसार ${g.findings.length} सामान्य बिंदु पहचाने गए हैं।';
    }
    return g.summary;
  }

  static String personalizedSummary(
    String code,
    PersonalizedAssessment p,
    HealthProfile profile,
  ) {
    if (code == 'te') {
      if (!profile.hasAnyConfiguredCondition) {
        return 'వ్యక్తిగత ఆరోగ్య ప్రాధాన్యతలు ఇంకా సెట్ చేయబడలేదు. మీ అలర్జీలు లేదా ఆరోగ్య స్థితులను హెల్త్ ప్రొఫైల్‌లో జోడించండి.';
      }
      if (p.findings.isEmpty) {
        return 'మీ ప్రస్తుత ఆరోగ్య ప్రొఫైల్ సెట్టింగ్‌లతో ఎలాంటి వ్యక్తిగత విరుద్ధ అంశాలు కనిపించలేదు.';
      }
      return 'మీ ఆరోగ్య ప్రొఫైల్ ప్రకారం ${p.findings.length} ముఖ్యమైన వ్యక్తిగత అంశాలు గుర్తించబడ్డాయి.';
    }
    if (code == 'hi') {
      if (!profile.hasAnyConfiguredCondition) {
        return 'अभी तक व्यक्तिगत स्वास्थ्य प्राथमिकताएँ सेट नहीं हैं। सटीक जांच के लिए हेल्थ प्रोफ़ाइल में अपनी एलर्जी या स्थिति जोड़ें।';
      }
      if (p.findings.isEmpty) {
        return 'आपकी वर्तमान हेल्थ प्रोफ़ाइल से कोई व्यक्तिगत टकराव नहीं मिला।';
      }
      return 'आपकी हेल्थ प्रोफ़ाइल के आधार पर ${p.findings.length} व्यक्तिगत ध्यान देने योग्य बिंदु मिले हैं।';
    }
    return p.summary;
  }

  static String findingTitle(
    String code,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
    HealthProfile? profile,
  }) {
    if (code == 'en') return f.title;
    final id = f.id;
    if (id.startsWith('incomplete_data_')) {
      return code == 'te'
          ? 'అసంపూర్ణ లేబుల్ లేదా ఓసీఆర్ సమాచారం'
          : 'अधूरा लेबल या ओसीआर डेटा';
    }
    if (id.startsWith('sugar_high_')) {
      return code == 'te' ? 'చక్కెర స్థాయి అధికంగా ఉంది' : 'चीनी की मात्रा अधिक है';
    }
    if (id.startsWith('sugar_caution_')) {
      return code == 'te' ? 'మోస్తరు కంటే ఎక్కువ చక్కెర' : 'मध्यम से अधिक चीनी';
    }
    if (id.startsWith('sodium_high_')) {
      return code == 'te' ? 'ఉప్పు (సోడియం) చాలా ఎక్కువగా ఉంది' : 'नमक (सोडियम) की मात्रा अधिक है';
    }
    if (id.startsWith('sodium_caution_')) {
      return code == 'te' ? 'ఉప్పు (సోడియం) కొంచెం ఎక్కువగా ఉంది' : 'सोडियम की मात्रा बढ़ी हुई है';
    }
    if (id.startsWith('satfat_high_')) {
      return code == 'te' ? 'అధిక సంతృప్త కొవ్వు (సాచురేటెడ్ ఫ్యాట్)' : 'अधिक संतृप्त वसा (सैचुरेटेड फैट)';
    }
    if (id.startsWith('satfat_caution_')) {
      return code == 'te' ? 'మోస్తరు సంతృప్త కొవ్వు' : 'मध्यम संतृप्त वसा';
    }
    if (id.startsWith('caffeine_')) {
      return code == 'te' ? 'అధిక కెఫీన్ శాతం' : 'कैफीन की उच्च मात्रा';
    }
    if (id.startsWith('ing_elevated_') || id.startsWith('ing_mod_')) {
      final ingId = id
          .replaceFirst('ing_elevated_', '')
          .replaceFirst('ing_mod_', '');
      final match = ingredients.where((e) => e.id == ingId).firstOrNull;
      final ingTitle =
          match != null ? ingredientName(code, match) : f.title.split(':').last.trim();
      if (id.startsWith('ing_elevated_')) {
        return code == 'te' ? 'ముఖ్యమైన పదార్థం: $ingTitle' : 'मुख्य सामग्री सावधानी: $ingTitle';
      }
      return code == 'te' ? 'పదార్థ గమనిక: $ingTitle' : 'सामग्री नोट: $ingTitle';
    }
    if (id.startsWith('otc_guidance_')) {
      return code == 'te' ? 'మందుల వినియోగ జాగ్రత్తలు' : 'ओटीसी दवा सावधानियां';
    }
    if (id.startsWith('claim_ctx_')) {
      final localizedClaim = product != null && product.claims.isNotEmpty
          ? claimText(code, product.id, product.claims.first.claimText)
          : '';
      return code == 'te'
          ? 'ప్రకటన వివరణ: "$localizedClaim"'
          : 'दावे का संदर्भ: "$localizedClaim"';
    }
    if (id.startsWith('allergen_')) {
      final raw = f.title.replaceFirst('Matched Sensitivity:', '').trim();
      final loc = _allergenName(code, raw);
      return code == 'te' ? 'అలర్జీ సరిపోలిక: $loc' : 'एलर्जी मिलान: $loc';
    }
    if (id.startsWith('diabetes_sugar_')) {
      return code == 'te'
          ? 'షుగర్ ప్రొఫైల్: 10 గ్రాముల కంటే ఎక్కువ చక్కెర'
          : 'मधुमेह प्रोफ़ाइल: 10 ग्राम से अधिक चीनी';
    }
    if (id.startsWith('bp_sodium_')) {
      return code == 'te'
          ? 'బీపీ ప్రొఫైల్: 500 మి.గ్రా కంటే ఎక్కువ ఉప్పు'
          : 'बीपी प्रोफ़ाइल: 500 मिग्रा से अधिक सोडियम';
    }
    if (id.startsWith('heart_satfat_')) {
      return code == 'te'
          ? 'గుండె / కొలెస్ట్రాల్ ప్రొఫైల్: సంతృప్త కొవ్వు'
          : 'हृदय / कोलेस्ट्रॉल प्रोफ़ाइल: संतृप्त वसा';
    }
    if (id.startsWith('pregnancy_note_')) {
      return code == 'te' ? 'గర్భధారణ / పాలిచ్చే తల్లుల సూచన' : 'गर्भावस्था / स्तनपान सावधानी';
    }
    if (id.startsWith('child_note_')) {
      return code == 'te' ? 'చిన్న పిల్లల వయసు గమనిక' : 'बच्चों के लिए आयु सावधानी';
    }
    if (id.startsWith('senior_med_')) {
      return code == 'te' ? 'పెద్దవారి మందుల పరస్పర చర్య గమనిక' : 'वरिष्ठ नागरिक दवा सावधानी';
    }
    if (id.startsWith('skin_note_')) {
      return code == 'te'
          ? 'సున్నిత చర్మం — ప్యాచ్ టెస్ట్ సూచన'
          : 'संवेदनशील त्वचा — पैच टेस्ट सुझाव';
    }
    if (id.startsWith('diet_animal_')) {
      return code == 'te' ? 'ఆహార ప్రాధాన్యత గమనిక' : 'आहार प्राथमिकता सूचना';
    }
    if (id.startsWith('diet_lowsugar_')) {
      return code == 'te' ? 'తక్కువ చక్కెర ప్రాధాన్యత గమనిక' : 'कम चीनी प्राथमिकता सूचना';
    }
    if (id.startsWith('diet_gluten_')) {
      return code == 'te' ? 'గ్లూటెన్-రహిత ప్రాధాన్యత గమనిక' : 'ग्लूटेन-मुक्त प्राथमिकता सूचना';
    }
    return f.title;
  }

  static String findingExplanation(
    String code,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
  }) {
    if (code == 'en') return f.explanation;
    final id = f.id;
    final n = product?.nutrition;
    final confPct = ((product?.ocrConfidence ?? 0.65) * 100).round();

    if (id.startsWith('incomplete_data_')) {
      return code == 'te'
          ? 'కొన్ని పోషక విలువలు లేదా పదార్థాల వివరాలు అస్పష్టంగా ఉన్నాయి (స్కాన్ స్పష్టత $confPct శాతం). దయచేసి ప్యాకెట్‌పై ఉన్న అసలు లేబుల్‌ను పరిశీలించండి.'
          : 'लेबल की कुछ जानकारी अधूरी या अस्पष्ट है (स्कैन स्पष्टता $confPct प्रतिशत)। कृपया असली पैकेट ध्यान से पढ़ें।';
    }
    if (id.startsWith('sugar_high_')) {
      final ref = n?.sugarPer100G ?? n?.sugarPerServingG ?? 0;
      return code == 'te'
          ? 'ఇందులో చక్కెర మోతాదు చాలా ఎక్కువగా ఉంది (${ref.toStringAsFixed(1)} గ్రాములు). తరచుగా అధిక చక్కెర పదార్థాలు తీసుకోవడం ఆరోగ్యానికి మంచిది కాదు.'
          : 'इसमें चीनी की मात्रा काफी अधिक है (${ref.toStringAsFixed(1)} ग्राम)। बार-बार अधिक चीनी का सेवन संतुलित आहार के अनुकूल नहीं है।';
    }
    if (id.startsWith('sugar_caution_')) {
      final ref = n?.sugarPer100G ?? n?.sugarPerServingG ?? 0;
      return code == 'te'
          ? 'చక్కెర మోతాదు సుమారు ${ref.toStringAsFixed(1)} గ్రాములుగా ఉంది. తీసుకునే పరిమాణాన్ని గమనించండి.'
          : 'इसमें चीनी लगभग ${ref.toStringAsFixed(1)} ग्राम है। मात्रा का ध्यान रखें।';
    }
    if (id.startsWith('sodium_high_')) {
      final ref = n?.sodiumPerServingMg ?? n?.sodiumPer100Mg ?? 0;
      return code == 'te'
          ? 'ఇందులో ఉప్పు శాతం (${ref.toStringAsFixed(0)} మిల్లీగ్రాములు) రోజువారీ పరిమితిలో పెద్ద భాగాన్ని పెంచుతుంది.'
          : 'इसमें सोडियम की मात्रा (${ref.toStringAsFixed(0)} मिलीग्राम) अधिक है, जो दैनिक नमक सेवन को बढ़ा सकती है।';
    }
    if (id.startsWith('sodium_caution_')) {
      final ref = n?.sodiumPerServingMg ?? n?.sodiumPer100Mg ?? 0;
      return code == 'te'
          ? 'సోడియం (${ref.toStringAsFixed(0)} మిల్లీగ్రాములు) మోస్తరు కంటే ఎక్కువగా ఉంది.'
          : 'सोडियम की मात्रा (${ref.toStringAsFixed(0)} मिलीग्राम) मध्यम सीमा से अधिक है।';
    }
    if (id.startsWith('satfat_high_')) {
      final ref = n?.saturatedFatPer100G ?? n?.saturatedFatPerServingG ?? 0;
      return code == 'te'
          ? 'సంతృప్త కొవ్వు (${ref.toStringAsFixed(1)} గ్రాములు) అధిక స్థాయిలో ఉంది.'
          : 'संतृप्त वसा (${ref.toStringAsFixed(1)} ग्राम) उच्च स्तर पर है।';
    }
    if (id.startsWith('satfat_caution_')) {
      final ref = n?.saturatedFatPer100G ?? n?.saturatedFatPerServingG ?? 0;
      return code == 'te'
          ? 'సంతృప్త కొవ్వు (${ref.toStringAsFixed(1)} గ్రాములు) మోస్తరు స్థాయి కంటే ఎక్కువగా ఉంది.'
          : 'संतृप्त वसा (${ref.toStringAsFixed(1)} ग्राम) मध्यम सीमा से ऊपर है।';
    }
    if (id.startsWith('caffeine_')) {
      final ref = n?.caffeinePerServingMg ?? 0;
      return code == 'te'
          ? 'ఒక సేవలో ${ref.toStringAsFixed(0)} మిల్లీగ్రాముల కెఫీన్ ఉంది. అధికంగా కెఫీన్ తీసుకోవడం మానుకోండి.'
          : 'प्रति सर्विंग में ${ref.toStringAsFixed(0)} मिलीग्राम कैफीन है। अधिक मात्रा में लेने से बचें।';
    }
    if (id.startsWith('ing_elevated_') || id.startsWith('ing_mod_')) {
      final ingId = id
          .replaceFirst('ing_elevated_', '')
          .replaceFirst('ing_mod_', '');
      final match = ingredients.where((e) => e.id == ingId).firstOrNull;
      if (match != null) return ingredientExplanation(code, match);
    }
    if (id.startsWith('otc_guidance_')) {
      return code == 'te'
          ? 'ఏ మందులైనా ప్యాకెట్‌పై ముద్రించిన మోతాదు ప్రకారమే తీసుకోవాలి. వైద్యుడు లేదా ఫార్మసిస్ట్ సలహా లేకుండా మోతాదు మార్చకండి.'
          : 'सभी दवाइयों में पैकेट पर लिखे निर्देशों का कड़ाई से पालन करें। डॉक्टर या फार्मासिस्ट की सलाह के बिना खुराक न बदलें।';
    }
    if (id.startsWith('claim_ctx_') && product != null && product.claims.isNotEmpty) {
      return claimNote(code, product.id, product.claims.first.contextNote);
    }
    if (id.startsWith('allergen_')) {
      final raw = f.supportingFact.replaceFirst('Profile allergy:', '').trim();
      final loc = _allergenName(code, raw);
      return code == 'te'
          ? 'ఈ ఉత్పత్తిలో మీ ప్రొఫైల్‌లోని "$loc" అలర్జీకి సంబంధించిన పదార్థం గుర్తించబడింది. తీవ్ర అలర్జీ ఉన్నవారు ప్యాకెట్‌పై పూర్తి వివరాలు చూసి వాడకుండా ఉండాలి.'
          : 'इस उत्पाद में आपकी प्रोफ़ाइल की "$loc" एलर्जी से जुड़ी सामग्री मिली है। पैकेट पर एलर्जी चेतावनी अवश्य देखें।';
    }
    if (id.startsWith('diabetes_sugar_')) {
      final ref = n?.sugarPerServingG ?? n?.sugarPer100G ?? 0;
      return code == 'te'
          ? 'ఇందులో ${ref.toStringAsFixed(1)} గ్రాముల చక్కెర ఉంది. ఇది షుగర్ ప్రొఫైల్ 10 గ్రాముల హెచ్చరిక పరిమితి కంటే ఎక్కువ. తగిన మోతాదు గురించి మీ వైద్యుడిని సంప్రదించండి.'
          : 'इसमें ${ref.toStringAsFixed(1)} ग्राम चीनी है, जो मधुमेह प्रोफ़ाइल की 10 ग्राम चेतावनी सीमा से अधिक है। सही मात्रा के लिए डॉक्टर से पूछें।';
    }
    if (id.startsWith('bp_sodium_')) {
      final ref = n?.sodiumPerServingMg ?? n?.sodiumPer100Mg ?? 0;
      return code == 'te'
          ? 'సోడియం పరిమాణం ${ref.toStringAsFixed(0)} మిల్లీగ్రాములుగా ఉంది. ఇది రక్తపోటు ప్రొఫైల్ 500 మిల్లీగ్రాముల హెచ్చరిక పరిమితి కంటే ఎక్కువ.'
          : 'सोडियम की मात्रा ${ref.toStringAsFixed(0)} मिलीग्राम है, जो ब्लड प्रेशर प्रोफ़ाइल की 500 मिलीग्राम सीमा से अधिक है।';
    }
    if (id.startsWith('heart_satfat_')) {
      final ref = n?.saturatedFatPer100G ?? n?.saturatedFatPerServingG ?? 0;
      return code == 'te'
          ? 'సంతృప్త కొవ్వు ${ref.toStringAsFixed(1)} గ్రాములుగా ఉంది. గుండె లేదా కొలెస్ట్రాల్ జాగ్రత్తలు తీసుకునేవారు తక్కువ కొవ్వు గల వాటిని ఎంచుకోవడం మంచిది.'
          : 'संतृप्त वसा ${ref.toStringAsFixed(1)} ग्राम है। हृदय या कोलेस्ट्रॉल की देखभाल के लिए कम संतृप्त वसा वाले विकल्प चुनना बेहतर होता है।';
    }
    if (id.startsWith('pregnancy_note_')) {
      return code == 'te'
          ? 'గర్భధారణ లేదా పాలిచ్చే సమయంలో వైద్యుడిని సంప్రదించి మాత్రమే వినియోగించాల్సిన పదార్థాలు లేదా క్రియాశీల అంశాలు ఇందులో ఉన్నాయి.'
          : 'इसमें ऐसे तत्व या सक्रिय औषधीय घटक हैं जिन्हें गर्भावस्था या स्तनपान के दौरान डॉक्टर की सलाह से ही लेना चाहिए।';
    }
    if (id.startsWith('child_note_')) {
      return code == 'te'
          ? 'చిన్న పిల్లలకు పెద్దల పర్యవేక్షణ లేకుండా ఇవ్వడానికి ఇది తగినది కాదు. వయసు మరియు మోతాదుపై వైద్యుడి సలహా తీసుకోండి.'
          : 'बिना डॉक्टर की सलाह के छोटे बच्चों को देने से पहले आयु और खुराक की जांच ज़रूर करें।';
    }
    if (id.startsWith('senior_med_')) {
      return code == 'te'
          ? 'ఇతర నిత్యం వాడే మందులతో ఒకేలాంటి క్రియాశీల పదార్థాలు లేదా పరస్పర చర్యలు ఉండకుండా తనిఖీ చేయండి.'
          : 'पहले से चल रही अन्य दवाइयों के साथ टकराव या एक जैसी सामग्री की जांच अवश्य करें।';
    }
    if (id.startsWith('skin_note_')) {
      return code == 'te'
          ? 'సున్నితమైన చర్మంపై చికాకు కలిగించే సువాసన లేదా క్రియాశీల పదార్థాలు ఉన్నాయి. ముందుగా చిన్న భాగంలో ప్యాచ్ టెస్ట్ చేయండి.'
          : 'इसमें संवेदनशील त्वचा को परेशान करने वाले घटक हो सकते हैं। पहले छोटी जगह पर पैच टेस्ट करें।';
    }
    if (id.startsWith('diet_animal_')) {
      return code == 'te'
          ? 'ఇందులో జంతు మూలాల నుండి వచ్చే అవకాశం ఉన్న పదార్థాలు గుర్తించబడ్డాయి. మీ ఆహార నియమానికి సరిపోతుందో తనిఖీ చేయండి.'
          : 'इसमें पशु-आधारित स्रोतों से प्राप्त होने वाली सामग्री हो सकती है। कृपया अपनी आहार पसंद के अनुसार जांचें।';
    }
    if (id.startsWith('diet_lowsugar_')) {
      return code == 'te'
          ? 'తక్కువ చక్కెర ఆహార ప్రాధాన్యతకు సంబంధించి చక్కెర పరిమాణం 10 గ్రాముల కంటే ఎక్కువగా ఉంది.'
          : 'कम चीनी वाली आहार पसंद के अनुसार इसमें चीनी 10 ग्राम से अधिक है।';
    }
    if (id.startsWith('diet_gluten_')) {
      return code == 'te'
          ? 'ఇందులో గోధుమ లేదా గ్లూటెన్ కలిగిన ధాన్యం ఉంది.'
          : 'इसमें गेहूं या ग्लूटेन युक्त अनाज शामिल है।';
    }
    return f.explanation;
  }

  static String findingSupportingFact(
    String code,
    RuleTriggerFinding f, {
    Product? product,
    List<IngredientInfo> ingredients = const [],
  }) {
    if (code == 'en') return f.supportingFact;
    final id = f.id;
    final n = product?.nutrition;
    if (id.startsWith('incomplete_data_') && product != null) {
      final missing = productMissingInfo(code, product);
      if (missing.isNotEmpty) return missing.join(' • ');
      return code == 'te'
          ? 'ఓసీఆర్ స్పష్టత ${(product.ocrConfidence * 100).round()}%'
          : 'ओसीआर स्पष्टता ${(product.ocrConfidence * 100).round()}%';
    }
    if (id.startsWith('sugar_high_') || id.startsWith('sugar_caution_')) {
      final val = n?.sugarPer100G ?? n?.sugarPerServingG ?? 0;
      return code == 'te'
          ? 'లేబుల్ విలువ: ${val.toStringAsFixed(1)} గ్రా. చక్కెర'
          : 'लेबल मान: ${val.toStringAsFixed(1)} ग्राम चीनी';
    }
    if (id.startsWith('sodium_high_') || id.startsWith('sodium_caution_')) {
      final val = n?.sodiumPerServingMg ?? n?.sodiumPer100Mg ?? 0;
      return code == 'te'
          ? 'లేబుల్ విలువ: ${val.toStringAsFixed(0)} మి.గ్రా సోడియం'
          : 'लेबल मान: ${val.toStringAsFixed(0)} मिग्रा सोडियम';
    }
    if (id.startsWith('satfat_high_') || id.startsWith('satfat_caution_')) {
      final val = n?.saturatedFatPer100G ?? n?.saturatedFatPerServingG ?? 0;
      return code == 'te'
          ? 'లేబుల్ విలువ: ${val.toStringAsFixed(1)} గ్రా. సంతృప్త కొవ్వు'
          : 'लेबल मान: ${val.toStringAsFixed(1)} ग्राम संतृप्त वसा';
    }
    if (id.startsWith('caffeine_')) {
      final val = n?.caffeinePerServingMg ?? 0;
      return code == 'te'
          ? 'కెఫీన్: ఒక్క సేవకు ${val.toStringAsFixed(0)} మి.గ్రా'
          : 'कैफीन: ${val.toStringAsFixed(0)} मिग्रा प्रति सर्विंग';
    }
    if (id.startsWith('ing_elevated_') || id.startsWith('ing_mod_')) {
      final ingId = id
          .replaceFirst('ing_elevated_', '')
          .replaceFirst('ing_mod_', '');
      final match = ingredients.where((e) => e.id == ingId).firstOrNull;
      if (match != null) {
        return id.startsWith('ing_mod_')
            ? (code == 'te'
                ? 'ఉపయోగం: ${ingredientPurpose(code, match)}'
                : 'उपयोग: ${ingredientPurpose(code, match)}')
            : ingredientConcerns(code, match).first;
      }
    }
    if (id.startsWith('otc_guidance_')) {
      return (product != null ? productUsageGuidance(code, product) : null) ??
          (code == 'te'
              ? 'ప్యాకెట్ కరపత్రంలోని మోతాదు సూచనలు చూడండి'
              : 'पैकेट पर लिखी खुराक तालिका देखें');
    }
    if (id.startsWith('claim_ctx_')) {
      return code == 'te'
          ? 'ముందు ప్రకటనతో పాటు వెనుక ఉన్న పదార్థాల జాబితా సరిపోల్చండి'
          : 'पैकेट के आगे के दावे और पीछे की सामग्री की तुलना करें';
    }
    if (id.startsWith('allergen_')) {
      final raw = f.supportingFact.replaceFirst('Profile allergy:', '').trim();
      return code == 'te'
          ? 'ప్రొఫైల్ అలర్జీ: ${_allergenName(code, raw)}'
          : 'प्रोफ़ाइल एलर्जी: ${_allergenName(code, raw)}';
    }
    if (id.startsWith('diabetes_sugar_')) {
      return code == 'te' ? 'షుగర్ ప్రొఫైల్ తనిఖీ' : 'मधुमेह प्रोफ़ाइल जांच';
    }
    if (id.startsWith('bp_sodium_')) {
      return code == 'te' ? 'రక్తపోటు ప్రొఫైల్ తనిఖీ' : 'रक्तचाप प्रोफ़ाइल जांच';
    }
    if (id.startsWith('heart_satfat_')) {
      return code == 'te'
          ? 'గుండె / కొలెస్ట్రాల్ ప్రొఫైల్ తనిఖీ'
          : 'हृदय / कोलेस्ट्रॉल प्रोफ़ाइल जांच';
    }
    if (id.startsWith('pregnancy_note_')) {
      return code == 'te'
          ? 'గర్భధారణ / తల్లి సంరక్షణ గమనిక'
          : 'गर्भावस्था देखभाल सक्रिय';
    }
    if (id.startsWith('child_note_') || id.startsWith('senior_med_')) {
      return code == 'te' ? 'వయసు సమూహ గమనిక' : 'आयु समूह जांच';
    }
    if (id.startsWith('skin_note_')) {
      return code == 'te'
          ? 'సున్నిత చర్మం ప్రొఫైల్ సక్రియంగా ఉంది'
          : 'संवेदनशील त्वचा प्रोफ़ाइल सक्रिय';
    }
    return code == 'te' ? 'ఆహార ప్రాధాన్యత తనిఖీ' : 'आहार प्राथमिकता जांच';
  }

  static String claimText(String code, String productId, String fallback) {
    if (code == 'te') return _prodTe[productId]?.claimText ?? fallback;
    if (code == 'hi') return _prodHi[productId]?.claimText ?? fallback;
    return fallback;
  }

  static String claimNote(String code, String productId, String fallback) {
    if (code == 'te') return _prodTe[productId]?.claimNote ?? fallback;
    if (code == 'hi') return _prodHi[productId]?.claimNote ?? fallback;
    return fallback;
  }

  static String regulatoryStatus(String code, RegulatoryStatusType status) {
    if (code == 'te') {
      return switch (status) {
        RegulatoryStatusType.noActiveNotice => 'ప్రస్తుత రీకాల్ నోటీసు లేదు (డెమో)',
        RegulatoryStatusType.advisoryWatch => 'అవగాహన సూచన (డెమో)',
        RegulatoryStatusType.simulatedRecall => 'నమూనా బ్యాచ్ రీకాల్ నోటీసు (డెమో)',
      };
    }
    if (code == 'hi') {
      return switch (status) {
        RegulatoryStatusType.noActiveNotice => 'कोई सक्रिय रिकॉल सूचना नहीं (डेमो)',
        RegulatoryStatusType.advisoryWatch => 'जागरूकता सलाह सक्रिय (डेमो)',
        RegulatoryStatusType.simulatedRecall => 'नमूना बैच रिकॉल सूचना (डेमो)',
      };
    }
    return status.label;
  }

  static String regulatoryNote(String code, RegulatoryAssessment reg) {
    if (code == 'te') {
      if (reg.status == RegulatoryStatusType.simulatedRecall) {
        return 'నమూనా ప్రదర్శన రీకాల్: బ్యాచ్ ${reg.affectedBatch ?? ''} కు డెమో నాణ్యత గమనిక చూపబడింది. ఇది నిజమైన బ్రాండ్ రీకాల్ కాదు.';
      }
      if (reg.status == RegulatoryStatusType.advisoryWatch) {
        return 'ఈ డెమో ఉత్పత్తికి అవగాహన సూచన ఉంది. లేబుల్ వివరాలను జాగ్రత్తగా చదవండి.';
      }
      return 'ఈ డెమో ఉత్పత్తిపై చురుకైన నమూనా రీకాల్ లేదు. ఎల్లప్పుడూ అధికారిక ప్రభుత్వ పోర్టల్‌లను చూడండి.';
    }
    if (code == 'hi') {
      if (reg.status == RegulatoryStatusType.simulatedRecall) {
        return 'नमूना रिकॉल सूचना: बैच ${reg.affectedBatch ?? ''} पर एक डेमो गुणवत्ता चेतावनी दर्ज है। यह वास्तविक ब्रांड रिकॉल नहीं है।';
      }
      if (reg.status == RegulatoryStatusType.advisoryWatch) {
        return 'इस डेमो उत्पाद के लिए जागरूकता सलाह दर्ज है। कृपया लेबल चेतावनी ध्यान से पढ़ें।';
      }
      return 'इस डेमो उत्पाद पर कोई सक्रिय रिकॉल नहीं है। वास्तविक सूचनाओं के लिए आधिकारिक पोर्टल देखें।';
    }
    return reg.note;
  }

  static String verificationLabel(String code, DataVerificationStatus status) {
    if (code == 'te') {
      return switch (status) {
        DataVerificationStatus.demoVerified => 'డెమో లేబుల్ ధృవీకృత డేటా',
        DataVerificationStatus.manufacturerDemo => 'తయారీదారు నమూనా సమాచారం',
        DataVerificationStatus.communityUnverified => 'వినియోగదారు సవరించిన లేబుల్ (అధృవీకృతం)',
        DataVerificationStatus.incomplete => 'అసంపూర్ణ లేబుల్ / ఓసీఆర్',
      };
    }
    if (code == 'hi') {
      return switch (status) {
        DataVerificationStatus.demoVerified => 'सत्यापित डेमो लेबल डेटा',
        DataVerificationStatus.manufacturerDemo => 'ब्रांड नमूना विवरण',
        DataVerificationStatus.communityUnverified => 'उपयोगकर्ता संपादित लेबल (असत्यापित)',
        DataVerificationStatus.incomplete => 'अधूरा लेबल / ओसीआर',
      };
    }
    return status.label;
  }

  static List<String> recommendationQuestions(
    String code,
    Product product,
    ProductAnalysisResult analysis,
  ) {
    final name = productName(code, product);
    final allergens = analysis.personalized.matchedAllergens
        .map((a) => _allergenName(code, a))
        .join(', ');
    if (code == 'te') {
      return [
        if (product.category == ProductCategory.medicines)
          'నేను ప్రస్తుతం వాడుతున్న మందులతో పాటు ఈ మందు మరియు మోతాదు సరిపోతుందా?'
        else if (analysis.personalized.matchedAllergens.isNotEmpty)
          'ఈ ప్యాకెట్‌లో $allergens అలర్జీకి సంబంధించిన క్రాస్-కాంటాక్ట్ ప్రమాదం ఉందా?'
        else
          'నా రోజువారీ చక్కెర మరియు ఉప్పు పరిమితులలో $name ఒక్క మోతాదు ఎలా సరిపోతుంది?',
        'నా ఆరోగ్య ప్రాధాన్యతలకు సరిపోయే తక్కువ చక్కెర లేదా సహజ ప్రత్యామ్నాయాలు ఏవి ఉన్నాయి?',
      ];
    }
    if (code == 'hi') {
      return [
        if (product.category == ProductCategory.medicines)
          'क्या यह सक्रिय दवा और इसकी ताकत मेरी चल रही दवाइयों के साथ सुरक्षित है?'
        else if (analysis.personalized.matchedAllergens.isNotEmpty)
          'क्या इस उत्पाद या फैक्ट्री में $allergens एलर्जी के संपर्क का जोखिम हो सकता है?'
        else
          'मेरी दैनिक चीनी और नमक की सीमा में $name की एक सर्विंग कितनी उपयुक्त है?',
        'क्या मेरी पसंद के अनुसार कम एडिटिव या बेहतर प्राकृतिक विकल्प उपलब्ध हैं?',
      ];
    }
    return [
      if (product.category == ProductCategory.medicines)
        'Is this active ingredient and strength appropriate alongside my current medications?'
      else if (analysis.personalized.matchedAllergens.isNotEmpty)
        'Does this product or facility carry cross-contact risk for ${analysis.personalized.matchedAllergens.join(', ')}?'
      else
        'How does a serving of ${product.name} fit into my daily sugar/sodium targets?',
      'Are there lower-additive or unflavored alternatives suited to my preferences?',
    ];
  }

  static String localizedAskAiAnswer({
    required String code,
    required Product product,
    required ProductAnalysisResult analysis,
    required HealthProfile profile,
    required String question,
    required String englishFallback,
  }) {
    if (code == 'en') return englishFallback;
    final q = question.toLowerCase();
    final name = productName(code, product);
    final n = product.nutrition;

    if (q.contains('sugar') ||
        q.contains('చక్కెర') ||
        q.contains('चीनी') ||
        q.contains('sweet')) {
      final s = n?.sugarPerServingG;
      final s100 = n?.sugarPer100G;
      if (s == null && s100 == null) {
        return code == 'te'
            ? '$name లేబుల్‌పై పూర్తి చక్కెర వివరాలు లేవు. ప్యాకెట్‌పై ఉన్న పోషక పట్టికను పరిశీలించండి.'
            : '$name के लेबल पर चीनी का पूरा विवरण उपलब्ध नहीं है। कृपया पैकेट की पोषण तालिका देखें।';
      }
      final valText = s != null
          ? (code == 'te'
              ? 'ఒక్క సేవలో ${s.toStringAsFixed(1)} గ్రాముల చక్కెర'
              : 'प्रति सर्विंग ${s.toStringAsFixed(1)} ग्राम चीनी')
          : (code == 'te'
              ? '100 గ్రాములలో ${s100!.toStringAsFixed(1)} గ్రాముల చక్కెర'
              : 'प्रति 100 ग्राम में ${s100!.toStringAsFixed(1)} ग्राम चीनी');
      final extra = profile.hasDiabetes
          ? (code == 'te'
              ? ' మీ ప్రొఫైల్‌లో షుగర్ జాగ్రత్త ఉన్నందున 10 గ్రాముల పరిమితితో పోల్చి వైద్యుడిని సంప్రదించండి.'
              : ' आपकी मधुमेह प्रोफ़ाइल सक्रिय होने के कारण 10 ग्राम सीमा से तुलना करें और डॉक्टर से पूछें।')
          : (code == 'te'
              ? ' ఇతర ఉత్పత్తులతో పోల్చి తక్కువ చక్కెర ఉన్నది ఎంచుకోండి.'
              : ' अन्य विकल्पों की तुलना करके कम चीनी वाला उत्पाद चुनें।');
      return code == 'te' ? '$name లో $valText ఉంది.$extra' : '$name में $valText है।$extra';
    }

    if (q.contains('allerg') ||
        q.contains('అలర్జీ') ||
        q.contains('एलर्जी')) {
      if (analysis.personalized.matchedAllergens.isNotEmpty) {
        final list = analysis.personalized.matchedAllergens
            .map((e) => _allergenName(code, e))
            .join(', ');
        return code == 'te'
            ? 'జాగ్రత్త: $name లో మీ ప్రొఫైల్ అలర్జీలు ($list) సరిపోలాయి. తీవ్ర అలర్జీ ఉంటే దీన్ని ఉపయోగించకండి.'
            : 'सावधान: $name में आपकी दर्ज एलर्जी ($list) का मिलान हुआ है। कृपया उपयोग से बचें।';
      }
      return code == 'te'
          ? 'మీ అలర్జీ జాబితాతో ప్రత్యక్ష సరిపోలిక లేదు, అయినా ప్యాకెట్ వెనుక అలర్జీ సమాచారం తప్పక చదవండి.'
          : 'आपकी दर्ज एलर्जी से सीधा मिलान नहीं मिला, फिर भी पैकेट पर एलर्जी बॉक्स अवश्य पढ़ें।';
    }

    if (q.contains('expir') ||
        q.contains('గడువు') ||
        q.contains('तारीख') ||
        q.contains('batch')) {
      final exp = product.expiryInfo;
      if (exp?.expiryDate == null) {
        return code == 'te'
            ? 'ఈ డెమో రికార్డులో గడువు తేదీ స్పష్టంగా లేదు. ప్యాకెట్‌పై ముద్రించిన తేదీని చూడండి.'
            : 'इस रिकॉर्ड में समाप्ति तिथि स्पष्ट नहीं मिली। कृपया पैकेट पर छपी तारीख जांचें।';
      }
      final d = exp!.expiryDate!;
      return code == 'te'
          ? 'నమోదైన గడువు తేదీ: ${d.day}-${d.month}-${d.year} (బ్యాచ్ ${exp.batchNumber ?? ''}). కొనుగోలు చేసే ముందు అసలు ప్యాక్‌ను పరిశీలించండి.'
          : 'दर्ज समाप्ति तिथि: ${d.day}-${d.month}-${d.year} (बैच ${exp.batchNumber ?? ''})। उपयोग से पहले पैकेट पर मुहर अवश्य जांचें।';
    }

    if (q.contains('additive') ||
        q.contains('ingredient') ||
        q.contains('పదార్థ') ||
        q.contains('सामग्री')) {
      final ings = MockIngredients.resolve(product.ingredientIds);
      if (ings.isEmpty) {
        return code == 'te'
            ? '$name లోని పదార్థాలు: ${product.rawIngredientLabels.join(', ')}.'
            : '$name की सामग्री: ${product.rawIngredientLabels.join(', ')}।';
      }
      final top = ings
          .take(2)
          .map((IngredientInfo i) => '${ingredientName(code, i)}: ${ingredientExplanation(code, i)}')
          .join(' ');
      return top;
    }

    return '${generalSummary(code, analysis.general)} ${personalizedSummary(code, analysis.personalized, profile)}';
  }

  static String alertTitle(String code, SafetyAlertItem alert) {
    if (code == 'te') return _alertTe[alert.id]?.title ?? alert.title;
    if (code == 'hi') return _alertHi[alert.id]?.title ?? alert.title;
    return alert.title;
  }

  static String alertDescription(String code, SafetyAlertItem alert) {
    if (code == 'te') return _alertTe[alert.id]?.desc ?? alert.description;
    if (code == 'hi') return _alertHi[alert.id]?.desc ?? alert.description;
    return alert.description;
  }

  static String alertSource(String code, SafetyAlertItem alert) {
    if (code == 'te') return _alertTe[alert.id]?.source ?? alert.source;
    if (code == 'hi') return _alertHi[alert.id]?.source ?? alert.source;
    return alert.source;
  }

  static String alertTypeLabel(String code, SafetyAlertType type) {
    if (code == 'te') {
      return switch (type) {
        SafetyAlertType.verifiedRecall => 'రీకాల్ హెచ్చరిక (డెమో)',
        SafetyAlertType.officialWarning => 'ముఖ్య సూచన (డెమో)',
        SafetyAlertType.savedProductUpdate => 'సేవ్ చేసిన ఉత్పత్తి గమనిక',
        SafetyAlertType.generalAwareness => 'సాధారణ అవగాహన',
        SafetyAlertType.appNotification => 'యాప్ అప్‌డేట్',
      };
    }
    if (code == 'hi') {
      return switch (type) {
        SafetyAlertType.verifiedRecall => 'रिकॉल सूचना (डेमो)',
        SafetyAlertType.officialWarning => 'सुरक्षा सलाह (डेमो)',
        SafetyAlertType.savedProductUpdate => 'सहेजे गए उत्पाद का अपडेट',
        SafetyAlertType.generalAwareness => 'सामान्य जागरूकता',
        SafetyAlertType.appNotification => 'ऐप अपडेट',
      };
    }
    return type.label;
  }

  static String allergenName(String code, String raw) => _allergenName(code, raw);

  static String _allergenName(String code, String raw) {
    final k = raw.trim().toLowerCase();
    if (code == 'te') {
      return switch (k) {
        'peanuts' || 'peanut' => 'వేరుశనగ',
        'tree nuts' || 'nuts' => 'గింజలు',
        'dairy' || 'milk' => 'పాలు / డెయిరీ',
        'lactose' || 'lactose intolerance' => 'లాక్టోజ్ (పాల చక్కెర)',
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
        'lactose' || 'lactose intolerance' => 'लैक्टोज़ (दूध शर्करा)',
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
}

class _ProdText {
  const _ProdText({
    required this.name,
    required this.brand,
    required this.summary,
    this.spokenName,
    this.serving,
    this.usage,
    this.missing,
    this.claimText,
    this.claimNote,
  });

  final String name;
  final String? spokenName;
  final String brand;
  final String summary;
  final String? serving;
  final String? usage;
  final List<String>? missing;
  final String? claimText;
  final String? claimNote;
}

class _IngText {
  const _IngText({
    required this.name,
    required this.purpose,
    required this.explanation,
    required this.concerns,
    required this.guidance,
    required this.source,
  });

  final String name;
  final String purpose;
  final String explanation;
  final List<String> concerns;
  final String guidance;
  final String source;
}

class _AlertText {
  const _AlertText({
    required this.title,
    required this.desc,
    required this.source,
  });

  final String title;
  final String desc;
  final String source;
}

const Map<String, _ProdText> _prodTe = {
  'prod_choc_01': _ProdText(
    name: 'వెల్వెట్‌క్రంచ్ మిల్క్ చాక్లెట్ బార్',
    brand: 'చోకోప్యూర్ (డెమో)',
    summary: 'క్రిస్పీ వేఫర్ ముక్కలు మరియు వేరుశనగ ఆనవాళ్లు ఉన్న మిల్క్ చాక్లెట్ బార్.',
    serving: '1 బార్ (45 గ్రా.)',
    claimText: 'తక్షణ శక్తికి మూలం',
    claimNote: 'ఇందులో ప్రధానంగా అధిక చక్కెర (100 గ్రాములకు 50 గ్రా.) మరియు కొవ్వు ఉన్నాయి.',
  ),
  'prod_bisc_02': _ProdText(
    name: 'గోల్డెన్‌వీట్ డైజెస్టివ్ బిస్కెట్లు',
    brand: 'గ్రెయిన్‌హార్వెస్ట్ (డెమో)',
    summary: 'గోధుమ పిండి, మోస్తరు తీపి మరియు పామోలిన్ నూనెతో తయారైన టీ బిస్కెట్లు.',
    serving: '3 బిస్కెట్లు (45 గ్రా.)',
    claimText: 'అధిక ఫైబర్ హోల్ గ్రెయిన్',
    claimNote: '54% గోధుమ పిండితో పాటు మైదా మరియు పామ్ ఆయిల్ కూడా ఉన్నాయి.',
  ),
  'prod_noodle_03': _ProdText(
    name: 'క్విక్‌బైట్ మసాలా ఇన్‌స్టంట్ నూడుల్స్',
    brand: 'నూడుల్‌క్రాఫ్ట్ (డెమో)',
    summary: 'మసాలా ప్యాకెట్‌తో 2 నిమిషాల్లో సిద్ధమయ్యే ఇన్‌స్టంట్ నూడుల్స్.',
    serving: '1 ప్యాకెట్ (70 గ్రా.)',
    claimText: 'అసలైన మసాలా రుచి',
    claimNote: 'మసాలాతో పాటు 840 మి.గ్రా సోడియం మరియు ఈ621 / ఈ102 సంకలనాలు ఉన్నాయి.',
  ),
  'prod_juice_04': _ProdText(
    name: 'సన్‌ఆర్చర్డ్ మిక్స్‌డ్ ఫ్రూట్ జ్యూస్',
    brand: 'ఆర్చర్డ్‌సిప్ (డెమో)',
    summary: 'సంరక్షణ పదార్థంతో తయారైన తీపి పండ్ల పానీయం ప్యాక్.',
    serving: '1 గ్లాసు (200 మి.లీ.)',
    claimText: '100% సహజమైన మంచితనం',
    claimNote: '18% పండ్ల రసంతో పాటు చక్కెర మరియు సోడియం బెంజోయేట్ (ఈ211) ఉన్నాయి.',
  ),
  'prod_cereal_05': _ProdText(
    name: 'హనీఓట్ మార్నింగ్ క్రంచ్ సీరియల్',
    brand: 'మార్నింగ్‌బౌల్ (డెమో)',
    summary: 'తేనెతో స్వల్పంగా తీపి చేసిన ఓట్స్ మరియు గోధుమ రేకుల అల్పాహారం.',
    serving: '1 గిన్నె (40 గ్రా.)',
  ),
  'prod_chips_06': _ProdText(
    name: 'క్రిస్ప్‌వేవ్ క్లాసిక్ ఉప్పు చిప్స్',
    brand: 'స్నాక్‌పీక్ (డెమో)',
    summary: 'సముద్రపు ఉప్పుతో వేయించిన పలుచని బంగాళాదుంప చిప్స్.',
    serving: '1 ప్యాకెట్ (50 గ్రా.)',
  ),
  'prod_trail_07': _ProdText(
    name: 'ఆర్టిసన్ ఆల్మండ్ ట్రయల్ మిక్స్ (అసంపూర్ణ స్కాన్ డెమో)',
    brand: 'న్యూట్రిక్రాఫ్ట్ (డెమో)',
    summary: 'వెనుక ముద్రణ మసకబారిన బాదం, బెర్రీలు మరియు వేరుశనగ మిశ్రమం.',
    serving: '30 గ్రా.',
    missing: [
      'మసకబారిన పట్టిక వల్ల 100 గ్రాములలో చక్కెర మరియు ఉప్పు వివరాలు లేవు',
      'ప్యాకెట్‌పై గడువు తేదీ స్పష్టంగా చదవలేకపోయాము',
    ],
  ),
  'prod_ors_08': _ProdText(
    name: 'హైడ్రాప్లస్ ఓఆర్‌ఎస్ పానీయం',
    brand: 'కేర్‌హైడ్రేట్ (డెమో)',
    summary: 'డీహైడ్రేషన్ సమయంలో ఎలక్ట్రోలైట్స్ మరియు గ్లూకోజ్ అందించే పానీయం.',
    serving: '1 సీసా (200 మి.లీ.)',
    usage: 'తెరిచిన 24 గంటల్లో చల్లగా ఉన్నప్పుడు తాగడం మంచిది.',
  ),
  'prod_cola_09': _ProdText(
    name: 'ఫిజ్‌పాప్ కోలా పానీయం',
    brand: 'ఫిజ్‌కో (డెమో)',
    summary: 'చక్కెర మరియు కెఫీన్ ఉన్న కార్బోనేటెడ్ కోలా శీతల పానీయం.',
    serving: '1 క్యాన్ (330 మి.లీ.)',
  ),
  'prod_energy_10': _ProdText(
    name: 'వోల్ట్‌రష్ ఎనర్జీ డ్రింక్',
    brand: 'వోల్ట్‌ల్యాబ్స్ (డెమో)',
    summary: 'అధిక కెఫీన్ మరియు టౌరిన్ కలిగిన ఎనర్జీ పానీయం.',
    serving: '1 క్యాన్ (250 మి.లీ.)',
    claimText: 'జీరో క్రాష్ ఫోకస్ ఫార్ములా',
    claimNote: '160 మి.గ్రా కెఫీన్ మరియు 28 గ్రా. చక్కెర ఉంది; పిల్లలు మరియు గర్భిణులకు సిఫార్సు చేయబడదు.',
  ),
  'prod_dairy_11': _ProdText(
    name: 'చోకోమాల్ట్ డైరీ షేక్',
    brand: 'డైరీడిలైట్ (డెమో)',
    summary: 'మాల్ట్ సారంతో కూడిన పాలు మరియు కోకో పానీయం.',
    serving: '1 సీసా (200 మి.లీ.)',
  ),
  'prod_syrup_12': _ProdText(
    name: 'సూత్‌ఎక్స్ పొడి దగ్గు సిరప్',
    brand: 'రిలీఫ్‌మెడ్ (డెమో)',
    summary: 'పొడి దగ్గు మరియు జలుబు ఉపశమనానికి ఉపయోగించే ఓటీసీ సిరప్ (100 మి.లీ.).',
    usage: 'పెద్దల మోతాదు కోసం కరపత్రం చూడండి. మత్తు కలగవచ్చు కనుక వాహనం నడపవద్దు. పిల్లలకు డాక్టర్ సలహా తీసుకోండి.',
  ),
  'prod_tab_13': _ProdText(
    name: 'పెయిన్‌ఈజ్ 500mg పారాసెటమాల్ టాబ్లెట్లు',
    spokenName: 'పెయిన్‌ఈజ్ 500 మిల్లీగ్రాముల పారాసెటమాల్ టాబ్లెట్లు',
    brand: 'కేర్‌ఫార్మా (డెమో)',
    summary: 'జ్వరం మరియు సాధారణ నొప్పి తగ్గింపుకు వాడే 500mg పారాసెటమాల్ స్ట్రిప్ (10 మాత్రలు).',
    usage: 'ముద్రించిన రోజువారీ గరిష్ట మోతాదు మించకండి. ఇతర పారాసెటమాల్ మందులతో కలిపి తీసుకోకండి.',
  ),
  'prod_antacid_14': _ProdText(
    name: 'డైజెస్ట్‌కామ్ యాంటాసిడ్ మింట్ సిరప్',
    brand: 'గ్యాస్ట్రోవెల్ (డెమో)',
    summary: 'అసిడిటీ మరియు కడుపు మంట నుండి ఉపశమనానికి వాడే మింట్ ద్రవ మందు.',
    serving: '10 మి.లీ. మోతాదు',
    usage: 'వాడే ముందు బాగా కదపండి. ఇతర మందులకు 2 గంటల వ్యవధి ఉంచండి.',
  ),
  'prod_gummy_15': _ProdText(
    name: 'విటాషీల్డ్ D3 + కాల్షియం గమ్మీస్',
    spokenName: 'విటాషీల్డ్ డి మూడు మరియు కాల్షియం గమ్మీస్',
    brand: 'న్యూట్రిమెడ్ (డెమో)',
    summary: 'పండ్ల రుచితో నమలదగిన విటమిన్ సప్లిమెంట్ గమ్మీస్.',
    serving: '2 గమ్మీస్ (6 గ్రా.)',
    usage: 'చిన్న పిల్లలకు అందుబాటులో లేకుండా ఉంచండి; ప్యాక్ మోతాదు పాటించండి.',
  ),
  'prod_sun_16': _ProdText(
    name: 'సన్‌గార్డ్ SPF 50+ సన్‌స్క్రీన్ లోషన్',
    spokenName: 'సన్‌గార్డ్ ఎస్‌పీఎఫ్ యాభై ప్లస్ సన్‌స్క్రీన్ లోషన్',
    brand: 'డెర్మాకేర్ (డెమో)',
    summary: 'ఎండ నుండి రక్షణ కోసం నీటి-నిరోధక హైబ్రిడ్ సన్‌స్క్రీన్ లోషన్.',
    usage: 'ఎండలో వెళ్ళే 15 నిమిషాల ముందు రాయండి; కళ్ళకు తగలకుండా జాగ్రత్త వహించండి.',
  ),
  'prod_moist_17': _ProdText(
    name: 'హైడ్రోసిల్క్ డైలీ బారియర్ మాయిశ్చరైజర్',
    brand: 'ప్యూర్‌స్కిన్ (డెమో)',
    summary: 'పొడి లేదా సున్నిత చర్మానికి సువాసన లేని సెరామైడ్ మరియు గ్లిజరిన్ క్రీమ్.',
    usage: 'సువాసన లేని ఫార్ములా; ముఖం మరియు శరీరానికి రోజువారీ తేమ కోసం అనుకూలం.',
  ),
  'prod_wash_18': _ProdText(
    name: 'క్లియర్‌ఫోమ్ సాలిసిలిక్ యాక్నే ఫేస్ వాష్',
    brand: 'గ్లోల్యాబ్ (డెమో)',
    summary: 'జిడ్డు మరియు మొటిమలు ఉన్న చర్మానికి బీహెచ్‌ఏ ఫోమింగ్ ఫేస్ వాష్.',
    usage: 'రోజుకు ఒకటి లేదా రెండు సార్లు వాడి తర్వాత మాయిశ్చరైజర్ మరియు సన్‌స్క్రీన్ రాయండి.',
  ),
  'prod_shampoo_19': _ProdText(
    name: 'సిల్కీరూట్ యాంటీ-డాండ్రఫ్ షాంపూ',
    brand: 'బొటానీహెయిర్ (డెమో)',
    summary: 'చుండ్రు నియంత్రణకు జింక్ పైరితియోన్ మరియు మెంతోల్ ఉన్న షాంపూ.',
    usage: 'తలపై మాత్రమే బాహ్య వినియోగానికి. కళ్ళలోకి వెళితే వెంటనే నీటితో కడగండి.',
  ),
  'prod_powder_20': _ProdText(
    name: 'సాఫ్ట్‌క్లౌడ్ బేబీ టాల్క్-ఫ్రీ పౌడర్',
    brand: 'లిటిల్‌కేర్ (డెమో)',
    summary: 'కార్న్‌స్టార్చ్ మరియు జింక్ ఆక్సైడ్ పౌడర్ (నమూనా బ్యాచ్ రీకాల్ డెమోతో).',
    usage: 'పిల్లల ముక్కు మరియు నోటికి దూరంగా ఉంచి రాయండి.',
  ),
};

const Map<String, _ProdText> _prodHi = {
  'prod_choc_01': _ProdText(
    name: 'वेल्वेटक्रंच मिल्क चॉकलेट बार',
    brand: 'चोकोप्योर (डेमो)',
    summary: 'कुरकुरे वेफर और मूंगफली के अंश वाली क्रीमी मिल्क चॉकलेट बार।',
    serving: '1 बार (45 ग्राम)',
    claimText: 'तुरंत ऊर्जा का स्रोत',
    claimNote: 'मुख्य रूप से अधिक चीनी (50 ग्राम प्रति 100 ग्राम) और वसा से ऊर्जा मिलती है।',
  ),
  'prod_bisc_02': _ProdText(
    name: 'गोल्डनव्हीट डाइजेस्टिव बिस्कुट',
    brand: 'ग्रेनहार्वेस्ट (डेमो)',
    summary: 'साबुत गेहूं के आटे, मध्यम मिठास और पामोलिन तेल से बने बेक्ड बिस्कुट।',
    serving: '3 बिस्कुट (45 ग्राम)',
    claimText: 'अधिक फाइबर वाला साबुत अनाज',
    claimNote: 'इसमें 54% साबुत गेहूं के साथ मैदा और पाम तेल भी शामिल है।',
  ),
  'prod_noodle_03': _ProdText(
    name: 'क्विकबाइट मसाला इंस्टेंट नूडल्स',
    brand: 'नूडलक्राफ्ट (डेमो)',
    summary: 'मसाला पाउच के साथ 2 मिनट में बनने वाले मसालेदार इंस्टेंट नूडल्स।',
    serving: '1 पैकेट (70 ग्राम)',
    claimText: 'असली मसालों का स्वाद',
    claimNote: 'मसालों के साथ इसमें 840 मिग्रा सोडियम और ई621 / ई102 एडिटिव भी हैं।',
  ),
  'prod_juice_04': _ProdText(
    name: 'सनऑर्चर्ड मिक्स्ड फ्रूट नेक्टर',
    brand: 'ऑर्चर्डसिप (डेमो)',
    summary: 'प्रिज़र्वेटिव और चीनी युक्त फलों का पेय।',
    serving: '1 गिलास (200 मिली)',
    claimText: '100% प्राकृतिक अच्छाई',
    claimNote: 'इसमें 18% फ्रूट कॉन्संट्रेट के साथ चीनी और प्रिज़र्वेटिव ई211 है।',
  ),
  'prod_cereal_05': _ProdText(
    name: 'हनीओट मॉर्निंग क्रंच सीरियल',
    brand: 'मॉर्निंगबाउल (डेमो)',
    summary: 'शहद की हल्की मिठास वाले भुने ओट्स और गेहूं के फ्लेक्स।',
    serving: '1 कटोरी (40 ग्राम)',
  ),
  'prod_chips_06': _ProdText(
    name: 'क्रिस्पवेव क्लासिक नमकीन चिप्स',
    brand: 'स्नैकपीक (डेमो)',
    summary: 'समुद्री नमक में तले हुए पतले आलू के चिप्स।',
    serving: '1 पैकेट (50 ग्राम)',
  ),
  'prod_trail_07': _ProdText(
    name: 'आर्टिसन आलमंड ट्रेल मिक्स (अधूरा स्कैन डेमो)',
    brand: 'न्यूट्रीक्राफ्ट (डेमो)',
    summary: 'धुंधले पिछले लेबल वाला भुने मेवे और बेरी का पैकेट।',
    serving: '30 ग्राम',
    missing: [
      'धुंधले लेबल के कारण प्रति 100 ग्राम चीनी और सोडियम की जानकारी उपलब्ध नहीं है',
      'पैकेट पर समाप्ति तिथि पढ़ी नहीं जा सकी',
    ],
  ),
  'prod_ors_08': _ProdText(
    name: 'हाइड्राप्लस ओरल रिहाइड्रेशन ड्रिंक',
    brand: 'केयरहाइड्रेट (डेमो)',
    summary: 'इलेक्ट्रोलाइट और ग्लूकोज वाला तुरंत पीने योग्य पेय।',
    serving: '1 बोतल (200 मिली)',
    usage: 'खोलने के बाद 24 घंटे के भीतर ठंडा पिएं।',
  ),
  'prod_cola_09': _ProdText(
    name: 'फ़िज़पॉप कोला स्पार्क',
    brand: 'फ़िज़को (डेमो)',
    summary: 'चीनी और कैफीन युक्त कार्बोनेटेड कोला पेय।',
    serving: '1 कैन (330 मिली)',
  ),
  'prod_energy_10': _ProdText(
    name: 'वोल्ट्रश एक्सट्रीम एनर्जी ड्रिंक',
    brand: 'वोल्टलैब्स (डेमो)',
    summary: 'उच्च कैफीन और टॉरीन युक्त एनर्जी पेय।',
    serving: '1 कैन (250 मिली)',
    claimText: 'ज़ीरो क्रैश फ़ोकस फ़ॉर्मूला',
    claimNote: 'इसमें 160 मिग्रा कैफीन और 28 ग्राम चीनी है; बच्चों और गर्भावस्था में उपयुक्त नहीं।',
  ),
  'prod_dairy_11': _ProdText(
    name: 'चोकोमाल्ट डेयरी शेक',
    brand: 'डेयरीडिलाइट (डेमो)',
    summary: 'माल्ट अर्क और कोको वाला दूध पेय।',
    serving: '1 बोतल (200 मिली)',
  ),
  'prod_syrup_12': _ProdText(
    name: 'सूथएक्स सूखी खांसी का सिरप',
    brand: 'रिलीफमेड (डेमो)',
    summary: 'सूखी खांसी और एलर्जी के लिए ओटीसी सिरप (100 मिली)।',
    usage: 'खुराक के लिए पैकेट देखें। सुस्ती आ सकती है इसलिए वाहन न चलाएं। बच्चों के लिए डॉक्टर से पूछें।',
  ),
  'prod_tab_13': _ProdText(
    name: 'पेनईज़ 500mg पैरासिटामोल टैबलेट',
    spokenName: 'पेनईज़ पांच सौ मिलीग्राम पैरासिटामोल टैबलेट',
    brand: 'केयरफार्मा (डेमो)',
    summary: 'बुखार और दर्द से राहत के लिए 500mg पैरासिटामोल की 10 गोलियों की पट्टी।',
    usage: 'दैनिक अधिकतम सीमा से अधिक न लें। पैरासिटामोल वाली अन्य दवाइयों के साथ न मिलाएं।',
  ),
  'prod_antacid_14': _ProdText(
    name: 'डाइजेस्टकॉम एंटासिड मिंट सिरप',
    brand: 'गैस्ट्रोवेल (डेमो)',
    summary: 'एसिडिटी और सीने की जलन से राहत के लिए पुदीने के स्वाद वाला तरल एंटासिड।',
    serving: '10 मिली खुराक',
    usage: 'उपयोग से पहले बोतल अच्छे से हिलाएं। अन्य दवाइयों से 2 घंटे का अंतर रखें।',
  ),
  'prod_gummy_15': _ProdText(
    name: 'वीटाशील्ड D3 + कैल्शियम गमीज़',
    spokenName: 'वीटाशील्ड डी तीन और कैल्शियम गमीज़',
    brand: 'न्यूट्रीमेड (डेमो)',
    summary: 'फलों के स्वाद वाली चबाने योग्य विटामिन सप्लीमेंट गमीज़।',
    serving: '2 गमीज़ (6 ग्राम)',
    usage: 'बच्चों की पहुंच से दूर रखें; लेबल पर लिखी खुराक का पालन करें।',
  ),
  'prod_sun_16': _ProdText(
    name: 'सनगार्ड SPF 50+ ब्रॉड स्पेक्ट्रम लोशन',
    spokenName: 'सनगार्ड एस पी एफ पचास प्लस सनस्क्रीन लोशन',
    brand: 'डर्माकेयर (डेमो)',
    summary: 'धूप और यूवी किरणों से बचाव के लिए जल-प्रतिरोधी सनस्क्रीन लोशन।',
    usage: 'धूप में निकलने से 15 मिनट पहले लगाएं; आंखों से दूर रखें।',
  ),
  'prod_moist_17': _ProdText(
    name: 'हाइड्रोसिल्क डेली बैरियर मॉइस्चराइज़र',
    brand: 'प्योरस्किन (डेमो)',
    summary: 'रूखी और संवेदनशील त्वचा के लिए खुशबू-रहित सेरामाइड और ग्लिसरीन क्रीम।',
    usage: 'खुशबू-रहित फ़ॉर्मूला; चेहरे और शरीर की रोज़ाना नमी के लिए उपयुक्त।',
  ),
  'prod_wash_18': _ProdText(
    name: 'क्लियरफोम सैलिसिलिक एक्ने फेस वॉश',
    brand: 'ग्लोलैब (डेमो)',
    summary: 'तैलीय और मुंहासों वाली त्वचा के लिए बीएचए फोमिंग फेस क्लींजर।',
    usage: 'दिन में एक या दो बार उपयोग करें; बाद में मॉइस्चराइज़र और सनस्क्रीन लगाएं।',
  ),
  'prod_shampoo_19': _ProdText(
    name: 'सिल्कीरूट एंटी-डैंड्रफ शैम्पू',
    brand: 'बॉटनीहेयर (डेमो)',
    summary: 'रूसी नियंत्रण के लिए जिंक पायरिथियोन और मेंथॉल युक्त शैम्पू।',
    usage: 'केवल सिर की त्वचा के बाहरी उपयोग के लिए। आंखों में जाने पर तुरंत पानी से धोएं।',
  ),
  'prod_powder_20': _ProdText(
    name: 'सॉफ्टक्लाउड बेबी टैल्क-फ्री पाउडर',
    brand: 'लिटिलकेयर (डेमो)',
    summary: 'कॉर्नस्टार्च और जिंक ऑक्साइड पाउडर (नकली बैच रिकॉल डेमो सहित)।',
    usage: 'लगाते समय बच्चे की नाक और मुंह से दूर रखें।',
  ),
};

const Map<String, _IngText> _ingTe = {
  'cane_sugar': _IngText(
    name: 'శుద్ధి చేసిన చెరకు చక్కెర',
    purpose: 'తీపి మరియు రుచిని పెంచేది',
    explanation: 'వెంటనే శక్తిని మరియు తీపిని ఇచ్చే సాధారణ చక్కెర.',
    concerns: [
      'ఎక్కువగా తీసుకోవడం వల్ల రోజువారీ అదనపు చక్కెర భారం పెరుగుతుంది.',
      'మధుమేహం ఉన్నవారు దీనిని జాగ్రత్తగా గమనించాలి.',
    ],
    guidance: 'అదనపు చక్కెరలు ఫైబర్ లేకుండా శక్తిని ఇస్తాయి. 100 గ్రాములలో ఎంత చక్కెర ఉందో పోల్చి చూడండి.',
    source: 'సాధారణ పోషకాహార సూచన (డెమో)',
  ),
  'milk_solids': _IngText(
    name: 'పాల ఘనపదార్థాలు & వే',
    purpose: 'క్రీమీ రుచి మరియు ప్రోటీన్',
    explanation: 'ఆవు పాల నుండి తయారైన పాల ప్రోటీన్లు మరియు పాల చక్కెర.',
    concerns: ['పాల అలర్జీ లేదా లాక్టోస్ అసహనం ఉన్నవారికి ప్రధాన అలర్జీ కారకం.'],
    guidance: 'తీవ్రమైన పాల అలర్జీ ఉంటే ప్యాకెట్‌పై అలర్జీ హెచ్చరికలను తనిఖీ చేయండి.',
    source: 'ఆహార అలర్జీ లేబులింగ్ గైడ్ (డెమో)',
  ),
  'soy_lecithin': _IngText(
    name: 'సోయా లెసిథిన్ (E322)',
    purpose: 'ఎమల్సిఫైయర్ (కలిపే పదార్థం)',
    explanation: 'కొవ్వులు సమానంగా కలిసి ఉండేందుకు సోయాబీన్స్ నుండి తయారుచేసిన పదార్థం.',
    concerns: ['సోయా నుండి తయారవుతుంది; సోయా అలర్జీ ఉన్నవారు గమనించాలి.'],
    guidance: 'చాక్లెట్లు మరియు బిస్కెట్లలో కొద్ది మోతాదులో విస్తృతంగా ఉపయోగిస్తారు.',
    source: 'కోడెక్స్ ఆహార సంకలన సూచన (డెమో)',
  ),
  'palm_oil': _IngText(
    name: 'రిఫైన్డ్ పామోలిన్ / పామ్ ఆయిల్',
    purpose: 'కరకరలాడే గుణం మరియు నిల్వ సామర్థ్యం',
    explanation: 'గది ఉష్ణోగ్రత వద్ద స్థిరంగా ఉండి, సంతృప్త కొవ్వులు ఎక్కువగా ఉండే వంట నూనె.',
    concerns: ['ఇతర నూనెలతో పోలిస్తే ఇందులో సంతృప్త కొవ్వు ఎక్కువగా ఉంటుంది.'],
    guidance: 'ప్యాకెట్ వెనుక ఉన్న సంతృప్త కొవ్వు విలువను పరిశీలించండి.',
    source: 'కొవ్వు పదార్థాల మార్గదర్శి (డెమో)',
  ),
  'whole_wheat': _IngText(
    name: 'సంపూర్ణ గోధుమ పిండి',
    purpose: 'ప్రధాన ధాన్యం మరియు ఫైబర్',
    explanation: 'ఊకతో సహా పూర్తి గోధుమ గింజతో ఆడించిన పిండి.',
    concerns: ['ఇందులో గ్లూటెన్ ఉంటుంది; గోధుమ అలర్జీ ఉన్నవారు వాడరాదు.'],
    guidance: 'మైదా కంటే ఎక్కువ పీచు (ఫైబర్) అందిస్తుంది, కానీ గ్లూటెన్ లేని ఆహారానికి పనికిరాదు.',
    source: 'ధాన్య లేబులింగ్ ప్రమాణం (డెమో)',
  ),
  'refined_wheat': _IngText(
    name: 'శుద్ధి చేసిన గోధుమ పిండి (మైదా)',
    purpose: 'మృదువైన ఆకృతి మరియు క్రంచ్',
    explanation: 'ఊకను తొలగించి మెత్తగా ఆడించిన గోధుమ పిండి.',
    concerns: ['సంపూర్ణ గోధుమ కంటే ఫైబర్ తక్కువగా ఉంటుంది మరియు గ్లూటెన్ కలిగి ఉంటుంది.'],
    guidance: 'వేగంగా జీర్ణమవుతుంది; కూరగాయలు లేదా ప్రోటీన్‌తో కలిపి తినడం మంచిది.',
    source: 'పోషకాహార సూచన (డెమో)',
  ),
  'msg_e621': _IngText(
    name: 'మోనోసోడియం గ్లూటమేట్ (E621)',
    purpose: 'రుచి పెంచే పదార్థం',
    explanation: 'మసాలా దినుసులు మరియు సూప్‌లలో రుచిని పెంచడానికి వాడే పదార్థం.',
    concerns: ['ప్యాకేజ్ చేసిన ఆహారంలో మొత్తం ఉప్పు పరిమాణాన్ని పెంచుతుంది.'],
    guidance: 'మొత్తం సోడియం విలువను పోషక పట్టికలో తనిఖీ చేయండి.',
    source: 'ఆహార సంకలన మోనోగ్రాఫ్ (డెమో)',
  ),
  'tartrazine_e102': _IngText(
    name: 'టార్ట్రాజైన్ పసుపు రంగు (E102)',
    purpose: 'కృత్రిమ ఆహార రంగు',
    explanation: 'ఆహారానికి ప్రకాశవంతమైన పసుపు రంగును ఇచ్చే సింథటిక్ రంగు.',
    concerns: [
      'పిల్లల స్నాక్స్‌లో కృత్రిమ రంగులపై ప్రత్యేక శ్రద్ధ వహించాలని నిపుణులు సూచిస్తారు.',
      'ఆస్పిరిన్ అలర్జీ ఉన్న కొందరికి సున్నితత్వం రావచ్చు.',
    ],
    guidance: 'పిల్లలకు స్నాక్స్ ఎంచుకునేటప్పుడు పసుపు వంటి సహజ రంగులు ఉన్న వాటిని చూడండి.',
    source: 'సంకలన లేబులింగ్ సమీక్ష (డెమో)',
  ),
  'sodium_benzoate': _IngText(
    name: 'సోడియం బెంజోయేట్ (E211)',
    purpose: 'సూక్ష్మజీవుల నిరోధక సంరక్షణకారి',
    explanation: 'పానీయాలు మరియు సిరప్‌లు త్వరగా చెడిపోకుండా కాపాడే ప్రిజర్వేటివ్.',
    concerns: ['రోజువారీ వినియోగాన్ని మితంగా ఉంచండి; పానీయాలను అధిక వేడి వద్ద నిల్వ చేయవద్దు.'],
    guidance: 'పండ్ల రసాలను ఎండ తగలకుండా చల్లని ప్రదేశంలో ఉంచండి.',
    source: 'సంరక్షణకారి భద్రతా సారాంశం (డెమో)',
  ),
  'peanut_traces': _IngText(
    name: 'వేయించిన వేరుశనగ',
    purpose: 'ప్రోటీన్ మరియు కరకరలాడే రుచి',
    explanation: 'ప్రోటీన్ అధికంగా ఉన్నప్పటికీ, కొందరిలో తీవ్రమైన అలర్జీని కలిగించే పప్పు.',
    concerns: ['తీవ్ర అలర్జీ ప్రతిచర్యలకు సాధారణ కారణం.'],
    guidance: 'పిల్లలకు లేదా అలర్జీ ఉన్నవారికి ఇచ్చే ముందు ప్యాక్‌పై అలర్జీ హెచ్చరికను చూసుకోండి.',
    source: 'అలర్జీ ప్రకటన ప్రమాణం (డెమో)',
  ),
  'electrolytes': _IngText(
    name: 'సోడియం సిట్రేట్ & పొటాషియం క్లోరైడ్',
    purpose: 'లవణాల భర్తీ (ఎలక్ట్రోలైట్స్)',
    explanation: 'నీరసం లేదా డీహైడ్రేషన్ సమయంలో శరీరం నీటిని గ్రహించడానికి సహాయపడే లవణాలు.',
    concerns: ['ఉప్పు లేదా పొటాషియం పరిమితి ఉన్న రోగులు వైద్యుడిని సంప్రదించాలి.'],
    guidance: 'ఎండ లేదా నీటి కొరత సమయంలో సూచించిన విధంగా ఉపయోగించవచ్చు.',
    source: 'ఓఆర్‌ఎస్ ఫార్ములేషన్ సూచన (డెమో)',
  ),
  'phosphoric_acid': _IngText(
    name: 'ఫాస్ఫోరిక్ ఆమ్లం (E338)',
    purpose: 'ఆమ్లత్వ నియంత్రకం',
    explanation: 'కోలా పానీయాలకు పుల్లని చురుకైన రుచిని ఇచ్చే ఆమ్లం.',
    concerns: ['తరచుగా తాగడం వల్ల దంతాల పైపొర (ఎనామెల్) దెబ్బతినవచ్చు.'],
    guidance: 'సోడా తాగిన తర్వాత సాధారణ నీటితో నోరు పుక్కిలించండి.',
    source: 'దంత & ఆహార సూచన (డెమో)',
  ),
  'caffeine': _IngText(
    name: 'కెఫీన్',
    purpose: 'ఉత్తేజపరిచే పదార్థం',
    explanation: 'తాత్కాలికంగా అలసటను తగ్గించి చురుకుదనం కలిగించే పదార్థం.',
    concerns: [
      'గుండె వేగం లేదా రక్తపోటును తాత్కాలికంగా పెంచవచ్చు మరియు నిద్రకు ఆటంకం కలిగించవచ్చు.',
      'చిన్న పిల్లలకు పనికిరాదు; గర్భిణులు తక్కువగా తీసుకోవాలి.',
    ],
    guidance: 'ఒకేసారి ఎక్కువ కెఫీన్ పానీయాలు తీసుకోకండి.',
    source: 'ఉత్తేజక వినియోగ సలహా (డెమో)',
  ),
  'carrageenan': _IngText(
    name: 'కారగీనన్ (E407)',
    purpose: 'స్టెబిలైజర్ మరియు చిక్కదనం పెంచేది',
    explanation: 'కోకో మరియు పాలు విడిపోకుండా ఒకేలా ఉంచే సముద్రపు నాచు పదార్థం.',
    concerns: ['సున్నితమైన జీర్ణవ్యవస్థ ఉన్న కొందరిలో స్వల్ప ఉబ్బరం కలగవచ్చు.'],
    guidance: 'ఫ్లేవర్డ్ మిల్క్ ప్యాక్‌లలో సాధారణంగా ఉపయోగిస్తారు.',
    source: 'ఆహార సంకలన సూచన (డెమో)',
  ),
  'dextromethorphan': _IngText(
    name: 'డెక్స్ట్రోమెథార్ఫాన్ (దగ్గు నిరోధకం)',
    purpose: 'దగ్గును తగ్గించే క్రియాశీల మందు',
    explanation: 'పొడి దగ్గు ఉధృతిని తగ్గించడానికి సహాయపడే ఔషధ పదార్థం.',
    concerns: [
      'డాక్టర్ సలహా లేకుండా చిన్న పిల్లలకు ఇవ్వరాదు.',
      'కొన్ని మానసిక ఆరోగ్య మందులతో పరస్పర చర్య జరపవచ్చు.',
    ],
    guidance: 'మందుతో ఇచ్చిన కొలత కప్పుతో మాత్రమే మోతాదు కొలవండి.',
    source: 'ఓటీసీ ఔషధ సారాంశం (డెమో)',
  ),
  'chlorpheniramine': _IngText(
    name: 'క్లోర్‌ఫెనిరమైన్ మాలియేట్',
    purpose: 'యాంటీహిస్టామైన్ (అలర్జీ తగ్గింపు)',
    explanation: 'ముక్కు కారడం మరియు తుమ్ములను తగ్గించే మందు.',
    concerns: ['దీనివల్ల నిద్ర లేదా మత్తు రావచ్చు; తీసుకున్న తర్వాత డ్రైవింగ్ చేయవద్దు.'],
    guidance: 'ఇతర జలుబు మందులతో కలిపి రెండుసార్లు వేసుకోకుండా చూసుకోండి.',
    source: 'ఓటీసీ ఔషధ సారాంశం (డెమో)',
  ),
  'paracetamol': _IngText(
    name: 'పారాసెటమాల్ (500 మి.గ్రా)',
    purpose: 'జ్వరం మరియు నొప్పి నివారిణి',
    explanation: 'జ్వరం మరియు సాధారణ శరీర నొప్పులను తగ్గించడానికి విస్తృతంగా వాడే మందు.',
    concerns: ['రోజువారీ గరిష్ట పరిమితి మించితే కాలేయంపై ఒత్తిడి పెరుగుతుంది.'],
    guidance: 'ఇతర జలుబు/నొప్పి మందులలో పారాసెటమాల్ ఉందో లేదో గమనించండి.',
    source: 'అవసరమైన మందుల మార్గదర్శి (డెమో)',
  ),
  'gelatin': _IngText(
    name: 'జెలటిన్ (జెల్లింగ్ ఏజెంట్)',
    purpose: 'గమ్మీ ఆకృతినిచ్చే పదార్థం',
    explanation: 'సాధారణంగా జంతు కొల్లాజెన్ నుండి తయారయ్యే జెల్ పదార్థం.',
    concerns: ['మొక్కల ఆధారిత పెక్టిన్ అని రాయకపోతే శాకాహారానికి సరిపోదు.'],
    guidance: 'శాకాహార ప్రత్యామ్నాయాల కోసం పెక్టిన్ ఉన్న వాటిని చూడండి.',
    source: 'ఔషధ సహాయక పదార్థ సూచన (డెమో)',
  ),
  'oxybenzone': _IngText(
    name: 'ఆక్సిబెంజోన్ (రసాయన యూవీ ఫిల్టర్)',
    purpose: 'ఎండ కిరణాల నిరోధకం',
    explanation: 'సన్‌స్క్రీన్‌లలో అతినీలలోహిత కిరణాలను అడ్డుకోవడానికి వాడే రసాయనం.',
    concerns: [
      'సున్నిత చర్మం లేదా కళ్ళలో మంట కలిగించవచ్చు.',
      'గర్భధారణ సమయంలో జింక్ ఆక్సైడ్ వంటి మినరల్ సన్‌స్క్రీన్‌లు ఎక్కువగా సిఫార్సు చేస్తారు.',
    ],
    guidance: 'మంట లేదా ఎరుపు కనిపిస్తే మినరల్ సన్‌స్క్రీన్‌కి మారండి.',
    source: 'సౌందర్య పదార్థ భద్రతా సమీక్ష (డెమో)',
  ),
  'parfum': _IngText(
    name: 'సువాసన / పర్ఫ్యూమ్',
    purpose: 'మంచి వాసన కోసం',
    explanation: 'ఉత్పత్తికి ఆహ్లాదకరమైన సువాసనను ఇవ్వడానికి కలిపే సుగంధ ద్రవ్యాలు.',
    concerns: ['సున్నిత చర్మంపై చికాకు లేదా అలర్జీ కలిగించే అవకాశం ఉంది.'],
    guidance: 'సున్నిత చర్మం ఉంటే సువాసన లేని క్రీములను ఎంచుకోండి.',
    source: 'చర్మ అలర్జీ జాబితా (డెమో)',
  ),
  'ceramides': _IngText(
    name: 'సెరామైడ్స్ & గ్లిజరిన్',
    purpose: 'చర్మ రక్షణ మరియు తేమ',
    explanation: 'చర్మంలో సహజ తేమను నిలిపి మృదువుగా ఉంచే సున్నితమైన పదార్థాలు.',
    concerns: ['సున్నిత చర్మ రకాలకు సాధారణంగా అనుకూలంగా ఉంటాయి.'],
    guidance: 'ముఖం కడిగిన తర్వాత స్వల్ప తడిగా ఉన్నప్పుడే రాయడం ఉత్తమం.',
    source: 'చర్మ సంరక్షణ ఫార్ములేషన్ గైడ్ (డెమో)',
  ),
  'salicylic_acid': _IngText(
    name: 'సాలిసిలిక్ యాసిడ్ 2% (బీహెచ్‌ఏ)',
    purpose: 'రంధ్రాల శుభ్రత / మొటిమల సంరక్షణ',
    explanation: 'చర్మ రంధ్రాలలోని అదనపు నూనెను శుభ్రపరిచే పదార్థం.',
    concerns: [
      'ఎక్కువగా వాడితే చర్మం పొడిబారవచ్చు.',
      'గర్భధారణ సమయంలో వైద్యుడిని సంప్రదించి వాడాలి.',
    ],
    guidance: 'వాడిన తర్వాత తేలికపాటి మాయిశ్చరైజర్ మరియు సన్‌స్క్రీన్ వాడండి.',
    source: 'చర్మ సంరక్షణ మోనోగ్రాఫ్ (డెమో)',
  ),
  'methylparaben': _IngText(
    name: 'మిథైల్‌పారాబెన్',
    purpose: 'సౌందర్య ఉత్పత్తి సంరక్షణకారి',
    explanation: 'క్రీములు మరియు ఫేస్ వాష్‌లలో ఫంగస్ లేదా బ్యాక్టీరియా పెరగకుండా కాపాడుతుంది.',
    concerns: ['కొందరు వినియోగదారులు రోజువారీ క్రీములలో పారాబెన్-రహిత ఉత్పత్తులను ఇష్టపడతారు.'],
    guidance: 'కడిగేసే ఉత్పత్తులలో తక్కువ శాతంలో నియంత్రిత స్థాయిలో వాడతారు.',
    source: 'సంరక్షణకారి సమీక్ష (డెమో)',
  ),
  'zinc_pyrithione': _IngText(
    name: 'జింక్ పైరితియోన్',
    purpose: 'చుండ్రు నివారణ పదార్థం',
    explanation: 'తలలో చుండ్రుకు కారణమయ్యే ఫంగస్‌ను నియంత్రించే క్రియాశీల పదార్థం.',
    concerns: ['తలపై మాత్రమే వాడండి; కళ్ళకు తగలకుండా పూర్తిగా కడగండి.'],
    guidance: 'నురుగును కొద్దిసేపు ఉంచి ఆపై శుభ్రంగా నీటితో కడిగేయండి.',
    source: 'వ్యక్తిగత సంరక్షణ సారాంశం (డెమో)',
  ),
  'sles': _IngText(
    name: 'సోడియం లారెత్ సల్ఫేట్ (SLES)',
    purpose: 'శుభ్రపరిచే నురుగు కారకం',
    explanation: 'తల మరియు చర్మంలోని జిడ్డు, దుమ్మును తొలగించే శుభ్రపరిచే పదార్థం.',
    concerns: ['అతిగా పొడిబారే చర్మంపై రోజువారీ వినియోగం పొడిదనం కలిగించవచ్చు.'],
    guidance: 'సాధారణ వినియోగానికి అనుకూలమే, కానీ చాలా పొడి జుట్టుకు మృదువైన షాంపూలు వాడవచ్చు.',
    source: 'శుభ్రపరిచే పదార్థ సూచన (డెమో)',
  ),
  'cornstarch': _IngText(
    name: 'మొక్కజొన్న పిండి & జింక్ ఆక్సైడ్',
    purpose: 'తేమ శోషణ మరియు చర్మ సౌకర్యం',
    explanation: 'టాల్క్ లేకుండా తేమను పీల్చుకుని చర్మాన్ని ప్రశాంతంగా ఉంచే మిశ్రమం.',
    concerns: ['పసిపిల్లల ముక్కు, నోటి దగ్గర పౌడర్ ఎగరకుండా జాగ్రత్త వహించండి.'],
    guidance: 'ముందుగా చేతుల్లోకి తీసుకుని నెమ్మదిగా చర్మంపై రాయండి.',
    source: 'పిల్లల చర్మ సంరక్షణ మార్గదర్శి (డెమో)',
  ),
};

const Map<String, _IngText> _ingHi = {
  'cane_sugar': _IngText(
    name: 'परिष्कृत गन्ने की चीनी',
    purpose: 'मिठास और स्वाद बढ़ाने वाला',
    explanation: 'तुरंत कैलोरी और मिठास देने वाला एक सामान्य मीठा पदार्थ।',
    concerns: [
      'अधिक सेवन से दैनिक अतिरिक्त चीनी की मात्रा बढ़ती है।',
      'मधुमेह होने पर इसकी मात्रा का विशेष ध्यान रखना चाहिए।',
    ],
    guidance: 'अतिरिक्त चीनी बिना फाइबर के ऊर्जा देती है। अन्य ब्रांड से प्रति 100 ग्राम चीनी की तुलना करें।',
    source: 'सामान्य पोषण संदर्भ (डेमो)',
  ),
  'milk_solids': _IngText(
    name: 'दूध के ठोस तत्व और व्हे',
    purpose: 'क्रीमी बनावट और प्रोटीन',
    explanation: 'गाय के दूध से प्राप्त केंद्रित डेयरी प्रोटीन और दूध की शर्करा।',
    concerns: ['दूध एलर्जी या लैक्टोज़ असहिष्णुता वाले लोगों के लिए प्रमुख एलर्जेन।'],
    guidance: 'गंभीर दूध एलर्जी होने पर पैकेट पर एलर्जी चेतावनी अवश्य पढ़ें।',
    source: 'खाद्य एलर्जी लेबलिंग गाइड (डेमो)',
  ),
  'soy_lecithin': _IngText(
    name: 'सोया लेसिथिन (E322)',
    purpose: 'इमल्सीफायर',
    explanation: 'सोयाबीन से प्राप्त तत्व जो वसा और अन्य सामग्री को आपस में जोड़े रखता है।',
    concerns: ['सोया से प्राप्त होता है; सोया एलर्जी वाले उपभोक्ता ध्यान दें।'],
    guidance: 'चॉकलेट और बेकरी उत्पादों में थोड़ी मात्रा में आम तौर पर इस्तेमाल होता है।',
    source: 'खाद्य एडिटिव संदर्भ (डेमो)',
  ),
  'palm_oil': _IngText(
    name: 'रिफाइंड पामोलिन / पाम तेल',
    purpose: 'कुरकुरापन और लंबी शेल्फ लाइफ',
    explanation: 'संतृप्त वसा से भरपूर एक स्थिर वनस्पति तेल।',
    concerns: ['अन्य वनस्पति तेलों की तुलना में इसमें संतृप्त वसा अधिक होती है।'],
    guidance: 'पैकेट पर कुल संतृप्त वसा की मात्रा अवश्य जांचें।',
    source: 'आहार वसा मार्गदर्शन (डेमो)',
  ),
  'whole_wheat': _IngText(
    name: 'साबुत गेहूं का आटा',
    purpose: 'मुख्य अनाज और फाइबर',
    explanation: 'चोकर सहित पूरे गेहूं के दाने से पिसा हुआ आटा।',
    concerns: ['इसमें गेहूं का ग्लूटेन होता है; ग्लूटेन एलर्जी वाले व्यक्ति बचें।'],
    guidance: 'मैदा की तुलना में अधिक फाइबर देता है, पर ग्लूटेन-मुक्त आहार के लिए नहीं है।',
    source: 'अनाज लेबलिंग मानक (डेमो)',
  ),
  'refined_wheat': _IngText(
    name: 'रिफाइंड गेहूं का आटा (मैदा)',
    purpose: 'नरम बनावट और कुरकुरापन',
    explanation: 'चोकर हटाकर महीन पिसा हुआ गेहूं का आटा।',
    concerns: ['साबुत अनाज की तुलना में फाइबर कम होता है और ग्लूटेन होता है।'],
    guidance: 'जल्दी पचता है; फाइबर या प्रोटीन के साथ लेना बेहतर रहता है।',
    source: 'पोषण संदर्भ (डेमो)',
  ),
  'msg_e621': _IngText(
    name: 'मोनोसोडियम ग्लूटामेट (E621)',
    purpose: 'स्वाद बढ़ाने वाला',
    explanation: 'मसालों और सूप में स्वाद गहरा करने के लिए इस्तेमाल होने वाला घटक।',
    concerns: ['पैकेट बंद नमकीन खाद्य पदार्थों में कुल सोडियम की मात्रा बढ़ाता है।'],
    guidance: 'पोषण लेबल पर कुल नमक और सोडियम की मात्रा अवश्य देखें।',
    source: 'खाद्य एडिटिव मोनोग्राफ (डेमो)',
  ),
  'tartrazine_e102': _IngText(
    name: 'टार्ट्राज़ीन पीला रंग (E102)',
    purpose: 'कृत्रिम खाद्य रंग',
    explanation: 'खाद्य पदार्थों को चमकीला पीला रंग देने वाला सिंथेटिक रंग।',
    concerns: [
      'बच्चों के स्नैक्स में कृत्रिम रंगों पर विशेष ध्यान देने की सलाह दी जाती है।',
      'एस्पिरिन से संवेदनशील लोगों में दुर्लभ प्रतिक्रिया हो सकती है।',
    ],
    guidance: 'बच्चों के लिए हल्दी या प्राकृतिक रंग वाले स्नैक्स चुनना बेहतर होता है।',
    source: 'एडिटिव लेबलिंग समीक्षा (डेमो)',
  ),
  'sodium_benzoate': _IngText(
    name: 'सोडियम बेंजोएट (E211)',
    purpose: 'प्रिज़र्वेटिव (संरक्षक)',
    explanation: 'पेय और सिरप को खराब होने से बचाने वाला संरक्षक तत्व।',
    concerns: ['दैनिक सेवन सीमित रखें और बोतल को तेज गर्मी से दूर रखें।'],
    guidance: 'जूस और सिरप को धूप से दूर ठंडी जगह पर रखें।',
    source: 'प्रिज़र्वेटिव सुरक्षा सारांश (डेमो)',
  ),
  'peanut_traces': _IngText(
    name: 'भुनी हुई मूंगफली',
    purpose: 'प्रोटीन और कुरकुरापन',
    explanation: 'प्रोटीन से भरपूर, लेकिन कई लोगों में गंभीर एलर्जी पैदा करने वाला घटक।',
    concerns: ['गंभीर एलर्जी प्रतिक्रिया का प्रमुख कारण।'],
    guidance: 'बच्चों या एलर्जी वाले लोगों के साथ साझा करने से पहले पैकेट पर एलर्जी बॉक्स देखें।',
    source: 'एलर्जेन घोषणा मानक (डेमो)',
  ),
  'electrolytes': _IngText(
    name: 'सोडियम सिट्रेट और पोटैशियम क्लोराइड',
    purpose: 'इलेक्ट्रोलाइट और पानी की पूर्ति',
    explanation: 'निर्जलीकरण के समय शरीर में पानी और लवण संतुलन बनाने वाले खनिज।',
    concerns: ['नमक या पोटैशियम परहेज वाले मरीज डॉक्टर से मात्रा पूछें।'],
    guidance: 'गर्मी या हल्की कमजोरी में निर्देशानुसार लाभकारी।',
    source: 'ओआरएस संदर्भ (डेमो)',
  ),
  'phosphoric_acid': _IngText(
    name: 'फॉस्फोरिक एसिड (E338)',
    purpose: 'खट्टापन और अम्लता नियंत्रक',
    explanation: 'कोला पेय को तीखा और चटपटा स्वाद देने वाला अम्लीय घटक।',
    concerns: ['बार-बार सेवन से दांतों की ऊपरी परत कमजोर हो सकती है।'],
    guidance: 'कोल्ड ड्रिंक के बाद सादे पानी से कुल्ला करें।',
    source: 'दंत एवं आहार संदर्भ (डेमो)',
  ),
  'caffeine': _IngText(
    name: 'कैफीन',
    purpose: 'उत्तेजक पदार्थ',
    explanation: 'थकान को कुछ समय के लिए कम करने वाला सक्रिय तत्व।',
    concerns: [
      'दिल की धड़कन या ब्लड प्रेशर अस्थायी रूप से बढ़ा सकता है और नींद में बाधा डाल सकता है।',
      'बच्चों के लिए उपयुक्त नहीं है और गर्भावस्था में सीमित रखना चाहिए।',
    ],
    guidance: 'कम समय में कई कैफीन युक्त पेय एक साथ न लें।',
    source: 'कैफीन सेवन सलाह (डेमो)',
  ),
  'carrageenan': _IngText(
    name: 'कैराजीनन (E407)',
    purpose: 'गाढ़ा करने और स्थिर रखने वाला',
    explanation: 'समुद्री शैवाल से बना तत्व जो दूध और कोको को एक समान मिलाए रखता है।',
    concerns: ['संवेदनशील पेट वाले कुछ लोगों को हल्की गैस महसूस हो सकती है।'],
    guidance: 'चॉकलेट मिल्क ड्रिंक्स में सामान्यतः पाया जाता है।',
    source: 'खाद्य एडिटिव संकलन (डेमो)',
  ),
  'dextromethorphan': _IngText(
    name: 'डेक्स्ट्रोमेथॉर्फ़न (खांसी निवारक)',
    purpose: 'सूखी खांसी शांत करने वाली दवा',
    explanation: 'खांसी की उत्तेजना को कम करने वाला सक्रिय औषधीय तत्व।',
    concerns: [
      'बिना डॉक्टर के बच्चों को न दें।',
      'कुछ मानसिक स्वास्थ्य दवाइयों के साथ टकराव कर सकती है।',
    ],
    guidance: 'घर के चम्मच की जगह दवा के साथ दिए गए मापने वाले कप का उपयोग करें।',
    source: 'ओटीसी दवा सारांश (डेमो)',
  ),
  'chlorpheniramine': _IngText(
    name: 'क्लोरफेनिरामाइन मैलेट',
    purpose: 'एंटीहिस्टामाइन सक्रिय घटक',
    explanation: 'बहती नाक और छींक कम करने वाली दवा।',
    concerns: ['इससे नींद और सुस्ती आती है; लेने के बाद गाड़ी न चलाएं।'],
    guidance: 'जुकाम की दूसरी दवाइयों के साथ दोहरी खुराक से बचें।',
    source: 'ओटीसी दवा सारांश (डेमो)',
  ),
  'paracetamol': _IngText(
    name: 'पैरासिटामोल (500 मिलीग्राम)',
    purpose: 'बुखार और दर्द निवारक',
    explanation: 'बुखार और हल्के से मध्यम दर्द को कम करने वाली प्रमुख दवा।',
    concerns: ['दैनिक सीमा से अधिक या अन्य दवाइयों के साथ लेने पर लिवर पर असर पड़ सकता है।'],
    guidance: 'हमेशा सभी दवाइयों की कुल दैनिक मिलीग्राम मात्रा जांचें।',
    source: 'आवश्यक दवा गाइड (डेमो)',
  ),
  'gelatin': _IngText(
    name: 'जिलेटिन (जेल बनाने वाला)',
    purpose: 'चबाने योग्य गमी आधार',
    explanation: 'पशु कोलेजन से प्राप्त जेली जैसा प्रोटीन आधार।',
    concerns: ['जब तक प्लांट-बेस्ड पेक्टिन न लिखा हो, यह शाकाहारी या वीगन नहीं होता।'],
    guidance: 'शाकाहारी विकल्प के लिए पेक्टिन या अगर वाले उत्पाद देखें।',
    source: 'सहायक सामग्री संदर्भ (डेमो)',
  ),
  'oxybenzone': _IngText(
    name: 'ऑक्सीबेंज़ोन (रासायनिक यूवी फ़िल्टर)',
    purpose: 'यूवी-ए / यूवी-बी सुरक्षा',
    explanation: 'धूप की किरणों को सोखने के लिए सनस्क्रीन में मिलाया जाने वाला तत्व।',
    concerns: [
      'संवेदनशील त्वचा या आंखों में जलन पैदा कर सकता है।',
      'गर्भावस्था में जिंक ऑक्साइड वाले मिनरल सनस्क्रीन को प्राथमिकता दी जाती है।',
    ],
    guidance: 'जलन होने पर खुशबू-रहित मिनरल सनस्क्रीन अपनाएं।',
    source: 'कॉस्मेटिक सुरक्षा समीक्षा (डेमो)',
  ),
  'parfum': _IngText(
    name: 'खुशबू / परफ्यूम',
    purpose: 'सुगंध के लिए',
    explanation: 'उत्पाद को अच्छी महक देने के लिए मिलाया गया सुगंध मिश्रण।',
    concerns: ['संवेदनशील त्वचा पर जलन या एलर्जी कर सकता है।'],
    guidance: 'संवेदनशील त्वचा वाले लोग खुशबू-रहित उत्पाद चुनें।',
    source: 'त्वचा एलर्जेन सूची (डेमो)',
  ),
  'ceramides': _IngText(
    name: 'सेरामाइड्स और ग्लिसरीन',
    purpose: 'त्वचा सुरक्षा और नमी',
    explanation: 'त्वचा में नमी को बनाए रखने वाले कोमल और सुरक्षित तत्व।',
    concerns: ['संवेदनशील त्वचा पर आम तौर पर सुरक्षित और आरामदायक रहते हैं।'],
    guidance: 'चेहरा धोने के तुरंत बाद हल्की नम त्वचा पर लगाएं।',
    source: 'त्वचा देखभाल गाइड (डेमो)',
  ),
  'salicylic_acid': _IngText(
    name: 'सैलिसिलिक एसिड 2% (बीएचए)',
    purpose: 'रोमछिद्र सफाई और मुंहासे देखभाल',
    explanation: 'त्वचा के रोमछिद्रों से अतिरिक्त तेल साफ करने वाला घटक।',
    concerns: [
      'अधिक उपयोग से त्वचा सूखी हो सकती है।',
      'गर्भावस्था में डॉक्टर से सलाह लेकर प्रयोग करें।',
    ],
    guidance: 'इस्तेमाल के बाद मॉइस्चराइज़र और सनस्क्रीन अवश्य लगाएं।',
    source: 'स्किनकेयर मोनोग्राफ (डेमो)',
  ),
  'methylparaben': _IngText(
    name: 'मिथाइलपैराबेन',
    purpose: 'कॉस्मेटिक प्रिज़र्वेटिव',
    explanation: 'क्लींजर और क्रीम को फफूंद व बैक्टीरिया से बचाने वाला तत्व।',
    concerns: ['कुछ उपभोक्ता दैनिक देखभाल के लिए पैराबेन-रहित उत्पाद पसंद करते हैं।'],
    guidance: 'धोने वाले उत्पादों में कम और नियंत्रित मात्रा में प्रयोग किया जाता है।',
    source: 'प्रिज़र्वेटिव समीक्षा (डेमो)',
  ),
  'zinc_pyrithione': _IngText(
    name: 'जिंक पायरिथियोन',
    purpose: 'रूसी-रोधी सक्रिय तत्व',
    explanation: 'सिर में रूसी पैदा करने वाले फंगस को नियंत्रित करने वाला घटक।',
    concerns: ['केवल बाहरी उपयोग के लिए; आंखों में जाने पर अच्छे से धोएं।'],
    guidance: 'झाग को सिर पर कुछ देर रखकर पानी से अच्छी तरह धो लें।',
    source: 'पर्सनल केयर सारांश (डेमो)',
  ),
  'sles': _IngText(
    name: 'सोडियम लॉरेथ सल्फेट (SLES)',
    purpose: 'सफाई और झाग बनाने वाला',
    explanation: 'सिर और त्वचा से तेल व गंदगी साफ करने वाला क्लींजर।',
    concerns: ['बहुत सूखी त्वचा पर रोज़ाना उपयोग से रूखापन महसूस हो सकता है।'],
    guidance: 'बहुत रूखे बालों के लिए सल्फेट-मुक्त विकल्प भी मिलते हैं।',
    source: 'सर्फेक्टेंट संदर्भ (डेमो)',
  ),
  'cornstarch': _IngText(
    name: 'मक्का स्टार्च और जिंक ऑक्साइड',
    purpose: 'नमी सोखना और त्वचा को आराम',
    explanation: 'टैल्क के बिना नमी सोखने और त्वचा को ठंडक देने वाला सुरक्षित मिश्रण।',
    concerns: ['शिशु की नाक और मुंह के पास पाउडर उड़ने न दें।'],
    guidance: 'पहले अपने हाथ पर लें फिर धीरे से बच्चे की त्वचा पर लगाएं।',
    source: 'शिशु त्वचा देखभाल गाइड (डेमो)',
  ),
};

const Map<String, _AlertText> _alertTe = {
  'alert_demo_01': _AlertText(
    title: 'నమూనా రీకాల్ హెచ్చరిక: సాఫ్ట్‌క్లౌడ్ బేబీ పౌడర్ బ్యాచ్ LC-2024-09',
    desc: 'డెమో ప్రదర్శన రీకాల్: బ్యాచ్ LC-2024-09 పై నాణ్యత గమనిక చూపబడింది. ఇది నిజమైన బ్రాండ్ రీకాల్ కాదు.',
    source: 'జీవన్‌చెక్ నమూనా రిజిస్ట్రీ (డెమో)',
  ),
  'alert_demo_02': _AlertText(
    title: 'భద్రతా సూచన: అధిక కెఫీన్ పానీయాలు & యువత వినియోగం',
    desc: 'ఎనర్జీ డ్రింక్స్‌పై కెఫీన్ పరిమాణం మరియు పిల్లలు/గర్భిణుల హెచ్చరికలను తనిఖీ చేయండి.',
    source: 'ఆహార అవగాహన బులెటిన్ (డెమో)',
  ),
  'alert_demo_03': _AlertText(
    title: 'సేవ్ చేసిన ఉత్పత్తి గమనిక: సన్‌ఆర్చర్డ్ జ్యూస్ క్లెయిమ్ వివరణ',
    desc: 'ముందు ప్యాకెట్‌పై 100% సహజమని రాసినా 18% పండ్ల రసం మరియు అదనపు చక్కెర ఉన్నట్లు గుర్తించబడింది.',
    source: 'జీవన్‌చెక్ లేబుల్ విశ్లేషణ బృందం',
  ),
  'alert_demo_04': _AlertText(
    title: 'వినియోగదారు అవగాహన: కొనుగోలు ముందు గడువు & బ్యాచ్ కోడ్ తనిఖీ',
    desc: 'తగ్గింపు ధర వస్తువులపై సీల్ మరియు గడువు తేదీని ఎల్లప్పుడూ పరిశీలించండి.',
    source: 'న్యాయగైడ్ విద్యా విభాగం',
  ),
  'alert_demo_05': _AlertText(
    title: 'యాప్ అప్‌డేట్: తెలుగు, హిందీ మరియు ఇంగ్లీష్ వాయిస్ సిద్ధం',
    desc: 'మీకు నచ్చిన భాషలో ఉత్పత్తి విశ్లేషణను పూర్తిగా వినండి మరియు ప్రశ్నలు అడగండి.',
    source: 'జీవన్‌చెక్ యాప్',
  ),
};

const Map<String, _AlertText> _alertHi = {
  'alert_demo_01': _AlertText(
    title: 'नमूना रिकॉल चेतावनी: सॉफ्टक्लाउड बेबी पाउडर बैच LC-2024-09',
    desc: 'यह एक डेमो रिकॉल उदाहरण है। बैच LC-2024-09 पर गुणवत्ता चेतावनी दिखाई गई है; यह वास्तविक रिकॉल नहीं है।',
    source: 'जीवनचेक नमूना रजिस्ट्री (डेमो)',
  ),
  'alert_demo_02': _AlertText(
    title: 'सुरक्षा सलाह: उच्च कैफीन पेय और युवाओं के लिए लेबल जांच',
    desc: 'एनर्जी ड्रिंक लेते समय कुल कैफीन मिग्रा और बच्चों व गर्भावस्था की चेतावनी देखें।',
    source: 'खाद्य जागरूकता बुलेटिन (डेमो)',
  ),
  'alert_demo_03': _AlertText(
    title: 'सहेजे गए उत्पाद का अपडेट: सनऑर्चर्ड नेक्टर दावा नोट',
    desc: 'सामने 100% प्राकृतिक लिखे होने के बावजूद इसमें 18% फ्रूट कॉन्संट्रेट और अतिरिक्त चीनी है।',
    source: 'जीवनचेक लेबल स्पष्टता टीम',
  ),
  'alert_demo_04': _AlertText(
    title: 'उपभोक्ता जागरूकता: खरीदने से पहले एक्सपायरी और बैच कोड जांचें',
    desc: 'हमेशा असली पैकेट पर छपी निर्माण और समाप्ति तिथि ध्यान से जांचें।',
    source: 'न्यायगाइड शैक्षिक श्रृंखला',
  ),
  'alert_demo_05': _AlertText(
    title: 'ऐप अपडेट: हिंदी, तेलुगु और अंग्रेजी वॉइस सहायता तैयार',
    desc: 'अब आप अपनी भाषा में पूरा उत्पाद विश्लेषण सुन सकते हैं और सवाल पूछ सकते हैं।',
    source: 'जीवनचेक ऐप',
  ),
};
