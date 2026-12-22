import 'package:equatable/equatable.dart';

import 'product_models.dart';

enum SafetyLevel {
  safe('Low Concern', 'No major demo rule flags'),
  caution('Caution Advised', 'Moderate considerations detected'),
  highConcern('High Concern', 'Notable thresholds or alerts triggered'),
  critical('Verified Recall / Critical', 'Demo recall or urgent allergen match'),
  incomplete('Incomplete Data', 'Verify missing label details');

  const SafetyLevel(this.label, this.shortSubtitle);

  final String label;
  final String shortSubtitle;
}

enum RegulatoryStatusType {
  noActiveNotice('No Active Demo Recall Notice'),
  advisoryWatch('Demo Consumer Advisory'),
  simulatedRecall('Simulated Batch Recall (Demo)');

  const RegulatoryStatusType(this.label);

  final String label;
}

enum ExpiryStatus {
  valid('Not Yet Expired'),
  expiringSoon('Expiring Soon'),
  expired('Expired'),
  notDetected('Date Not Detected');

  const ExpiryStatus(this.label);

  final String label;
}

class RuleTriggerFinding extends Equatable {
  const RuleTriggerFinding({
    required this.id,
    required this.title,
    required this.explanation,
    required this.supportingFact,
    required this.level,
    required this.isPersonalized,
    this.requiresProfessionalAdvice = false,
  });

  final String id;
  final String title;
  final String explanation;
  final String supportingFact;
  final SafetyLevel level;
  final bool isPersonalized;
  final bool requiresProfessionalAdvice;

  @override
  List<Object?> get props => [
        id,
        title,
        explanation,
        supportingFact,
        level,
        isPersonalized,
        requiresProfessionalAdvice,
      ];
}

class GeneralAssessment extends Equatable {
  const GeneralAssessment({
    required this.level,
    required this.clarityScore,
    required this.headline,
    required this.summary,
    required this.findings,
    required this.dataComplete,
  });

  final SafetyLevel level;
  final int clarityScore; // 0-100 illustrative index, never a medical score
  final String headline;
  final String summary;
  final List<RuleTriggerFinding> findings;
  final bool dataComplete;

  @override
  List<Object?> get props => [
        level,
        clarityScore,
        headline,
        summary,
        findings,
        dataComplete,
      ];
}

class PersonalizedAssessment extends Equatable {
  const PersonalizedAssessment({
    required this.level,
    required this.matchedAllergens,
    required this.findings,
    required this.summary,
    required this.recommendsProfessionalReview,
  });

  final SafetyLevel level;
  final List<String> matchedAllergens;
  final List<RuleTriggerFinding> findings;
  final String summary;
  final bool recommendsProfessionalReview;

  bool get hasAlerts => findings.isNotEmpty || matchedAllergens.isNotEmpty;

  @override
  List<Object?> get props => [
        level,
        matchedAllergens,
        findings,
        summary,
        recommendsProfessionalReview,
      ];
}

class RegulatoryAssessment extends Equatable {
  const RegulatoryAssessment({
    required this.status,
    required this.sourceName,
    required this.note,
    this.affectedBatch,
    this.noticeDate,
  });

  final RegulatoryStatusType status;
  final String sourceName;
  final String note;
  final String? affectedBatch;
  final DateTime? noticeDate;

  @override
  List<Object?> get props => [
        status,
        sourceName,
        note,
        affectedBatch,
        noticeDate,
      ];
}

class ProductAnalysisResult extends Equatable {
  const ProductAnalysisResult({
    required this.productId,
    required this.rulesVersion,
    required this.analyzedAt,
    required this.general,
    required this.personalized,
    required this.regulatory,
    required this.expiryStatus,
    required this.disclaimer,
    this.nutritionInterpretation,
    this.aiIngredients = const [],
    this.suggestedActions = const [],
    this.questionsForProfessional = const [],
    this.evidenceReferences = const [],
    this.aiConfidenceNote,
    this.aiProviderUsed,
  });

  final String productId;
  final String rulesVersion;
  final DateTime analyzedAt;
  final GeneralAssessment general;
  final PersonalizedAssessment personalized;
  final RegulatoryAssessment regulatory;
  final ExpiryStatus expiryStatus;
  final String disclaimer;
  final String? nutritionInterpretation;
  final List<IngredientInfo> aiIngredients;
  final List<String> suggestedActions;
  final List<String> questionsForProfessional;
  final List<String> evidenceReferences;
  final String? aiConfidenceNote;
  final String? aiProviderUsed;

  SafetyLevel get overallDisplayLevel {
    if (regulatory.status == RegulatoryStatusType.simulatedRecall) {
      return SafetyLevel.critical;
    }
    if (personalized.matchedAllergens.isNotEmpty) {
      return SafetyLevel.critical;
    }
    if (general.level == SafetyLevel.incomplete) {
      return SafetyLevel.incomplete;
    }
    final ranks = <SafetyLevel, int>{
      SafetyLevel.safe: 1,
      SafetyLevel.incomplete: 2,
      SafetyLevel.caution: 3,
      SafetyLevel.highConcern: 4,
      SafetyLevel.critical: 5,
    };
    return (ranks[personalized.level] ?? 0) > (ranks[general.level] ?? 0)
        ? personalized.level
        : general.level;
  }

  @override
  List<Object?> get props => [
        productId,
        rulesVersion,
        analyzedAt,
        general,
        personalized,
        regulatory,
        expiryStatus,
        disclaimer,
        nutritionInterpretation,
        aiIngredients,
        suggestedActions,
        questionsForProfessional,
        evidenceReferences,
        aiConfidenceNote,
        aiProviderUsed,
      ];
}
