import '../../../core/constants/app_constants.dart';
import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/health_profile.dart';
import '../../../shared/models/product_models.dart';
import '../../../shared/models/user_and_alert_models.dart';

/// Deterministic, versioned rules engine that evaluates products across three
/// strictly separated layers:
/// 1. General product label assessment
/// 2. Personalized health-profile considerations
/// 3. Demo regulatory / recall status
class ProductRiskEngine {
  const ProductRiskEngine({
    this.sugarCautionThresholdG = 25.0,
    this.sugarHighConcernThresholdG = 35.0,
    this.diabetesSugarAlertThresholdG = 10.0,
    this.sodiumCautionThresholdMg = 400.0,
    this.sodiumHighConcernThresholdMg = 600.0,
    this.bpSodiumAlertThresholdMg = 500.0,
    this.satFatCautionThresholdG = 5.0,
    this.satFatHighConcernThresholdG = 10.0,
    this.caffeineCautionThresholdMg = 80.0,
    this.lowOcrConfidenceThreshold = 0.72,
  });

  final double sugarCautionThresholdG;
  final double sugarHighConcernThresholdG;
  final double diabetesSugarAlertThresholdG;
  final double sodiumCautionThresholdMg;
  final double sodiumHighConcernThresholdMg;
  final double bpSodiumAlertThresholdMg;
  final double satFatCautionThresholdG;
  final double satFatHighConcernThresholdG;
  final double caffeineCautionThresholdMg;
  final double lowOcrConfidenceThreshold;

  static const Map<String, List<String>> _allergenAliases = {
    'milk': ['milk', 'dairy', 'whey', 'casein', 'lactose', 'milk solids', 'butter'],
    'dairy': ['milk', 'dairy', 'whey', 'casein', 'lactose', 'milk solids'],
    'peanuts': ['peanut', 'peanuts', 'groundnut', 'arachis'],
    'tree nuts': ['almond', 'cashew', 'walnut', 'hazelnut', 'pistachio', 'nut'],
    'gluten': ['gluten', 'wheat', 'barley', 'rye', 'maida', 'malt'],
    'wheat': ['wheat', 'gluten', 'maida', 'refined wheat'],
    'soy': ['soy', 'soya', 'soybean', 'soy lecithin', 'lecithin'],
    'fragrance': ['fragrance', 'parfum', 'perfume', 'linalool', 'limonene'],
    'sulfites': ['sulfite', 'sulphite', 'metabisulfite', 'e220', 'e223'],
    'egg': ['egg', 'albumin', 'egg white', 'egg yolk'],
    'salicylates': ['salicylic', 'salicylate', 'aspirin'],
  };

  ProductAnalysisResult analyze({
    required Product product,
    required List<IngredientInfo> resolvedIngredients,
    required HealthProfile profile,
    List<SafetyAlertItem> activeAlerts = const [],
    DateTime? now,
  }) {
    final evaluationTime = now ?? DateTime.now();
    final general = _evaluateGeneral(product, resolvedIngredients);
    final personalized = _evaluatePersonalized(
      product: product,
      ingredients: resolvedIngredients,
      profile: profile,
    );
    final regulatory = _evaluateRegulatory(
      product: product,
      activeAlerts: activeAlerts,
    );
    final expiryStatus = evaluateExpiry(
      product.expiryInfo,
      now: evaluationTime,
    );

    return ProductAnalysisResult(
      productId: product.id,
      rulesVersion: AppConstants.rulesVersion,
      analyzedAt: evaluationTime,
      general: general,
      personalized: personalized,
      regulatory: regulatory,
      expiryStatus: expiryStatus,
      disclaimer: AppConstants.medicalDisclaimer,
    );
  }

  ExpiryStatus evaluateExpiry(ExpiryInfo? expiryInfo, {DateTime? now}) {
    if (expiryInfo == null ||
        !expiryInfo.ocrDetected ||
        expiryInfo.expiryDate == null) {
      return ExpiryStatus.notDetected;
    }
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final exp = DateTime(
      expiryInfo.expiryDate!.year,
      expiryInfo.expiryDate!.month,
      expiryInfo.expiryDate!.day,
    );
    final diff = exp.difference(today).inDays;
    if (diff < 0) return ExpiryStatus.expired;
    if (diff <= 30) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.valid;
  }

