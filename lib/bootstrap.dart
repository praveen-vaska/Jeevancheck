import 'package:bloc/bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_bloc_observer.dart';
import 'core/config/app_env.dart';
import 'core/di/service_locator.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  Bloc.observer = const AppBlocObserver();

  if (AppEnv.enableFirebaseAuth && Firebase.apps.isEmpty) {
    try {
      if (AppEnv.hasFirebaseConfig) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: AppEnv.firebaseWebApiKey,
            appId: AppEnv.firebaseAppId,
            messagingSenderId: AppEnv.firebaseMessagingSenderId,
            projectId: AppEnv.firebaseProjectId,
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
      if (AppEnv.enableCrashlytics && !kIsWeb) {
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
      }
    } catch (_) {
      // Allow graceful local fallback when Firebase native config files
      // (google-services.json / GoogleService-Info.plist) are not yet added.
    }
  }

  await setupServiceLocator();
  runApp(const JeevanCheckApp());
}
