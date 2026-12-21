import 'dart:convert';
import 'package:equatable/equatable.dart';

enum AllergySeverity {
  mild('Mild sensitivity'),
  moderate('Moderate reaction'),
  severe('Severe / Anaphylaxis risk');

  const AllergySeverity(this.label);

  final String label;
}

class AllergyEntry extends Equatable {
  const AllergyEntry({
    required this.name,
    this.severity = AllergySeverity.moderate,
    this.isCustom = false,
  });

  final String name;
  final AllergySeverity severity;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'name': name,
        'severity': severity.name,
        'isCustom': isCustom,
      };

  factory AllergyEntry.fromJson(Map<String, dynamic> json) {
    return AllergyEntry(
      name: json['name'] as String? ?? '',
      severity: AllergySeverity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => AllergySeverity.moderate,
      ),
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [name, severity, isCustom];
}

enum AgeGroup {
  child('Child (Under 12)'),
  teen('Teen (12–17)'),
  adult('Adult (18–59)'),
  senior('Senior (60+)');

  const AgeGroup(this.label);

  final String label;
}

enum DietaryPreference {
  none('No specific restriction'),
  vegetarian('Vegetarian'),
  vegan('Vegan'),
  eggetarian('Eggetarian'),
  nonVegetarian('Non-vegetarian'),
  jain('Jain'),
  glutenFree('Gluten-Free'),
  lowSugar('Low-Sugar lifestyle'),
  other('Other');

  const DietaryPreference(this.label);

  final String label;
}

class HealthProfile extends Equatable {
  const HealthProfile({
    this.fullName = '',
    this.dateOfBirth,
    this.gender = '',
    this.country = 'India',
    this.ageGroup = AgeGroup.adult,
    this.preferredLanguage = 'English',
    this.dietaryPreference = DietaryPreference.vegetarian,
    this.customDietaryNote = '',
    this.hasDiabetes = false,
    this.hasHighBloodPressure = false,
    this.hasHeartConcerns = false,
    this.hasHighCholesterol = false,
    this.isPregnantOrNursing = false,
    this.hasSensitiveSkin = false,
    this.noKnownConditions = false,
    this.allergies = const [],
    this.intolerances = const [],
    this.otherConsiderations = const [],
    this.privacyConsentAccepted = true,
  });

  final String fullName;
  final DateTime? dateOfBirth;
  final String gender;
  final String country;
  final AgeGroup ageGroup;
  final String preferredLanguage;
  final DietaryPreference dietaryPreference;
  final String customDietaryNote;
  final bool hasDiabetes;
  final bool hasHighBloodPressure;
  final bool hasHeartConcerns;
  final bool hasHighCholesterol;
  final bool isPregnantOrNursing;
  final bool hasSensitiveSkin;
  final bool noKnownConditions;
  final List<AllergyEntry> allergies;
  final List<String> intolerances;
  final List<String> otherConsiderations;
  final bool privacyConsentAccepted;

  bool get hasAnyConfiguredCondition =>
      hasDiabetes ||
      hasHighBloodPressure ||
      hasHeartConcerns ||
      hasHighCholesterol ||
      isPregnantOrNursing ||
      hasSensitiveSkin ||
      allergies.isNotEmpty ||
      intolerances.isNotEmpty ||
      otherConsiderations.isNotEmpty ||
      dietaryPreference != DietaryPreference.none;

  int get completionPercentage {
    var score = 0;
    if (fullName.trim().isNotEmpty || dateOfBirth != null) score += 20;
    if (country.trim().isNotEmpty && preferredLanguage.isNotEmpty) score += 20;
    if (hasDiabetes ||
        hasHighBloodPressure ||
        hasHeartConcerns ||
        hasHighCholesterol ||
        isPregnantOrNursing ||
        hasSensitiveSkin ||
        noKnownConditions ||
        otherConsiderations.isNotEmpty) {
      score += 20;
    }
    if (allergies.isNotEmpty || intolerances.isNotEmpty) score += 20;
    if (dietaryPreference != DietaryPreference.none) score += 20;
    return score.clamp(20, 100);
  }

