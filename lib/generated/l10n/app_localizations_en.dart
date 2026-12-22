// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'JeevanCheck';

  @override
  String get tagline => 'Because Every Life Deserves Clarity.';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navScan => 'Scan';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get getStarted => 'Get Started';

  @override
  String get alreadyHaveAccountLogin => 'Already have an account? Login';

  @override
  String get onboardingTitle1 => 'Know What You Consume.';

  @override
  String get onboardingDesc1 =>
      'See ingredients clearly without reading small print.';

  @override
  String get onboardingTag1 => 'Clear Labels';

  @override
  String get onboardingTitle2 => 'Insights That Understand You.';

  @override
  String get onboardingDesc2 =>
      'Alerts matched to your sugar, BP, allergies, and diet.';

  @override
  String get onboardingTag2 => 'Your Health First';

  @override
  String get onboardingTitle3 => 'Make Smarter Everyday Choices.';

  @override
  String get onboardingDesc3 =>
      'Point camera, scan pack, or listen calmly in your language.';

  @override
  String get onboardingTag3 => 'Scan & Listen';

  @override
  String get onboardingTitle4 =>
      'Your Journey to Better Awareness Starts Here.';

  @override
  String get onboardingDesc4 =>
      'Create your free account and scan with peace of mind.';

  @override
  String get onboardingTag4 => 'Ready to Begin';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginTitle => 'Login';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get forgotPasswordCta => 'Forgot Password?';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get loginButton => 'Login';

  @override
  String get registerButton => 'Create Account';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get resendResetLink => 'Resend Link';

  @override
  String get termsAgreement =>
      'I agree to the Terms of Service and Privacy Policy';

  @override
  String get homeHeroHeadline => 'Know What\'s Inside.';

  @override
  String get homeHeroDescription =>
      'Point your camera at any pack and hear if it fits you.';

  @override
  String get scanAProduct => 'Scan a Product';

  @override
  String get scanFood => 'Scan Food';

  @override
  String get scanMedicine => 'Scan Medicine';

  @override
  String get scanCosmetics => 'Scan Cosmetics';

  @override
  String get searchProduct => 'Search Product';

  @override
  String get healthAwarenessTitle => 'Health Awareness';

  @override
  String get recentScans => 'Recent Scans';

  @override
  String get savedProducts => 'Saved Products';

  @override
  String get ingredientExplorer => 'Ingredient Explorer';

  @override
  String get popularIngredients => 'Popular Ingredients';

  @override
  String get healthTipsTitle => 'Health Awareness Tips';

  @override
  String get verdictSafe => 'SAFE FOR YOUR PREFERENCES';

  @override
  String get verdictCaution => 'CAUTION';

  @override
  String get verdictNotRecommended => 'NOT RECOMMENDED FOR YOUR PROFILE';

  @override
  String get verdictIncomplete => 'INCOMPLETE LABEL DATA';

  @override
  String get whyAttention => 'Why this product needs your attention';

  @override
  String get nutritionDashboard => 'Nutrition Dashboard';

  @override
  String get ingredientsBreakdown => 'Ingredients Breakdown';

  @override
  String get aiRecommendations => 'AI Recommendations';

  @override
  String get saveProduct => 'Save Product';

  @override
  String get savedProductDone => 'Saved';

  @override
  String get scanAnother => 'Scan Another';

  @override
  String get shareResult => 'Share Result';

  @override
  String get listenToAnalysis => 'Listen';

  @override
  String get consumerComplaints => 'Consumer Complaint Generator';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get medicalDisclaimerShort =>
      'Informational only — not medical advice.';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name!';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name!';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name!';
  }

  @override
  String get quickActionsTitle => 'What to Check?';

  @override
  String get viewAll => 'See All';

  @override
  String get voiceHelp => 'Voice Help';

  @override
  String get exploreTitle => 'Explore Products';

  @override
  String get compareTitle => 'Compare Products';

  @override
  String get compareLabel => 'Compare';

  @override
  String get historyTitle => 'Scan History';

  @override
  String get clearHistory => 'Clear All';

  @override
  String get searchHint => 'Search food, medicine, or cream...';

  @override
  String get filterAll => 'All';

  @override
  String get healthProfileTitle => 'Health Profile';

  @override
  String get healthProfileSetupTitle => 'Health Profile Setup';

  @override
  String healthCompleteLabel(int percent) {
    return '$percent% set up';
  }

  @override
  String get editProfile => 'Edit';

  @override
  String get profileToolsTitle => 'Profile & Help';

  @override
  String get guestModeLabel => 'Guest Mode';

  @override
  String get replayIntro => 'View Intro Guide';

  @override
  String get logoutLabel => 'Logout';

  @override
  String get voiceSpeedLabel => 'Voice Speed';

  @override
  String get voiceSpeedSlow => 'Very Slow';

  @override
  String get voiceSpeedCalm => 'Calm';

  @override
  String get voiceSpeedNormal => 'Normal';

  @override
  String get testVoiceLabel => 'Listen to Sample Voice';

  @override
  String get testVoiceSample =>
      'Namaste. JeevanCheck speaks slowly and clearly in English.';

  @override
  String get notificationsTitle => 'Alerts & Updates';

  @override
  String get scannerTitle => 'Scan a Product';

  @override
  String get modeCamera => 'Camera Label';

  @override
  String get modeGallery => 'Gallery Photo';

  @override
  String get modeBarcode => 'Barcode / Name';

  @override
  String get tapToListen => 'Tap to Listen';

  @override
  String get stopListening => 'Stop';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get resumeLabel => 'Play';

  @override
  String get nutritionCalories => 'Calories';

  @override
  String get nutritionSugar => 'Sugar';

  @override
  String get nutritionSalt => 'Salt';

  @override
  String get nutritionFat => 'Fat';

  @override
  String get nutritionProtein => 'Protein';

  @override
  String get nutritionFibre => 'Fibre';

  @override
  String get detailsToggle => 'See Full Details';

  @override
  String get caloriesPerServingUnit => 'kcal';

  @override
  String get gramsUnit => 'g';

  @override
  String get mgUnit => 'mg';

  @override
  String get askAiTitle => 'Ask Questions';

  @override
  String get safetyAlertsLabel => 'Safety Alerts';

  @override
  String get privacyDataLabel => 'Privacy & Data';

  @override
  String get accessibilityLabel => 'Text & Display';

  @override
  String get helpSupportLabel => 'Help Guide';

  @override
  String get aboutAppLabel => 'About App';

  @override
  String get deleteAccountLabel => 'Delete Account';

  @override
  String get conditionDiabetes => 'Sugar / Diabetes';

  @override
  String get conditionBp => 'Blood Pressure';

  @override
  String get conditionHeart => 'Heart Care';

  @override
  String get conditionCholesterol => 'Cholesterol';

  @override
  String get conditionPregnancy => 'Pregnancy / Nursing';

  @override
  String get conditionSkin => 'Sensitive Skin';

  @override
  String get allergyLabel => 'Allergies';

  @override
  String get dietLabel => 'Food Type';

  @override
  String get noItemsFound => 'Nothing here yet';

  @override
  String get scanNowCta => 'Scan Now';

  @override
  String get noAccountCreateOne => 'New user? Create Account';

  @override
  String get signInSubtext => 'Check labels safely for you and your family.';

  @override
  String get signUpSubtext => 'Free account for personalized alerts.';

  @override
  String get wishMorning => 'Good morning';

  @override
  String get wishAfternoon => 'Good afternoon';

  @override
  String get wishEvening => 'Good evening';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get productIntelligenceTitle => 'Product Intelligence';

  @override
  String get couldNotLoadProduct => 'Could Not Load Product';

  @override
  String get reportActionLabel => 'Report';

  @override
  String get savedTooltip => 'Saved';

  @override
  String get saveTooltip => 'Save';

  @override
  String get scannedPrefix => 'Scanned';

  @override
  String get keyTakeawaysTitle => 'Key Takeaways';

  @override
  String get labelClarityIndex => 'Label Clarity Index (Informational)';

  @override
  String get servingContextPrefix => 'Serving context';

  @override
  String get saturatedFatShort => 'Sat. Fat';

  @override
  String get chartSugar => 'Sugar';

  @override
  String get chartFat => 'Fat';

  @override
  String get chartSatFat => 'Sat.Fat';

  @override
  String get chartSalt => 'Salt*';

  @override
  String get personalizedHealthAnalysisTitle => 'Personalized Health Analysis';

  @override
  String get checkPersonalNotes => 'Check Personal Notes';

  @override
  String get alignedWithProfile => 'Aligned With Profile';

  @override
  String get allergenMatchPrefix => 'Allergen Match';

  @override
  String get ingredientIntelligenceTitle => 'Ingredient Intelligence';

  @override
  String get tapIngredientDetails =>
      'Tap any ingredient for details or open Ingredient Explorer';

  @override
  String get explorerActionLabel => 'Explorer';

  @override
  String get fullIngredientProfileLink => 'Full Ingredient Profile ->';

  @override
  String get medicineLabelInfoTitle => 'Medicine Label Information';

  @override
  String get activeIngredientsLabelText => 'Active Ingredients / Label Text';

  @override
  String get printedPackageGuidance => 'Printed Package Guidance';

  @override
  String get manufacturerLabel => 'Manufacturer';

  @override
  String get batchLabel => 'Batch';

  @override
  String get expiryLabel => 'Expiry';

  @override
  String get checkPackLabel => 'Check pack';

  @override
  String get medicineBannerShort =>
      'Never change prescribed medicine or dosage without a doctor or pharmacist';

  @override
  String get medicineDisclaimerFull =>
      'Informational support only. Never modify or discontinue prescribed medications based on app output. Consult a qualified doctor or pharmacist.';

  @override
  String get cosmeticLabelInfoTitle => 'Cosmetic Label & Skin Awareness';

  @override
  String get cosmeticBannerShort =>
      'Sensitivity notes only — patch test recommended';

  @override
  String get cosmeticDisclaimerFull =>
      'Informational only. This analysis does not guarantee dermatological suitability. Discontinue use and consult a dermatologist if irritation occurs.';

  @override
  String get dataSourceVerificationTitle =>
      'Data Source & Verification Details';

  @override
  String get recallCheckPrefix => 'Recall Check';

  @override
  String get sourcePrefix => 'Source';

  @override
  String get confidencePrefix => 'Confidence';

  @override
  String get updatedPrefix => 'Updated';

  @override
  String get missingPrefix => 'Missing';

  @override
  String get demoBatchRecallPrefix => 'Demo Batch Recall';

  @override
  String get confidenceWord => 'confidence';

  @override
  String get tapForSourceRecall => 'Tap for source & recall details';

  @override
  String get of100Label => 'of 100';

  @override
  String get askAiPromptSugar => 'Is sugar high?';

  @override
  String get askAiPromptAllergies => 'Safe for allergies?';

  @override
  String get askAiPromptAdditives => 'Explain additives';

  @override
  String get askAiPromptExpiry => 'Check expiry';

  @override
  String get askAiInputHint => 'Ask a simple question...';

  @override
  String get askActionButton => 'Ask';

  @override
  String get reportLabelChangeTitle => 'Report Label Change';

  @override
  String get reportLabelHint => 'What looks different on the pack?';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get sendButton => 'Send';

  @override
  String get feedbackRecordedMsg => 'Feedback recorded. Thank you.';

  @override
  String get shareSummaryTitle => 'Share Summary';

  @override
  String get copySummaryButton => 'Copy Summary';

  @override
  String get copiedToClipboardMsg => 'Copied to clipboard.';

  @override
  String get readingSectionProgress => 'Reading section';

  @override
  String get fullSpeechComplete => 'Completed full report';

  @override
  String get purposeCommonCategoriesTitle => 'Purpose & Common Categories';

  @override
  String get purposePrefix => 'Purpose';

  @override
  String get commonCategoriesPrefix => 'Common Categories';

  @override
  String get commonNamesAliasesTitle => 'Common Names / Aliases';

  @override
  String get potentialConsiderationsTitle =>
      'Potential Considerations & Evidence';

  @override
  String get sourcesUncertaintyTitle => 'Sources & Uncertainty';

  @override
  String sourcesUncertaintyBody(String source) {
    return 'Reference: $source. Safety thresholds depend on concentration, overall diet, and individual sensitivity.';
  }

  @override
  String get productsContainingThisTitle => 'Products Containing This';

  @override
  String get allergenPrefix => 'Allergen';

  @override
  String get allergensPrefix => 'Allergens';

  @override
  String get defaultCategoriesFallback =>
      'Packaged Foods, Beverages & Personal Care';

  @override
  String get compareProductsTitle => 'Compare Products';

  @override
  String get comparisonFooterNote =>
      'Comparison combines sample data completeness, per-serving/per-100g values, and your current Health Profile preferences.';

  @override
  String get profileNoteBadge => 'Profile Note';

  @override
  String get clarityIndexDemo => 'Clarity Index (Demo)';

  @override
  String get servingSizeLabel => 'Serving Size';

  @override
  String get notApplicable => 'Not applicable';

  @override
  String get notDetected => 'Not detected';

  @override
  String get additivesListed => 'Additives Listed';

  @override
  String get noneListed => 'None listed';

  @override
  String get personalizedNotes => 'Personalized Notes';

  @override
  String get noProfileConflicts => 'No profile conflicts';

  @override
  String get dataSourceLabel => 'Data Source';

  @override
  String get viewFullAnalysis => 'Full Analysis';

  @override
  String get helpSupportSubtitle => 'How scanning & OCR checks work';

  @override
  String get helpSupportBody =>
      '1. Scan a barcode, camera label, or gallery image.\n2. Review and edit the extracted ingredients & nutrition before AI analysis.\n3. Keep your Health Profile updated for personalized guidance.';

  @override
  String get deleteAccountConfirmTitle => 'Delete Account?';

  @override
  String get deleteAccountConfirmMsg =>
      'This removes your account session, health profile, saved products, and history from this device.';

  @override
  String get privacyDataTitle => 'Privacy & Data';

  @override
  String get privacyDataSubtitle => 'Control local caching & health data';

  @override
  String get privacyDisclaimerTitle =>
      'Data minimization — remove health data anytime';

  @override
  String get privacyDisclaimerBody =>
      'JeevanCheck minimizes personal health attributes shared with AI services and lets you clear cached data or reset your health profile at any time.';

  @override
  String get saveLocalHistoryTitle => 'Save Scan History Locally';

  @override
  String get saveLocalHistorySub => 'Keep recent scanned items offline';

  @override
  String get crashDiagnosticsTitle => 'Anonymous Crash Diagnostics';

  @override
  String get crashDiagnosticsSub => 'Opt-in only';

  @override
  String get clearAllLocalDataBtn => 'Clear All Local Data';

  @override
  String get clearLocalDataConfirmTitle => 'Clear Local Data?';

  @override
  String get clearLocalDataConfirmMsg =>
      'Clears scan history, saved items, health preferences, and complaint drafts.';

  @override
  String get clearDataConfirmBtn => 'Clear Data';

  @override
  String get accessibilitySubtitle => 'Tailor readability, motion & contrast';

  @override
  String get reduceMotionTitle => 'Reduce Motion';

  @override
  String get reduceMotionSub => 'Turns off floating & pulse animations';

  @override
  String get highContrastTitle => 'High Contrast Borders & Text';

  @override
  String get highContrastSub => 'Makes borders & muted text easier to see';

  @override
  String get largeTextTitle => 'Extra Large Text Helper';

  @override
  String get largeTextSub => 'Makes labels and explanations larger';

  @override
  String get plainLanguageTitle => 'Plain-Language Explanations';

  @override
  String get plainLanguageSub => 'Shows simple everyday words first';

  @override
  String get verifyLabelTitle => 'Verify Extracted Label';

  @override
  String get verifyLabelSub => 'Check and fix OCR text before analysis';

  @override
  String get ocrDisclaimerBody =>
      'Only include numbers actually printed on the label. Blank nutrition fields remain marked as unverified.';

  @override
  String get productDetailsTitle => 'Product Details';

  @override
  String get productNameLabel => 'Product Name';

  @override
  String get brandOptionalLabel => 'Manufacturer / Brand (Optional)';

  @override
  String get categoryFieldLabel => 'Category';

  @override
  String get ingredientsCsvLabel => 'Ingredients (comma-separated)';

  @override
  String get allergensOptionalLabel => 'Declared Allergens (Optional)';

  @override
  String get nutritionFactsTitle =>
      'Nutrition Facts (Leave blank if not printed)';

  @override
  String get totalSugarG => 'Total Sugar (g)';

  @override
  String get addedSugarG => 'Added Sugar (g)';

  @override
  String get sodiumMg => 'Sodium (mg)';

  @override
  String get proteinG => 'Protein (g)';

  @override
  String get totalFatG => 'Total Fat (g)';

  @override
  String get saturatedFatG => 'Saturated Fat (g)';

  @override
  String get fiberG => 'Fiber (g)';

  @override
  String get medicineFieldsTitle => 'Medicine Label Fields';

  @override
  String get strengthFieldLabel => 'Strength (e.g. 500mg, 15mg/5ml)';

  @override
  String get printedDosageFieldLabel => 'Printed Dosage Instructions';

  @override
  String get cosmeticFieldsTitle => 'Cosmetic Label Fields';

  @override
  String get usageInstructionsFieldLabel => 'Usage Instructions';

  @override
  String get packageWarningsFieldLabel => 'Package Warnings';

  @override
  String get batchExpiryTitle => 'Batch & Expiry (Optional)';

  @override
  String get batchNumberFieldLabel => 'Batch Number';

  @override
  String get setExpiryDateBtn => 'Set Expiry Date';

  @override
  String get hideRawOcrBtn => 'Hide Raw OCR Text';

  @override
  String get viewRawOcrPrefix => 'View Raw OCR Text';

  @override
  String get analyzeProductBtn => 'Analyze Product';

  @override
  String get analyzingLabelTitle => 'Analyzing Label';

  @override
  String get analyzingLabelSub => 'Checking ingredients & preferences';

  @override
  String get analysisFailedTitle => 'Analysis Failed';

  @override
  String get interpretingLabelTitle => 'Interpreting Product Label...';

  @override
  String get interpretingLabelSub =>
      'Matching ingredients against your optional health preferences and nutrition context.';

  @override
  String get itemsCountSuffix => 'items';

  @override
  String get scansCountSuffix => 'scans';

  @override
  String get resetFilterLabel => 'Reset';

  @override
  String get noMatchingItems => 'No matching items';

  @override
  String get noMatchingItemsSub => 'Try another search or reset filters.';

  @override
  String get clearHistoryConfirmTitle => 'Clear Scan History?';

  @override
  String get clearAllConfirmBtn => 'Clear All';

  @override
  String get loadMoreBtn => 'Load More';

  @override
  String get workspaceSectionHeader => 'WORKSPACE';

  @override
  String get toolsExplorerSectionHeader => 'TOOLS & EXPLORER';

  @override
  String get settingsThemeSub => 'Settings & Theme';

  @override
  String get voiceAssistantLabel => 'Voice Assistant';

  @override
  String get allergenMatchChip => 'Match';

  @override
  String get analyzedPrefix => 'Analyzed';

  @override
  String get medicalDisclaimerFull =>
      'Informational guidance only, not medical advice. Never change prescribed treatment based solely on automated label analysis.';

  @override
  String get expiryCheckerTitle => 'Expiry Checker';

  @override
  String get expiryCheckerSub => 'Scan or enter dates';

  @override
  String get recentLabel => 'Recent';

  @override
  String get savedShortLabel => 'Saved';

  @override
  String get catalogLabel => 'Catalog';

  @override
  String get healthSafetyTipsTitle => 'Health & Safety Tips';

  @override
  String get browseCatalogLabel => 'Browse Catalog';

  @override
  String get exploreAllLabel => 'Explore All';

  @override
  String get matchesLabel => 'Matches';

  @override
  String get noMatchingProductsTitle => 'No matching products';

  @override
  String get noMatchingProductsSub =>
      'Try chocolate, noodles, sunscreen, or cough syrup.';

  @override
  String get guidedModeLabel => 'Guided';

  @override
  String get healthProfileSubtitle =>
      'Tailor product insights to your preferences';

  @override
  String get healthPreferencesSavedMsg => 'Health preferences saved.';

  @override
  String get useProfileOnScans => 'Use profile on scans';

  @override
  String get optionalConsentSub => 'Optional personalization consent';

  @override
  String get resetOptionalInfo => 'Reset Optional Info';

  @override
  String get resetProfileConfirmTitle => 'Reset Health Profile?';

  @override
  String get resetProfileConfirmMsg =>
      'Clears allergies, conditions & diet selections.';

  @override
  String get personalInfoTitle => 'Personal Information';

  @override
  String get nameFieldLabel => 'Name';

  @override
  String get ageGroupLabel => 'Age Group';

  @override
  String get genderOptionalLabel => 'Gender (Optional)';

  @override
  String get countryFieldLabel => 'Country';

  @override
  String get healthConditionsTitle => 'Health Conditions';

  @override
  String get noneSelectedRightNow => 'None selected right now';

  @override
  String get skipConditionAlertsSub => 'Skip condition-specific alerts';

  @override
  String get otherConditionsOptional => 'Other Conditions (Optional)';

  @override
  String get intolerancesLabel => 'Intolerances';

  @override
  String get severityLabel => 'Severity';

  @override
  String get addCustomAllergen => 'Add Custom Allergen';

  @override
  String get addButton => 'Add';

  @override
  String get specifyDietLabel => 'Specify Dietary Preference';

  @override
  String get reviewPreferencesTitle => 'Review Your Preferences';

  @override
  String get personalInfoShort => 'Personal Info';

  @override
  String get consentPersonalizeLabel => 'Consent to personalize scan insights';

  @override
  String get nyayaGuideTitle => 'NyayaGuide';

  @override
  String get nyayaGuideSub => 'Consumer Rights AI';

  @override
  String get askAiChatBtn => 'Ask AI Chat';

  @override
  String get draftComplaintBtn => 'Draft Complaint';

  @override
  String get genderPreferNot => 'Prefer not to say';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderOther => 'Other';

  @override
  String get appColorLabel => 'App Color Theme';

  @override
  String get appColorSubtitle => 'Applies to all screens';

  @override
  String get colorThemeEmerald => 'Emerald';

  @override
  String get colorThemeOcean => 'Ocean Blue';

  @override
  String get colorThemeRoyal => 'Royal Indigo';

  @override
  String get colorThemeBerry => 'Berry Rose';

  @override
  String get colorThemeTeal => 'Aqua Teal';

  @override
  String get colorThemeAmber => 'Warm Amber';

  @override
  String get nutritionCarbs => 'Carbs';

  @override
  String get backendAiTitle => 'AI Backend Server';

  @override
  String get backendAiSubtitle => 'Uses FastAPI Gemini Vision & Analysis';

  @override
  String get backendUrlLabel => 'Backend Server URL';

  @override
  String get testConnectionBtn => 'Test Connection';

  @override
  String get backendConnectedMsg => 'AI Backend connected & ready';

  @override
  String get backendOfflineMsg =>
      'Backend unreachable — using on-device fallback';
}