  GeneralAssessment _evaluateGeneral(
    Product product,
    List<IngredientInfo> ingredients,
  ) {
    final findings = <RuleTriggerFinding>[];
    final isFoodOrDrink = product.category == ProductCategory.food ||
        product.category == ProductCategory.beverages;

    final dataMissing = product.hasIncompleteData ||
        (isFoodOrDrink &&
            (product.nutrition == null || !product.nutrition!.isComplete));

    if (dataMissing) {
      findings.add(
        RuleTriggerFinding(
          id: 'incomplete_data_${product.id}',
          title: 'Incomplete Label or OCR Data',
          explanation:
              'Some nutritional or ingredient details are missing or have low scan confidence (${(product.ocrConfidence * 100).round()}%). Please inspect the physical label carefully.',
          supportingFact: product.missingInformation.isNotEmpty
              ? product.missingInformation.join(', ')
              : 'OCR confidence ${(product.ocrConfidence * 100).round()}%',
          level: SafetyLevel.incomplete,
          isPersonalized: false,
        ),
      );
    }

    final nutrition = product.nutrition;
    var clarityPoints = dataMissing ? 58 : 88;
    var highestLevel =
        dataMissing ? SafetyLevel.incomplete : SafetyLevel.safe;

    if (nutrition != null) {
      final sugarReference = nutrition.sugarPer100G ?? nutrition.sugarPerServingG;
      if (sugarReference != null) {
        final metricLabel = nutrition.sugarPer100G != null
            ? '${sugarReference.toStringAsFixed(1)}g per 100g/100ml'
            : '${sugarReference.toStringAsFixed(1)}g per serving';
        if (sugarReference > sugarHighConcernThresholdG) {
          clarityPoints -= 28;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
          findings.add(
            RuleTriggerFinding(
              id: 'sugar_high_${product.id}',
              title: 'High Sugar Level (Demo Threshold)',
              explanation:
                  'Sugar exceeds ${sugarHighConcernThresholdG.toStringAsFixed(0)}g ($metricLabel). Frequent intake of high-sugar items may not align with everyday balanced consumption.',
              supportingFact: 'Label value: $metricLabel',
              level: SafetyLevel.highConcern,
              isPersonalized: false,
            ),
          );
        } else if (sugarReference > sugarCautionThresholdG) {
          clarityPoints -= 16;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
          findings.add(
            RuleTriggerFinding(
              id: 'sugar_caution_${product.id}',
              title: 'Moderate-to-High Sugar (Demo Threshold)',
              explanation:
                  'Sugar is above ${sugarCautionThresholdG.toStringAsFixed(0)}g ($metricLabel). Consider portion sizes carefully.',
              supportingFact: 'Label value: $metricLabel',
              level: SafetyLevel.caution,
              isPersonalized: false,
            ),
          );
        }
      }

      final sodiumReference =
          nutrition.sodiumPerServingMg ?? nutrition.sodiumPer100Mg;
      if (sodiumReference != null) {
        final unitLabel = nutrition.sodiumPerServingMg != null
            ? '${sodiumReference.toStringAsFixed(0)}mg per serving'
            : '${sodiumReference.toStringAsFixed(0)}mg per 100g';
        if (sodiumReference > sodiumHighConcernThresholdMg) {
          clarityPoints -= 24;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
          findings.add(
            RuleTriggerFinding(
              id: 'sodium_high_${product.id}',
              title: 'High Sodium Content (Demo Threshold)',
              explanation:
                  'Sodium exceeds ${sodiumHighConcernThresholdMg.toStringAsFixed(0)}mg ($unitLabel), contributing significantly to daily sodium intake.',
              supportingFact: 'Label value: $unitLabel',
              level: SafetyLevel.highConcern,
              isPersonalized: false,
            ),
          );
        } else if (sodiumReference > sodiumCautionThresholdMg) {
          clarityPoints -= 12;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
          findings.add(
            RuleTriggerFinding(
              id: 'sodium_caution_${product.id}',
              title: 'Elevated Sodium Content (Demo Threshold)',
              explanation:
                  'Sodium is above ${sodiumCautionThresholdMg.toStringAsFixed(0)}mg ($unitLabel).',
              supportingFact: 'Label value: $unitLabel',
              level: SafetyLevel.caution,
              isPersonalized: false,
            ),
          );
        }
      }

      final satFatRef =
          nutrition.saturatedFatPer100G ?? nutrition.saturatedFatPerServingG;
      if (satFatRef != null) {
        final fatLabel = nutrition.saturatedFatPer100G != null
            ? '${satFatRef.toStringAsFixed(1)}g per 100g'
            : '${satFatRef.toStringAsFixed(1)}g per serving';
        if (satFatRef > satFatHighConcernThresholdG) {
          clarityPoints -= 18;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
          findings.add(
            RuleTriggerFinding(
              id: 'satfat_high_${product.id}',
              title: 'High Saturated Fat',
              explanation:
                  'Saturated fat is above ${satFatHighConcernThresholdG.toStringAsFixed(0)}g ($fatLabel).',
              supportingFact: 'Label value: $fatLabel',
              level: SafetyLevel.highConcern,
              isPersonalized: false,
            ),
          );
        } else if (satFatRef > satFatCautionThresholdG) {
          clarityPoints -= 10;
          highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
          findings.add(
            RuleTriggerFinding(
              id: 'satfat_caution_${product.id}',
              title: 'Moderate Saturated Fat',
              explanation:
                  'Saturated fat is above ${satFatCautionThresholdG.toStringAsFixed(0)}g ($fatLabel).',
              supportingFact: 'Label value: $fatLabel',
              level: SafetyLevel.caution,
              isPersonalized: false,
            ),
          );
        }
      }

      if ((nutrition.caffeinePerServingMg ?? 0) > caffeineCautionThresholdMg) {
        clarityPoints -= 14;
        highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
        findings.add(
          RuleTriggerFinding(
            id: 'caffeine_${product.id}',
            title: 'High Caffeine Content',
            explanation:
                'Contains ${nutrition.caffeinePerServingMg!.toStringAsFixed(0)}mg caffeine per serving. Avoid excessive daily stimulant intake.',
            supportingFact:
                'Caffeine: ${nutrition.caffeinePerServingMg!.toStringAsFixed(0)}mg / serving',
            level: SafetyLevel.caution,
            isPersonalized: false,
          ),
        );
      }
    }

    for (final ing in ingredients) {
      if (ing.concernLevel == IngredientConcernLevel.elevated) {
        clarityPoints -= 12;
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        findings.add(
          RuleTriggerFinding(
            id: 'ing_elevated_${ing.id}',
            title: 'Ingredient Attention: ${ing.name}',
            explanation: ing.simpleExplanation,
            supportingFact: ing.concerns.isNotEmpty
                ? ing.concerns.first
                : 'Source: ${ing.evidenceSource}',
            level: SafetyLevel.highConcern,
            isPersonalized: false,
            requiresProfessionalAdvice:
                product.category == ProductCategory.medicines,
          ),
        );
      } else if (ing.concernLevel == IngredientConcernLevel.moderate) {
        clarityPoints -= 6;
        if (highestLevel == SafetyLevel.safe) {
          highestLevel = SafetyLevel.caution;
        }
        findings.add(
          RuleTriggerFinding(
            id: 'ing_mod_${ing.id}',
            title: 'Additive / Ingredient Note: ${ing.name}',
            explanation: ing.simpleExplanation,
            supportingFact: 'Purpose: ${ing.purpose}',
            level: SafetyLevel.caution,
            isPersonalized: false,
          ),
        );
      }
    }

    if (product.category == ProductCategory.medicines) {
      highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
      findings.add(
        RuleTriggerFinding(
          id: 'otc_guidance_${product.id}',
          title: 'Over-the-Counter Medicine Precautions',
          explanation:
              'All medicines require strict adherence to printed dosage instructions. Never alter prescribed therapy without speaking to a doctor or pharmacist.',
          supportingFact: product.usageGuidance ?? 'Check leaflet dosage table',
          level: SafetyLevel.caution,
          isPersonalized: false,
          requiresProfessionalAdvice: true,
        ),
      );
    }

    if (product.claims.any((c) => c.needsVerification)) {
      clarityPoints -= 6;
      final claim = product.claims.firstWhere((c) => c.needsVerification);
      findings.add(
        RuleTriggerFinding(
          id: 'claim_ctx_${product.id}',
          title: 'Marketing Claim Context: "${claim.claimText}"',
          explanation: claim.contextNote,
          supportingFact: 'Verify back-of-pack ingredients vs front label',
          level: SafetyLevel.caution,
          isPersonalized: false,
        ),
      );
    }

    // Never classify incomplete products as Safe simply because few risks ran.
    if (dataMissing && highestLevel == SafetyLevel.safe) {
      highestLevel = SafetyLevel.incomplete;
    }

    final clampedScore = clarityPoints.clamp(15, 96);
    final headline = switch (highestLevel) {
      SafetyLevel.safe => 'Low Demo Concern Flags',
      SafetyLevel.caution => 'Moderate Considerations Noted',
      SafetyLevel.highConcern => 'High Demo Threshold / Ingredient Flags',
      SafetyLevel.critical => 'Critical Alert Detected',
      SafetyLevel.incomplete => 'Incomplete Label Data — Review Required',
    };

    final summary = dataMissing
        ? 'Some label fields are incomplete or uncertain. Review the physical packaging before relying on this summary.'
        : findings.isEmpty
            ? 'Within illustrative demo thresholds across listed ingredients and nutrition values.'
            : '${findings.length} general label ${findings.length == 1 ? 'note' : 'notes'} identified using illustrative demo thresholds.';

    return GeneralAssessment(
      level: highestLevel,
      clarityScore: clampedScore,
      headline: headline,
      summary: summary,
      findings: findings,
      dataComplete: !dataMissing,
    );
  }

