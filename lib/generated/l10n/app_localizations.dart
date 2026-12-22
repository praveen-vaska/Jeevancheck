import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('te'),
  ];

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'JeevanCheck'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Because Every Life Deserves Clarity.'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @alreadyHaveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccountLogin;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Know What You Consume.'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'See ingredients clearly without reading small print.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTag1.
  ///
  /// In en, this message translates to:
  /// **'Clear Labels'**
  String get onboardingTag1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Insights That Understand You.'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Alerts matched to your sugar, BP, allergies, and diet.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTag2.
  ///
  /// In en, this message translates to:
  /// **'Your Health First'**
  String get onboardingTag2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Make Smarter Everyday Choices.'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Point camera, scan pack, or listen calmly in your language.'**
  String get onboardingDesc3;

  /// No description provided for @onboardingTag3.
  ///
  /// In en, this message translates to:
  /// **'Scan & Listen'**
  String get onboardingTag3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In en, this message translates to:
  /// **'Your Journey to Better Awareness Starts Here.'**
  String get onboardingTitle4;

  /// No description provided for @onboardingDesc4.
  ///
  /// In en, this message translates to:
  /// **'Create your free account and scan with peace of mind.'**
  String get onboardingDesc4;

  /// No description provided for @onboardingTag4.
  ///
  /// In en, this message translates to:
  /// **'Ready to Begin'**
  String get onboardingTag4;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @forgotPasswordCta.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordCta;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerButton;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @resendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Resend Link'**
  String get resendResetLink;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get termsAgreement;

  /// No description provided for @homeHeroHeadline.
  ///
  /// In en, this message translates to:
  /// **'Know What\'s Inside.'**
  String get homeHeroHeadline;

  /// No description provided for @homeHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at any pack and hear if it fits you.'**
  String get homeHeroDescription;

  /// No description provided for @scanAProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan a Product'**
  String get scanAProduct;

  /// No description provided for @scanFood.
  ///
  /// In en, this message translates to:
  /// **'Scan Food'**
  String get scanFood;

  /// No description provided for @scanMedicine.
  ///
  /// In en, this message translates to:
  /// **'Scan Medicine'**
  String get scanMedicine;

  /// No description provided for @scanCosmetics.
  ///
  /// In en, this message translates to:
  /// **'Scan Cosmetics'**
  String get scanCosmetics;

  /// No description provided for @searchProduct.
  ///
  /// In en, this message translates to:
  /// **'Search Product'**
  String get searchProduct;

  /// No description provided for @healthAwarenessTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Awareness'**
  String get healthAwarenessTitle;

  /// No description provided for @recentScans.
  ///
  /// In en, this message translates to:
  /// **'Recent Scans'**
  String get recentScans;

  /// No description provided for @savedProducts.
  ///
  /// In en, this message translates to:
  /// **'Saved Products'**
  String get savedProducts;

  /// No description provided for @ingredientExplorer.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Explorer'**
  String get ingredientExplorer;

  /// No description provided for @popularIngredients.
  ///
  /// In en, this message translates to:
  /// **'Popular Ingredients'**
  String get popularIngredients;

  /// No description provided for @healthTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Awareness Tips'**
  String get healthTipsTitle;

  /// No description provided for @verdictSafe.
  ///
  /// In en, this message translates to:
  /// **'SAFE FOR YOUR PREFERENCES'**
  String get verdictSafe;

  /// No description provided for @verdictCaution.
  ///
  /// In en, this message translates to:
  /// **'CAUTION'**
  String get verdictCaution;

  /// No description provided for @verdictNotRecommended.
  ///
  /// In en, this message translates to:
  /// **'NOT RECOMMENDED FOR YOUR PROFILE'**
  String get verdictNotRecommended;

  /// No description provided for @verdictIncomplete.
  ///
  /// In en, this message translates to:
  /// **'INCOMPLETE LABEL DATA'**
  String get verdictIncomplete;

  /// No description provided for @whyAttention.
  ///
  /// In en, this message translates to:
  /// **'Why this product needs your attention'**
  String get whyAttention;

  /// No description provided for @nutritionDashboard.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Dashboard'**
  String get nutritionDashboard;

  /// No description provided for @ingredientsBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Ingredients Breakdown'**
  String get ingredientsBreakdown;

  /// No description provided for @aiRecommendations.
  ///
  /// In en, this message translates to:
  /// **'AI Recommendations'**
  String get aiRecommendations;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save Product'**
  String get saveProduct;

  /// No description provided for @savedProductDone.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedProductDone;

  /// No description provided for @scanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan Another'**
  String get scanAnother;

  /// No description provided for @shareResult.
  ///
  /// In en, this message translates to:
  /// **'Share Result'**
  String get shareResult;

  /// No description provided for @listenToAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenToAnalysis;

  /// No description provided for @consumerComplaints.
  ///
  /// In en, this message translates to:
  /// **'Consumer Complaint Generator'**
  String get consumerComplaints;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @medicalDisclaimerShort.
  ///
  /// In en, this message translates to:
  /// **'Informational only — not medical advice.'**
  String get medicalDisclaimerShort;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}!'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}!'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}!'**
  String greetingEvening(String name);

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'What to Check?'**
  String get quickActionsTitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get viewAll;

  /// No description provided for @voiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Voice Help'**
  String get voiceHelp;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Products'**
  String get exploreTitle;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare Products'**
  String get compareTitle;

  /// No description provided for @compareLabel.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareLabel;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get historyTitle;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearHistory;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search food, medicine, or cream...'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @healthProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Profile'**
  String get healthProfileTitle;

  /// No description provided for @healthProfileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Profile Setup'**
  String get healthProfileSetupTitle;

  /// No description provided for @healthCompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% set up'**
  String healthCompleteLabel(int percent);

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editProfile;

  /// No description provided for @profileToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Help'**
  String get profileToolsTitle;

  /// No description provided for @guestModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestModeLabel;

  /// No description provided for @replayIntro.
  ///
  /// In en, this message translates to:
  /// **'View Intro Guide'**
  String get replayIntro;

  /// No description provided for @logoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutLabel;

  /// No description provided for @voiceSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice Speed'**
  String get voiceSpeedLabel;

  /// No description provided for @voiceSpeedSlow.
  ///
  /// In en, this message translates to:
  /// **'Very Slow'**
  String get voiceSpeedSlow;

  /// No description provided for @voiceSpeedCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get voiceSpeedCalm;

  /// No description provided for @voiceSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get voiceSpeedNormal;

  /// No description provided for @testVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Listen to Sample Voice'**
  String get testVoiceLabel;

  /// No description provided for @testVoiceSample.
  ///
  /// In en, this message translates to:
  /// **'Namaste. JeevanCheck speaks slowly and clearly in English.'**
  String get testVoiceSample;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts & Updates'**
  String get notificationsTitle;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a Product'**
  String get scannerTitle;

  /// No description provided for @modeCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera Label'**
  String get modeCamera;

  /// No description provided for @modeGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery Photo'**
  String get modeGallery;

  /// No description provided for @modeBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode / Name'**
  String get modeBarcode;

  /// No description provided for @tapToListen.
  ///
  /// In en, this message translates to:
  /// **'Tap to Listen'**
  String get tapToListen;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @pauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// No description provided for @resumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get resumeLabel;

  /// No description provided for @nutritionCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get nutritionCalories;

  /// No description provided for @nutritionSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get nutritionSugar;

  /// No description provided for @nutritionSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt'**
  String get nutritionSalt;

  /// No description provided for @nutritionFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get nutritionFat;

  /// No description provided for @nutritionProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get nutritionProtein;

  /// No description provided for @nutritionFibre.
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get nutritionFibre;

  /// No description provided for @detailsToggle.
  ///
  /// In en, this message translates to:
  /// **'See Full Details'**
  String get detailsToggle;

  /// No description provided for @caloriesPerServingUnit.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get caloriesPerServingUnit;

  /// No description provided for @gramsUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsUnit;

  /// No description provided for @mgUnit.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get mgUnit;

  /// No description provided for @askAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Questions'**
  String get askAiTitle;

  /// No description provided for @safetyAlertsLabel.
  ///
  /// In en, this message translates to:
  /// **'Safety Alerts'**
  String get safetyAlertsLabel;

  /// No description provided for @privacyDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacyDataLabel;

  /// No description provided for @accessibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Text & Display'**
  String get accessibilityLabel;

  /// No description provided for @helpSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Help Guide'**
  String get helpSupportLabel;

  /// No description provided for @aboutAppLabel.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutAppLabel;

  /// No description provided for @deleteAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountLabel;

  /// No description provided for @conditionDiabetes.
  ///
  /// In en, this message translates to:
  /// **'Sugar / Diabetes'**
  String get conditionDiabetes;

  /// No description provided for @conditionBp.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get conditionBp;

  /// No description provided for @conditionHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart Care'**
  String get conditionHeart;

  /// No description provided for @conditionCholesterol.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get conditionCholesterol;

  /// No description provided for @conditionPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy / Nursing'**
  String get conditionPregnancy;

  /// No description provided for @conditionSkin.
  ///
  /// In en, this message translates to:
  /// **'Sensitive Skin'**
  String get conditionSkin;

  /// No description provided for @allergyLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergyLabel;

  /// No description provided for @dietLabel.
  ///
  /// In en, this message translates to:
  /// **'Food Type'**
  String get dietLabel;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get noItemsFound;

  /// No description provided for @scanNowCta.
  ///
  /// In en, this message translates to:
  /// **'Scan Now'**
  String get scanNowCta;

  /// No description provided for @noAccountCreateOne.
  ///
  /// In en, this message translates to:
  /// **'New user? Create Account'**
  String get noAccountCreateOne;

  /// No description provided for @signInSubtext.
  ///
  /// In en, this message translates to:
  /// **'Check labels safely for you and your family.'**
  String get signInSubtext;

  /// No description provided for @signUpSubtext.
  ///
  /// In en, this message translates to:
  /// **'Free account for personalized alerts.'**
  String get signUpSubtext;

  /// No description provided for @wishMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get wishMorning;

  /// No description provided for @wishAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get wishAfternoon;

  /// No description provided for @wishEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get wishEvening;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @productIntelligenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Intelligence'**
  String get productIntelligenceTitle;

  /// No description provided for @couldNotLoadProduct.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Product'**
  String get couldNotLoadProduct;

  /// No description provided for @reportActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportActionLabel;

  /// No description provided for @savedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTooltip;

  /// No description provided for @saveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveTooltip;

  /// No description provided for @scannedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get scannedPrefix;

  /// No description provided for @keyTakeawaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Takeaways'**
  String get keyTakeawaysTitle;

  /// No description provided for @labelClarityIndex.
  ///
  /// In en, this message translates to:
  /// **'Label Clarity Index (Informational)'**
  String get labelClarityIndex;

  /// No description provided for @servingContextPrefix.
  ///
  /// In en, this message translates to:
  /// **'Serving context'**
  String get servingContextPrefix;

  /// No description provided for @saturatedFatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat. Fat'**
  String get saturatedFatShort;

  /// No description provided for @chartSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get chartSugar;

  /// No description provided for @chartFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get chartFat;

  /// No description provided for @chartSatFat.
  ///
  /// In en, this message translates to:
  /// **'Sat.Fat'**
  String get chartSatFat;

  /// No description provided for @chartSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt*'**
  String get chartSalt;

  /// No description provided for @personalizedHealthAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized Health Analysis'**
  String get personalizedHealthAnalysisTitle;

  /// No description provided for @checkPersonalNotes.
  ///
  /// In en, this message translates to:
  /// **'Check Personal Notes'**
  String get checkPersonalNotes;

  /// No description provided for @alignedWithProfile.
  ///
  /// In en, this message translates to:
  /// **'Aligned With Profile'**
  String get alignedWithProfile;

  /// No description provided for @allergenMatchPrefix.
  ///
  /// In en, this message translates to:
  /// **'Allergen Match'**
  String get allergenMatchPrefix;

  /// No description provided for @ingredientIntelligenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Intelligence'**
  String get ingredientIntelligenceTitle;

  /// No description provided for @tapIngredientDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap any ingredient for details or open Ingredient Explorer'**
  String get tapIngredientDetails;

  /// No description provided for @explorerActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get explorerActionLabel;

  /// No description provided for @fullIngredientProfileLink.
  ///
  /// In en, this message translates to:
  /// **'Full Ingredient Profile ->'**
  String get fullIngredientProfileLink;

  /// No description provided for @medicineLabelInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Label Information'**
  String get medicineLabelInfoTitle;

  /// No description provided for @activeIngredientsLabelText.
  ///
  /// In en, this message translates to:
  /// **'Active Ingredients / Label Text'**
  String get activeIngredientsLabelText;

  /// No description provided for @printedPackageGuidance.
  ///
  /// In en, this message translates to:
  /// **'Printed Package Guidance'**
  String get printedPackageGuidance;

  /// No description provided for @manufacturerLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturerLabel;

  /// No description provided for @batchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchLabel;

  /// No description provided for @expiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryLabel;

  /// No description provided for @checkPackLabel.
  ///
  /// In en, this message translates to:
  /// **'Check pack'**
  String get checkPackLabel;

  /// No description provided for @medicineBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Never change prescribed medicine or dosage without a doctor or pharmacist'**
  String get medicineBannerShort;

  /// No description provided for @medicineDisclaimerFull.
  ///
  /// In en, this message translates to:
  /// **'Informational support only. Never modify or discontinue prescribed medications based on app output. Consult a qualified doctor or pharmacist.'**
  String get medicineDisclaimerFull;

  /// No description provided for @cosmeticLabelInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Cosmetic Label & Skin Awareness'**
  String get cosmeticLabelInfoTitle;

  /// No description provided for @cosmeticBannerShort.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity notes only — patch test recommended'**
  String get cosmeticBannerShort;

  /// No description provided for @cosmeticDisclaimerFull.
  ///
  /// In en, this message translates to:
  /// **'Informational only. This analysis does not guarantee dermatological suitability. Discontinue use and consult a dermatologist if irritation occurs.'**
  String get cosmeticDisclaimerFull;

  /// No description provided for @dataSourceVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Source & Verification Details'**
  String get dataSourceVerificationTitle;

  /// No description provided for @recallCheckPrefix.
  ///
  /// In en, this message translates to:
  /// **'Recall Check'**
  String get recallCheckPrefix;

  /// No description provided for @sourcePrefix.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get sourcePrefix;

  /// No description provided for @confidencePrefix.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidencePrefix;

  /// No description provided for @updatedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updatedPrefix;

  /// No description provided for @missingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missingPrefix;

  /// No description provided for @demoBatchRecallPrefix.
  ///
  /// In en, this message translates to:
  /// **'Demo Batch Recall'**
  String get demoBatchRecallPrefix;

  /// No description provided for @confidenceWord.
  ///
  /// In en, this message translates to:
  /// **'confidence'**
  String get confidenceWord;

  /// No description provided for @tapForSourceRecall.
  ///
  /// In en, this message translates to:
  /// **'Tap for source & recall details'**
  String get tapForSourceRecall;

  /// No description provided for @of100Label.
  ///
  /// In en, this message translates to:
  /// **'of 100'**
  String get of100Label;

  /// No description provided for @askAiPromptSugar.
  ///
  /// In en, this message translates to:
  /// **'Is sugar high?'**
  String get askAiPromptSugar;

  /// No description provided for @askAiPromptAllergies.
  ///
  /// In en, this message translates to:
  /// **'Safe for allergies?'**
  String get askAiPromptAllergies;

  /// No description provided for @askAiPromptAdditives.
  ///
  /// In en, this message translates to:
  /// **'Explain additives'**
  String get askAiPromptAdditives;

  /// No description provided for @askAiPromptExpiry.
  ///
  /// In en, this message translates to:
  /// **'Check expiry'**
  String get askAiPromptExpiry;

  /// No description provided for @askAiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a simple question...'**
  String get askAiInputHint;

  /// No description provided for @askActionButton.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get askActionButton;

  /// No description provided for @reportLabelChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Label Change'**
  String get reportLabelChangeTitle;

  /// No description provided for @reportLabelHint.
  ///
  /// In en, this message translates to:
  /// **'What looks different on the pack?'**
  String get reportLabelHint;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendButton;

  /// No description provided for @feedbackRecordedMsg.
  ///
  /// In en, this message translates to:
  /// **'Feedback recorded. Thank you.'**
  String get feedbackRecordedMsg;

  /// No description provided for @shareSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Summary'**
  String get shareSummaryTitle;

  /// No description provided for @copySummaryButton.
  ///
  /// In en, this message translates to:
  /// **'Copy Summary'**
  String get copySummaryButton;

  /// No description provided for @copiedToClipboardMsg.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get copiedToClipboardMsg;

  /// No description provided for @readingSectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading section'**
  String get readingSectionProgress;

  /// No description provided for @fullSpeechComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed full report'**
  String get fullSpeechComplete;

  /// No description provided for @purposeCommonCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Purpose & Common Categories'**
  String get purposeCommonCategoriesTitle;

  /// No description provided for @purposePrefix.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purposePrefix;

  /// No description provided for @commonCategoriesPrefix.
  ///
  /// In en, this message translates to:
  /// **'Common Categories'**
  String get commonCategoriesPrefix;

  /// No description provided for @commonNamesAliasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Common Names / Aliases'**
  String get commonNamesAliasesTitle;

  /// No description provided for @potentialConsiderationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential Considerations & Evidence'**
  String get potentialConsiderationsTitle;

  /// No description provided for @sourcesUncertaintyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources & Uncertainty'**
  String get sourcesUncertaintyTitle;

  /// No description provided for @sourcesUncertaintyBody.
  ///
  /// In en, this message translates to:
  /// **'Reference: {source}. Safety thresholds depend on concentration, overall diet, and individual sensitivity.'**
  String sourcesUncertaintyBody(String source);

  /// No description provided for @productsContainingThisTitle.
  ///
  /// In en, this message translates to:
  /// **'Products Containing This'**
  String get productsContainingThisTitle;

  /// No description provided for @allergenPrefix.
  ///
  /// In en, this message translates to:
  /// **'Allergen'**
  String get allergenPrefix;

  /// No description provided for @allergensPrefix.
  ///
  /// In en, this message translates to:
  /// **'Allergens'**
  String get allergensPrefix;

  /// No description provided for @defaultCategoriesFallback.
  ///
  /// In en, this message translates to:
  /// **'Packaged Foods, Beverages & Personal Care'**
  String get defaultCategoriesFallback;

  /// No description provided for @compareProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare Products'**
  String get compareProductsTitle;

  /// No description provided for @comparisonFooterNote.
  ///
  /// In en, this message translates to:
  /// **'Comparison combines sample data completeness, per-serving/per-100g values, and your current Health Profile preferences.'**
  String get comparisonFooterNote;

  /// No description provided for @profileNoteBadge.
  ///
  /// In en, this message translates to:
  /// **'Profile Note'**
  String get profileNoteBadge;

  /// No description provided for @clarityIndexDemo.
  ///
  /// In en, this message translates to:
  /// **'Clarity Index (Demo)'**
  String get clarityIndexDemo;

  /// No description provided for @servingSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Serving Size'**
  String get servingSizeLabel;

  /// No description provided for @notApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get notApplicable;

  /// No description provided for @notDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get notDetected;

  /// No description provided for @additivesListed.
  ///
  /// In en, this message translates to:
  /// **'Additives Listed'**
  String get additivesListed;

  /// No description provided for @noneListed.
  ///
  /// In en, this message translates to:
  /// **'None listed'**
  String get noneListed;

  /// No description provided for @personalizedNotes.
  ///
  /// In en, this message translates to:
  /// **'Personalized Notes'**
  String get personalizedNotes;

  /// No description provided for @noProfileConflicts.
  ///
  /// In en, this message translates to:
  /// **'No profile conflicts'**
  String get noProfileConflicts;

  /// No description provided for @dataSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Data Source'**
  String get dataSourceLabel;

  /// No description provided for @viewFullAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Full Analysis'**
  String get viewFullAnalysis;

  /// No description provided for @helpSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How scanning & OCR checks work'**
  String get helpSupportSubtitle;

  /// No description provided for @helpSupportBody.
  ///
  /// In en, this message translates to:
  /// **'1. Scan a barcode, camera label, or gallery image.\n2. Review and edit the extracted ingredients & nutrition before AI analysis.\n3. Keep your Health Profile updated for personalized guidance.'**
  String get helpSupportBody;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'This removes your account session, health profile, saved products, and history from this device.'**
  String get deleteAccountConfirmMsg;

  /// No description provided for @privacyDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacyDataTitle;

  /// No description provided for @privacyDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Control local caching & health data'**
  String get privacyDataSubtitle;

  /// No description provided for @privacyDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Data minimization — remove health data anytime'**
  String get privacyDisclaimerTitle;

  /// No description provided for @privacyDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'JeevanCheck minimizes personal health attributes shared with AI services and lets you clear cached data or reset your health profile at any time.'**
  String get privacyDisclaimerBody;

  /// No description provided for @saveLocalHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Scan History Locally'**
  String get saveLocalHistoryTitle;

  /// No description provided for @saveLocalHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Keep recent scanned items offline'**
  String get saveLocalHistorySub;

  /// No description provided for @crashDiagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Anonymous Crash Diagnostics'**
  String get crashDiagnosticsTitle;

  /// No description provided for @crashDiagnosticsSub.
  ///
  /// In en, this message translates to:
  /// **'Opt-in only'**
  String get crashDiagnosticsSub;

  /// No description provided for @clearAllLocalDataBtn.
  ///
  /// In en, this message translates to:
  /// **'Clear All Local Data'**
  String get clearAllLocalDataBtn;

  /// No description provided for @clearLocalDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Local Data?'**
  String get clearLocalDataConfirmTitle;

  /// No description provided for @clearLocalDataConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Clears scan history, saved items, health preferences, and complaint drafts.'**
  String get clearLocalDataConfirmMsg;

  /// No description provided for @clearDataConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Clear Data'**
  String get clearDataConfirmBtn;

  /// No description provided for @accessibilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tailor readability, motion & contrast'**
  String get accessibilitySubtitle;

  /// No description provided for @reduceMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reduce Motion'**
  String get reduceMotionTitle;

  /// No description provided for @reduceMotionSub.
  ///
  /// In en, this message translates to:
  /// **'Turns off floating & pulse animations'**
  String get reduceMotionSub;

  /// No description provided for @highContrastTitle.
  ///
  /// In en, this message translates to:
  /// **'High Contrast Borders & Text'**
  String get highContrastTitle;

  /// No description provided for @highContrastSub.
  ///
  /// In en, this message translates to:
  /// **'Makes borders & muted text easier to see'**
  String get highContrastSub;

  /// No description provided for @largeTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra Large Text Helper'**
  String get largeTextTitle;

  /// No description provided for @largeTextSub.
  ///
  /// In en, this message translates to:
  /// **'Makes labels and explanations larger'**
  String get largeTextSub;

  /// No description provided for @plainLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Plain-Language Explanations'**
  String get plainLanguageTitle;

  /// No description provided for @plainLanguageSub.
  ///
  /// In en, this message translates to:
  /// **'Shows simple everyday words first'**
  String get plainLanguageSub;

  /// No description provided for @verifyLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Extracted Label'**
  String get verifyLabelTitle;

  /// No description provided for @verifyLabelSub.
  ///
  /// In en, this message translates to:
  /// **'Check and fix OCR text before analysis'**
  String get verifyLabelSub;

  /// No description provided for @ocrDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Only include numbers actually printed on the label. Blank nutrition fields remain marked as unverified.'**
  String get ocrDisclaimerBody;

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsTitle;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productNameLabel;

  /// No description provided for @brandOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer / Brand (Optional)'**
  String get brandOptionalLabel;

  /// No description provided for @categoryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryFieldLabel;

  /// No description provided for @ingredientsCsvLabel.
  ///
  /// In en, this message translates to:
  /// **'Ingredients (comma-separated)'**
  String get ingredientsCsvLabel;

  /// No description provided for @allergensOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Declared Allergens (Optional)'**
  String get allergensOptionalLabel;

  /// No description provided for @nutritionFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Facts (Leave blank if not printed)'**
  String get nutritionFactsTitle;

  /// No description provided for @totalSugarG.
  ///
  /// In en, this message translates to:
  /// **'Total Sugar (g)'**
  String get totalSugarG;

  /// No description provided for @addedSugarG.
  ///
  /// In en, this message translates to:
  /// **'Added Sugar (g)'**
  String get addedSugarG;

  /// No description provided for @sodiumMg.
  ///
  /// In en, this message translates to:
  /// **'Sodium (mg)'**
  String get sodiumMg;

  /// No description provided for @proteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get proteinG;

  /// No description provided for @totalFatG.
  ///
  /// In en, this message translates to:
  /// **'Total Fat (g)'**
  String get totalFatG;

  /// No description provided for @saturatedFatG.
  ///
  /// In en, this message translates to:
  /// **'Saturated Fat (g)'**
  String get saturatedFatG;

  /// No description provided for @fiberG.
  ///
  /// In en, this message translates to:
  /// **'Fiber (g)'**
  String get fiberG;

  /// No description provided for @medicineFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Label Fields'**
  String get medicineFieldsTitle;

  /// No description provided for @strengthFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength (e.g. 500mg, 15mg/5ml)'**
  String get strengthFieldLabel;

  /// No description provided for @printedDosageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Printed Dosage Instructions'**
  String get printedDosageFieldLabel;

  /// No description provided for @cosmeticFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cosmetic Label Fields'**
  String get cosmeticFieldsTitle;

  /// No description provided for @usageInstructionsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Usage Instructions'**
  String get usageInstructionsFieldLabel;

  /// No description provided for @packageWarningsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Package Warnings'**
  String get packageWarningsFieldLabel;

  /// No description provided for @batchExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch & Expiry (Optional)'**
  String get batchExpiryTitle;

  /// No description provided for @batchNumberFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch Number'**
  String get batchNumberFieldLabel;

  /// No description provided for @setExpiryDateBtn.
  ///
  /// In en, this message translates to:
  /// **'Set Expiry Date'**
  String get setExpiryDateBtn;

  /// No description provided for @hideRawOcrBtn.
  ///
  /// In en, this message translates to:
  /// **'Hide Raw OCR Text'**
  String get hideRawOcrBtn;

  /// No description provided for @viewRawOcrPrefix.
  ///
  /// In en, this message translates to:
  /// **'View Raw OCR Text'**
  String get viewRawOcrPrefix;

  /// No description provided for @analyzeProductBtn.
  ///
  /// In en, this message translates to:
  /// **'Analyze Product'**
  String get analyzeProductBtn;

  /// No description provided for @analyzingLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing Label'**
  String get analyzingLabelTitle;

  /// No description provided for @analyzingLabelSub.
  ///
  /// In en, this message translates to:
  /// **'Checking ingredients & preferences'**
  String get analyzingLabelSub;

  /// No description provided for @analysisFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis Failed'**
  String get analysisFailedTitle;

  /// No description provided for @interpretingLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Interpreting Product Label...'**
  String get interpretingLabelTitle;

  /// No description provided for @interpretingLabelSub.
  ///
  /// In en, this message translates to:
  /// **'Matching ingredients against your optional health preferences and nutrition context.'**
  String get interpretingLabelSub;

  /// No description provided for @itemsCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get itemsCountSuffix;

  /// No description provided for @scansCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'scans'**
  String get scansCountSuffix;

  /// No description provided for @resetFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilterLabel;

  /// No description provided for @noMatchingItems.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get noMatchingItems;

  /// No description provided for @noMatchingItemsSub.
  ///
  /// In en, this message translates to:
  /// **'Try another search or reset filters.'**
  String get noMatchingItemsSub;

  /// No description provided for @clearHistoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Scan History?'**
  String get clearHistoryConfirmTitle;

  /// No description provided for @clearAllConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAllConfirmBtn;

  /// No description provided for @loadMoreBtn.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMoreBtn;

  /// No description provided for @workspaceSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'WORKSPACE'**
  String get workspaceSectionHeader;

  /// No description provided for @toolsExplorerSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'TOOLS & EXPLORER'**
  String get toolsExplorerSectionHeader;

  /// No description provided for @settingsThemeSub.
  ///
  /// In en, this message translates to:
  /// **'Settings & Theme'**
  String get settingsThemeSub;

  /// No description provided for @voiceAssistantLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice Assistant'**
  String get voiceAssistantLabel;

  /// No description provided for @allergenMatchChip.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get allergenMatchChip;

  /// No description provided for @analyzedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Analyzed'**
  String get analyzedPrefix;

  /// No description provided for @medicalDisclaimerFull.
  ///
  /// In en, this message translates to:
  /// **'Informational guidance only, not medical advice. Never change prescribed treatment based solely on automated label analysis.'**
  String get medicalDisclaimerFull;

  /// No description provided for @expiryCheckerTitle.
  ///
  /// In en, this message translates to:
  /// **'Expiry Checker'**
  String get expiryCheckerTitle;

  /// No description provided for @expiryCheckerSub.
  ///
  /// In en, this message translates to:
  /// **'Scan or enter dates'**
  String get expiryCheckerSub;

  /// No description provided for @recentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentLabel;

  /// No description provided for @savedShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedShortLabel;

  /// No description provided for @catalogLabel.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalogLabel;

  /// No description provided for @healthSafetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health & Safety Tips'**
  String get healthSafetyTipsTitle;

  /// No description provided for @browseCatalogLabel.
  ///
  /// In en, this message translates to:
  /// **'Browse Catalog'**
  String get browseCatalogLabel;

  /// No description provided for @exploreAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Explore All'**
  String get exploreAllLabel;

  /// No description provided for @matchesLabel.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matchesLabel;

  /// No description provided for @noMatchingProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get noMatchingProductsTitle;

  /// No description provided for @noMatchingProductsSub.
  ///
  /// In en, this message translates to:
  /// **'Try chocolate, noodles, sunscreen, or cough syrup.'**
  String get noMatchingProductsSub;

  /// No description provided for @guidedModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Guided'**
  String get guidedModeLabel;

  /// No description provided for @healthProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tailor product insights to your preferences'**
  String get healthProfileSubtitle;

  /// No description provided for @healthPreferencesSavedMsg.
  ///
  /// In en, this message translates to:
  /// **'Health preferences saved.'**
  String get healthPreferencesSavedMsg;

  /// No description provided for @useProfileOnScans.
  ///
  /// In en, this message translates to:
  /// **'Use profile on scans'**
  String get useProfileOnScans;

  /// No description provided for @optionalConsentSub.
  ///
  /// In en, this message translates to:
  /// **'Optional personalization consent'**
  String get optionalConsentSub;

  /// No description provided for @resetOptionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Reset Optional Info'**
  String get resetOptionalInfo;

  /// No description provided for @resetProfileConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Health Profile?'**
  String get resetProfileConfirmTitle;

  /// No description provided for @resetProfileConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Clears allergies, conditions & diet selections.'**
  String get resetProfileConfirmMsg;

  /// No description provided for @personalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfoTitle;

  /// No description provided for @nameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameFieldLabel;

  /// No description provided for @ageGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Age Group'**
  String get ageGroupLabel;

  /// No description provided for @genderOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender (Optional)'**
  String get genderOptionalLabel;

  /// No description provided for @countryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryFieldLabel;

  /// No description provided for @healthConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Conditions'**
  String get healthConditionsTitle;

  /// No description provided for @noneSelectedRightNow.
  ///
  /// In en, this message translates to:
  /// **'None selected right now'**
  String get noneSelectedRightNow;

  /// No description provided for @skipConditionAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Skip condition-specific alerts'**
  String get skipConditionAlertsSub;

  /// No description provided for @otherConditionsOptional.
  ///
  /// In en, this message translates to:
  /// **'Other Conditions (Optional)'**
  String get otherConditionsOptional;

  /// No description provided for @intolerancesLabel.
  ///
  /// In en, this message translates to:
  /// **'Intolerances'**
  String get intolerancesLabel;

  /// No description provided for @severityLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severityLabel;

  /// No description provided for @addCustomAllergen.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Allergen'**
  String get addCustomAllergen;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @specifyDietLabel.
  ///
  /// In en, this message translates to:
  /// **'Specify Dietary Preference'**
  String get specifyDietLabel;

  /// No description provided for @reviewPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Your Preferences'**
  String get reviewPreferencesTitle;

  /// No description provided for @personalInfoShort.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfoShort;

  /// No description provided for @consentPersonalizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Consent to personalize scan insights'**
  String get consentPersonalizeLabel;

  /// No description provided for @nyayaGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'NyayaGuide'**
  String get nyayaGuideTitle;

  /// No description provided for @nyayaGuideSub.
  ///
  /// In en, this message translates to:
  /// **'Consumer Rights AI'**
  String get nyayaGuideSub;

  /// No description provided for @askAiChatBtn.
  ///
  /// In en, this message translates to:
  /// **'Ask AI Chat'**
  String get askAiChatBtn;

  /// No description provided for @draftComplaintBtn.
  ///
  /// In en, this message translates to:
  /// **'Draft Complaint'**
  String get draftComplaintBtn;

  /// No description provided for @genderPreferNot.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNot;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @appColorLabel.
  ///
  /// In en, this message translates to:
  /// **'App Color Theme'**
  String get appColorLabel;

  /// No description provided for @appColorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies to all screens'**
  String get appColorSubtitle;

  /// No description provided for @colorThemeEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get colorThemeEmerald;

  /// No description provided for @colorThemeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean Blue'**
  String get colorThemeOcean;

  /// No description provided for @colorThemeRoyal.
  ///
  /// In en, this message translates to:
  /// **'Royal Indigo'**
  String get colorThemeRoyal;

  /// No description provided for @colorThemeBerry.
  ///
  /// In en, this message translates to:
  /// **'Berry Rose'**
  String get colorThemeBerry;

  /// No description provided for @colorThemeTeal.
  ///
  /// In en, this message translates to:
  /// **'Aqua Teal'**
  String get colorThemeTeal;

  /// No description provided for @colorThemeAmber.
  ///
  /// In en, this message translates to:
  /// **'Warm Amber'**
  String get colorThemeAmber;

  /// No description provided for @nutritionCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get nutritionCarbs;

  /// No description provided for @backendAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Backend Server'**
  String get backendAiTitle;

  /// No description provided for @backendAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uses FastAPI Gemini Vision & Analysis'**
  String get backendAiSubtitle;

  /// No description provided for @backendUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Backend Server URL'**
  String get backendUrlLabel;

  /// No description provided for @testConnectionBtn.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnectionBtn;

  /// No description provided for @backendConnectedMsg.
  ///
  /// In en, this message translates to:
  /// **'AI Backend connected & ready'**
  String get backendConnectedMsg;

  /// No description provided for @backendOfflineMsg.
  ///
  /// In en, this message translates to:
  /// **'Backend unreachable — using on-device fallback'**
  String get backendOfflineMsg;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