  HealthProfile copyWith({
    String? fullName,
    DateTime? dateOfBirth,
    bool clearDob = false,
    String? gender,
    String? country,
    AgeGroup? ageGroup,
    String? preferredLanguage,
    DietaryPreference? dietaryPreference,
    String? customDietaryNote,
    bool? hasDiabetes,
    bool? hasHighBloodPressure,
    bool? hasHeartConcerns,
    bool? hasHighCholesterol,
    bool? isPregnantOrNursing,
    bool? hasSensitiveSkin,
    bool? noKnownConditions,
    List<AllergyEntry>? allergies,
    List<String>? intolerances,
    List<String>? otherConsiderations,
    bool? privacyConsentAccepted,
  }) {
    return HealthProfile(
      fullName: fullName ?? this.fullName,
      dateOfBirth: clearDob ? null : (dateOfBirth ?? this.dateOfBirth),
      gender: gender ?? this.gender,
      country: country ?? this.country,
      ageGroup: ageGroup ?? this.ageGroup,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      customDietaryNote: customDietaryNote ?? this.customDietaryNote,
      hasDiabetes: hasDiabetes ?? this.hasDiabetes,
      hasHighBloodPressure: hasHighBloodPressure ?? this.hasHighBloodPressure,
      hasHeartConcerns: hasHeartConcerns ?? this.hasHeartConcerns,
      hasHighCholesterol: hasHighCholesterol ?? this.hasHighCholesterol,
      isPregnantOrNursing: isPregnantOrNursing ?? this.isPregnantOrNursing,
      hasSensitiveSkin: hasSensitiveSkin ?? this.hasSensitiveSkin,
      noKnownConditions: noKnownConditions ?? this.noKnownConditions,
      allergies: allergies ?? this.allergies,
      intolerances: intolerances ?? this.intolerances,
      otherConsiderations: otherConsiderations ?? this.otherConsiderations,
      privacyConsentAccepted:
          privacyConsentAccepted ?? this.privacyConsentAccepted,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'gender': gender,
        'country': country,
        'ageGroup': ageGroup.name,
        'preferredLanguage': preferredLanguage,
        'dietaryPreference': dietaryPreference.name,
        'customDietaryNote': customDietaryNote,
        'hasDiabetes': hasDiabetes,
        'hasHighBloodPressure': hasHighBloodPressure,
        'hasHeartConcerns': hasHeartConcerns,
        'hasHighCholesterol': hasHighCholesterol,
        'isPregnantOrNursing': isPregnantOrNursing,
        'hasSensitiveSkin': hasSensitiveSkin,
        'noKnownConditions': noKnownConditions,
        'allergies': allergies.map((a) => a.toJson()).toList(),
        'intolerances': intolerances,
        'otherConsiderations': otherConsiderations,
        'privacyConsentAccepted': privacyConsentAccepted,
      };

  factory HealthProfile.fromJson(Map<String, dynamic> json) {
    return HealthProfile(
      fullName: json['fullName'] as String? ?? '',
      dateOfBirth: DateTime.tryParse(json['dateOfBirth'] as String? ?? ''),
      gender: json['gender'] as String? ?? '',
      country: json['country'] as String? ?? 'India',
      ageGroup: AgeGroup.values.firstWhere(
        (e) => e.name == json['ageGroup'],
        orElse: () => AgeGroup.adult,
      ),
      preferredLanguage: json['preferredLanguage'] as String? ?? 'English',
      dietaryPreference: DietaryPreference.values.firstWhere(
        (e) => e.name == json['dietaryPreference'],
        orElse: () => DietaryPreference.vegetarian,
      ),
      customDietaryNote: json['customDietaryNote'] as String? ?? '',
      hasDiabetes: json['hasDiabetes'] as bool? ?? false,
      hasHighBloodPressure: json['hasHighBloodPressure'] as bool? ?? false,
      hasHeartConcerns: json['hasHeartConcerns'] as bool? ?? false,
      hasHighCholesterol: json['hasHighCholesterol'] as bool? ?? false,
      isPregnantOrNursing: json['isPregnantOrNursing'] as bool? ?? false,
      hasSensitiveSkin: json['hasSensitiveSkin'] as bool? ?? false,
      noKnownConditions: json['noKnownConditions'] as bool? ?? false,
      allergies: (json['allergies'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AllergyEntry.fromJson)
          .toList(),
      intolerances: (json['intolerances'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      otherConsiderations:
          (json['otherConsiderations'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      privacyConsentAccepted: json['privacyConsentAccepted'] as bool? ?? true,
    );
  }

  String encode() => jsonEncode(toJson());

  static HealthProfile? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return HealthProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        fullName,
        dateOfBirth,
        gender,
        country,
        ageGroup,
        preferredLanguage,
        dietaryPreference,
        customDietaryNote,
        hasDiabetes,
        hasHighBloodPressure,
        hasHeartConcerns,
        hasHighCholesterol,
        isPregnantOrNursing,
        hasSensitiveSkin,
        noKnownConditions,
        allergies,
        intolerances,
        otherConsiderations,
        privacyConsentAccepted,
      ];
}