  PersonalizedAssessment _evaluatePersonalized({
    required Product product,
    required List<IngredientInfo> ingredients,
    required HealthProfile profile,
  }) {
    final findings = <RuleTriggerFinding>[];
    final matchedAllergens = <String>[];
    var highestLevel = SafetyLevel.safe;
    var needsPro = false;

    final searchableText = <String>[
      ...product.rawIngredientLabels,
      ...ingredients.map((i) => i.name),
      ...ingredients.expand((i) => i.aliases),
      ...ingredients.expand((i) => i.allergenTags),
    ].map((e) => e.toLowerCase()).toList();

    // 1. Allergies & Intolerances
    final userSensitivities = <AllergyEntry>[
      ...profile.allergies,
      ...profile.intolerances.map(
        (i) => AllergyEntry(name: i, severity: AllergySeverity.mild),
      ),
    ];

    for (final entry in userSensitivities) {
      final key = entry.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      final terms = _allergenAliases[key] ?? [key];
      final matched = searchableText.any(
        (item) => terms.any((term) => item.contains(term)),
      );
      if (matched) {
        matchedAllergens.add(entry.name);
        final level = entry.severity == AllergySeverity.severe
            ? SafetyLevel.critical
            : SafetyLevel.highConcern;
        highestLevel = _maxLevel(highestLevel, level);
        needsPro = true;
        findings.add(
          RuleTriggerFinding(
            id: 'allergen_${key}_${product.id}',
            title: 'Matched Sensitivity: ${entry.name}',
            explanation:
                'Listed ingredients match your recorded "${entry.name}" (${entry.severity.label}) entry. Verify full allergen declarations including "may contain" statements on packaging.',
            supportingFact: 'Profile allergy: ${entry.name}',
            level: level,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    }

    // 2. Diabetes consideration (> 10g sugar per serving or 100g)
    final nutrition = product.nutrition;
    if (profile.hasDiabetes && nutrition != null) {
      final sugarVal = nutrition.sugarPerServingG ?? nutrition.sugarPer100G;
      if (sugarVal != null && sugarVal > diabetesSugarAlertThresholdG) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        needsPro = true;
        final label = nutrition.sugarPerServingG != null
            ? '${sugarVal.toStringAsFixed(1)}g per serving'
            : '${sugarVal.toStringAsFixed(1)}g per 100g';
        findings.add(
          RuleTriggerFinding(
            id: 'diabetes_sugar_${product.id}',
            title: 'Diabetes Profile: Sugar Above 10g',
            explanation:
                'This item contains $label, which exceeds the demo diabetes alert threshold of ${diabetesSugarAlertThresholdG.toStringAsFixed(0)}g. Discuss suitable portion choices with your healthcare provider.',
            supportingFact: 'Diabetes profile + $label',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    }

    // 3. Blood Pressure consideration (> 500mg sodium)
    if (profile.hasHighBloodPressure && nutrition != null) {
      final sodiumVal = nutrition.sodiumPerServingMg ?? nutrition.sodiumPer100Mg;
      if (sodiumVal != null && sodiumVal > bpSodiumAlertThresholdMg) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        needsPro = true;
        final label = nutrition.sodiumPerServingMg != null
            ? '${sodiumVal.toStringAsFixed(0)}mg per serving'
            : '${sodiumVal.toStringAsFixed(0)}mg per 100g';
        findings.add(
          RuleTriggerFinding(
            id: 'bp_sodium_${product.id}',
            title: 'Blood Pressure Profile: Sodium Above 500mg',
            explanation:
                'Sodium measures $label, exceeding the demo blood-pressure alert threshold of ${bpSodiumAlertThresholdMg.toStringAsFixed(0)}mg.',
            supportingFact: 'BP profile + $label',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    }

    // 4. Heart / Cholesterol consideration (saturated fat)
    if ((profile.hasHeartConcerns || profile.hasHighCholesterol) &&
        nutrition != null) {
      final satFat =
          nutrition.saturatedFatPer100G ?? nutrition.saturatedFatPerServingG;
      if (satFat != null && satFat > satFatCautionThresholdG) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        needsPro = true;
        final label = nutrition.saturatedFatPer100G != null
            ? '${satFat.toStringAsFixed(1)}g per 100g'
            : '${satFat.toStringAsFixed(1)}g per serving';
        findings.add(
          RuleTriggerFinding(
            id: 'heart_satfat_${product.id}',
            title: 'Heart / Cholesterol Profile: Saturated Fat',
            explanation:
                'Saturated fat measures $label. People watching cholesterol or heart health often prefer lower saturated-fat choices.',
            supportingFact: 'Heart/cholesterol profile + $label',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    }

    // 5. Pregnancy / Nursing consideration
    if (profile.isPregnantOrNursing) {
      final pregIngs = ingredients.where((i) => i.pregnancyCaution).toList();
      if (pregIngs.isNotEmpty ||
          product.category == ProductCategory.medicines ||
          (nutrition?.caffeinePerServingMg ?? 0) > 50) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        needsPro = true;
        findings.add(
          RuleTriggerFinding(
            id: 'pregnancy_note_${product.id}',
            title: 'Pregnancy / Nursing Advisory',
            explanation:
                'Contains ingredients or active compounds (${pregIngs.isNotEmpty ? pregIngs.map((e) => e.name).join(', ') : product.category.label}) where obstetric or doctor confirmation is recommended.',
            supportingFact: 'Pregnancy-aware profile active',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    }

    // 5. Age Group consideration
    if (profile.ageGroup == AgeGroup.child) {
      final childIngs = ingredients.where((i) => i.childCaution).toList();
      if (childIngs.isNotEmpty ||
          (nutrition?.caffeinePerServingMg ?? 0) > 20 ||
          product.category == ProductCategory.medicines) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        needsPro = true;
        findings.add(
          RuleTriggerFinding(
            id: 'child_note_${product.id}',
            title: 'Child Age-Group Consideration',
            explanation:
                'Not formulated or verified for unsupervised pediatric consumption. Confirm age suitability and pediatric dosing with a doctor.',
            supportingFact: 'Profile age group: ${profile.ageGroup.label}',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
            requiresProfessionalAdvice: true,
          ),
        );
      }
    } else if (profile.ageGroup == AgeGroup.senior &&
        product.category == ProductCategory.medicines) {
      highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
      needsPro = true;
      findings.add(
        RuleTriggerFinding(
          id: 'senior_med_${product.id}',
          title: 'Senior Medication Interaction Reminder',
          explanation:
              'Check for duplicate active ingredients or interactions with ongoing prescriptions before use.',
          supportingFact: 'Profile age group: ${profile.ageGroup.label}',
          level: SafetyLevel.caution,
          isPersonalized: true,
          requiresProfessionalAdvice: true,
        ),
      );
    }

    // 6. Sensitive skin on cosmetics / personal care
    if (profile.hasSensitiveSkin &&
        (product.category == ProductCategory.cosmetics ||
            product.category == ProductCategory.personalCare)) {
      final irritants = ingredients
          .where((i) => i.concernLevel != IngredientConcernLevel.low)
          .toList();
      if (irritants.isNotEmpty) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
        findings.add(
          RuleTriggerFinding(
            id: 'skin_note_${product.id}',
            title: 'Sensitive Skin Patch-Test Note',
            explanation:
                'Includes ${irritants.map((e) => e.name).join(', ')} which may irritate reactive skin. Consider patch-testing on a small area first.',
            supportingFact: 'Sensitive skin profile active',
            level: SafetyLevel.caution,
            isPersonalized: true,
          ),
        );
      }
    }

    // 7. Dietary preference check
    if (profile.dietaryPreference == DietaryPreference.vegetarian ||
        profile.dietaryPreference == DietaryPreference.vegan ||
        profile.dietaryPreference == DietaryPreference.jain) {
      final animalIngs = ingredients.where((i) => i.isAnimalDerived).toList();
      if (animalIngs.isNotEmpty) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
        findings.add(
          RuleTriggerFinding(
            id: 'diet_animal_${product.id}',
            title: '${profile.dietaryPreference.label} Preference Notice',
            explanation:
                'Contains ${animalIngs.map((e) => e.name).join(', ')}, which may be animal-derived.',
            supportingFact: 'Dietary preference: ${profile.dietaryPreference.label}',
            level: SafetyLevel.caution,
            isPersonalized: true,
          ),
        );
      }
    } else if (profile.dietaryPreference == DietaryPreference.lowSugar &&
        nutrition != null &&
        (nutrition.sugarPerServingG ?? nutrition.sugarPer100G ?? 0) >
            diabetesSugarAlertThresholdG) {
      highestLevel = _maxLevel(highestLevel, SafetyLevel.caution);
      findings.add(
        RuleTriggerFinding(
          id: 'diet_lowsugar_${product.id}',
          title: 'Low-Sugar Preference Notice',
          explanation:
              'Sugar exceeds ${diabetesSugarAlertThresholdG.toStringAsFixed(0)}g for your low-sugar dietary preference.',
          supportingFact: 'Dietary preference: Low-Sugar lifestyle',
          level: SafetyLevel.caution,
          isPersonalized: true,
        ),
      );
    } else if (profile.dietaryPreference == DietaryPreference.glutenFree) {
      final glutenIngs = ingredients.where((i) => i.isGlutenSource).toList();
      if (glutenIngs.isNotEmpty) {
        highestLevel = _maxLevel(highestLevel, SafetyLevel.highConcern);
        findings.add(
          RuleTriggerFinding(
            id: 'diet_gluten_${product.id}',
            title: 'Gluten-Free Preference Notice',
            explanation:
                'Contains ${glutenIngs.map((e) => e.name).join(', ')} (gluten-containing grain).',
            supportingFact: 'Dietary preference: Gluten-Free',
            level: SafetyLevel.highConcern,
            isPersonalized: true,
          ),
        );
      }
    }

    final summary = !profile.hasAnyConfiguredCondition
        ? 'No personal health preferences configured yet. Add allergies or conditions in Health Profile for tailored checks.'
        : findings.isEmpty
            ? 'No personalized conflicts matched your current health profile settings.'
            : '${findings.length} personalized ${findings.length == 1 ? 'consideration' : 'considerations'} matched your profile.';

    return PersonalizedAssessment(
      level: highestLevel,
      matchedAllergens: matchedAllergens,
      findings: findings,
      summary: summary,
      recommendsProfessionalReview: needsPro,
    );
  }

  RegulatoryAssessment _evaluateRegulatory({
    required Product product,
    required List<SafetyAlertItem> activeAlerts,
  }) {
    final matchingRecall = activeAlerts.where(
      (a) =>
          a.affectedProductId == product.id &&
          a.type == SafetyAlertType.verifiedRecall,
    );
    if (matchingRecall.isNotEmpty) {
      final alert = matchingRecall.first;
      return RegulatoryAssessment(
        status: RegulatoryStatusType.simulatedRecall,
        sourceName: alert.source,
        note: alert.description,
        affectedBatch: alert.affectedBatch ?? product.demoNoticeBatch,
        noticeDate: alert.publishedAt,
      );
    }

    final matchingAdvisory = activeAlerts.where(
      (a) =>
          a.affectedProductId == product.id &&
          a.type == SafetyAlertType.officialWarning,
    );
    if (matchingAdvisory.isNotEmpty) {
      final alert = matchingAdvisory.first;
      return RegulatoryAssessment(
        status: RegulatoryStatusType.advisoryWatch,
        sourceName: alert.source,
        note: alert.description,
        affectedBatch: alert.affectedBatch,
        noticeDate: alert.publishedAt,
      );
    }

    return RegulatoryAssessment(
      status: RegulatoryStatusType.noActiveNotice,
      sourceName: 'JeevanCheck Sample Registry (Demo)',
      note:
          'No active simulated recalls recorded for this demo item. Always check official regulator portals for live notices.',
      noticeDate: product.lastUpdated,
    );
  }

  SafetyLevel _maxLevel(SafetyLevel a, SafetyLevel b) {
    const order = {
      SafetyLevel.safe: 0,
      SafetyLevel.incomplete: 1,
      SafetyLevel.caution: 2,
      SafetyLevel.highConcern: 3,
      SafetyLevel.critical: 4,
    };
    return (order[a] ?? 0) >= (order[b] ?? 0) ? a : b;
  }
}
