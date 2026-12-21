import '../shared/models/health_profile.dart';

abstract final class MockHealthProfiles {
  static const HealthProfile defaultDemoProfile = HealthProfile(
    fullName: 'Praveen',
    country: 'India',
    ageGroup: AgeGroup.adult,
    preferredLanguage: 'English',
    dietaryPreference: DietaryPreference.vegetarian,
    hasDiabetes: true,
    hasHighBloodPressure: false,
    hasHeartConcerns: false,
    hasHighCholesterol: false,
    isPregnantOrNursing: false,
    hasSensitiveSkin: true,
    allergies: [
      AllergyEntry(
        name: 'Peanuts',
        severity: AllergySeverity.severe,
      ),
    ],
    intolerances: ['Lactose'],
    otherConsiderations: ['Prefer low added sugar options'],
    privacyConsentAccepted: true,
  );

  static const List<String> commonAllergensCatalog = [
    'Peanuts',
    'Tree nuts',
    'Milk',
    'Soy',
    'Gluten',
    'Eggs',
    'Seafood',
    'Sesame',
    'Wheat',
    'Fragrance',
    'Sulfites',
  ];

  static const List<String> commonIntolerancesCatalog = [
    'Lactose',
    'Caffeine sensitivity',
    'Artificial dyes',
    'Fructose',
    'MSG sensitivity',
  ];
}
