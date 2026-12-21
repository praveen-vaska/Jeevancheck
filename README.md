# JeevanCheck — Because Every Life Deserves Clarity.

JeevanCheck is an AI-powered consumer product safety and health-awareness application built with **Flutter**, **Clean Architecture + BLoC (`flutter_bloc`)**, **on-device Google ML Kit OCR**, **Firebase Authentication**, and a **Python FastAPI + PostgreSQL** backend.

> **Important Disclaimer:** JeevanCheck provides informational, profile-relative product insights from package labels and AI explanations. It does **not** make medical claims, diagnose conditions, replace qualified healthcare advice, or guarantee product safety. Never start, stop, or alter prescribed medicines or dosages based on OCR or AI output.

---

## Complete Application Flow

1. **Splash (`/splash`)** — Branded reveal (`#245B37 → #3F8055`) routing by onboarding & session state.
2. **4-Step Interactive Onboarding (`/onboarding`)** — *Know What You Consume.* → *Insights That Understand You.* → *Make Smarter Everyday Choices.* → *Your Journey to Better Awareness Starts Here.* (with *Get Started* and *Already have an account? Login*).
3. **Authentication (`/login`, `/register`, `/forgot-password`)** — Email/Password, Google Sign-In (`firebase_auth` + `google_sign_in`), Password Strength Meter, Confirm Password, Terms acceptance, Password Reset confirmation & resend, Route Guards (`AppRouteGuard`) with redirect restoration.
4. **Guided 5-Step Health Profile Setup (`/health-profile?setup=true`)** — Personal Info → Health Conditions → Allergies (with severity & custom entries) → Dietary Preferences → Summary & Consent (skippable and editable anytime at `/profile/health`).
5. **Home Dashboard (`/home`) & 5-Tab Navigation** — **Home | History | Scan (central action) | Saved | Profile**, greeting, Hero Scan Card, Quick Actions (*Scan Food*, *Scan Medicine*, *Scan Cosmetics*, *Search Product*), Health Awareness Completion Card, Recent Scans, Popular Ingredients, and Safety Tips.
6. **Product Scanning & On-Device ML Kit OCR (`/scanner`, `/scanner/camera`, `/scanner/gallery`, `/scanner/barcode`, `/ocr/review`, `/analysis/loading`)** — Image validation & compression, `google_mlkit_text_recognition`, structured parsing (`OcrLabelParser`), user verification & manual correction gate before backend submission.
7. **Product Analysis Result (`/analysis/result/:id`)** — Profile-relative Verdict Card (`SAFE FOR YOUR PREFERENCES`, `CAUTION`, `NOT RECOMMENDED FOR YOUR PROFILE`, `INCOMPLETE LABEL DATA`), Personalized Attention Notes, Nutrition Dashboard (`fl_chart`), Medicine & Cosmetic safety modules, Ingredient Breakdown linking to Ingredient Explorer (`/ingredients`, `/ingredients/:id`), AI Observations & Healthcare Questions, Inline Text-to-Speech (English / Telugu / Hindi with Play/Pause/Resume/Stop), and Share.
8. **History, Saved, Localization, & Consumer Complaints** — Paginated & filterable Scan History (`/history`), dedicated Saved Products (`/saved`), ARB Localization (`en`, `te`, `hi` in `lib/l10n/`), and Consumer Complaint Generator (`/complaints`) with image attachments, PDF export (`pdf` + `printing`), and native share (`share_plus`).

---

## Architecture

```text
lib/
├── main.dart
├── bootstrap.dart
├── app/
│   ├── app.dart
│   ├── app_bloc_observer.dart
│   ├── app_router.dart
│   ├── localization/l10n_ext.dart
│   └── router/
│       ├── route_names.dart
│       └── route_guards.dart
├── core/
│   ├── animations/
│   ├── config/app_env.dart
│   ├── constants/app_constants.dart
│   ├── di/service_locator.dart
│   ├── errors/
│   ├── network/
│   │   ├── api_client.dart
│   │   ├── api_interceptors.dart
│   │   └── network_info.dart
│   ├── responsive/
│   ├── services/
│   │   ├── local_storage_service.dart
│   │   ├── offline_cache_service.dart
│   │   ├── platform_capabilities_service.dart
│   │   └── secure_storage_service.dart
│   ├── theme/
│   └── widgets/
├── features/
│   ├── analysis/
│   ├── authentication/
│   ├── expiry_checker/
│   ├── health_profile/
│   ├── history/
│   ├── home/
│   ├── ingredients/
│   ├── notifications/
│   ├── nyayaguide/
│   ├── ocr/
│   ├── onboarding/
│   ├── product_comparison/
│   ├── products/
│   ├── profile/
│   ├── saved_products/
│   ├── scanner/
│   ├── settings/
│   └── voice_assistant/
├── generated/l10n/
└── l10n/ (app_en.arb, app_te.arb, app_hi.arb)

jeevancheck_backend/
├── app/
│   ├── main.py
│   ├── api/v1/endpoints/ (auth, users, health_profiles, products, scans, analysis, ingredients, saved_products, complaints, notifications)
│   ├── core/ (config, security, logging, exceptions, rate_limit)
│   ├── database/ (session, migrations/)
│   ├── integrations/ (gemini.py, openai.py)
│   ├── models/db_models.py
│   ├── schemas/contracts.py
│   ├── services/ (ai/, product_analysis/)
│   └── tests/
├── alembic.ini
├── requirements.txt
├── .env.example
├── Dockerfile
└── docker-compose.yml
```

---

## Setup & Verification

### 1. Flutter Mobile & Web App
```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

Copy `.env.example` and pass build-time environment flags when connecting Firebase & FastAPI:
```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1 \
  --dart-define=ENABLE_FIREBASE_AUTH=true \
  --dart-define=ENABLE_BACKEND_SYNC=true
```

### 2. Firebase Configuration (Android & iOS)
1. Install FlutterFire CLI (`dart pub global activate flutterfire_cli`) and run `flutterfire configure`.
2. Place `google-services.json` in `android/app/` and `GoogleService-Info.plist` in `ios/Runner/`.
3. Enable Email/Password and Google providers in Firebase Authentication Console.
4. For release Android builds, configure signing in `android/key.properties` before running `flutter build appbundle --release`.

### 3. FastAPI + PostgreSQL Backend (`jeevancheck_backend/`)
```bash
cd jeevancheck_backend
cp .env.example .env
# Add GEMINI_API_KEY or OPENAI_API_KEY and PostgreSQL connection string
docker compose up --build
# Or run locally with Python 3.12+:
pip install -r requirements.txt
alembic upgrade head
uvicorn app.main:app --reload --port 8000
pytest
```

### 4. Production Release Checklist
- [ ] Replace `android/app/build.gradle.kts` release `signingConfig` with keystore properties (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`).
- [ ] Verify `minSdk >= 23`, camera/media permissions in `AndroidManifest.xml`, and `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`.
- [ ] Set `ALLOW_DEV_BEARER_BYPASS=false` and `APP_ENV=production` on the FastAPI server with HTTPS-only ingress.
- [ ] Validate `flutter build appbundle --release` (Android) and `flutter build ipa --release` (iOS on macOS/Xcode).
