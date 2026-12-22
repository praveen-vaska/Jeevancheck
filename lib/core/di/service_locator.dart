import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/analysis/data/api_analysis_repository.dart';
import '../../features/analysis/domain/analysis_repository.dart';
import '../../features/analysis/domain/product_risk_engine.dart';
import '../../features/analysis/presentation/bloc/analysis_bloc.dart';
import '../../features/authentication/data/firebase_auth_repository.dart';
import '../../features/authentication/domain/auth_repository.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/expiry_checker/data/mock_expiry_repository.dart';
import '../../features/expiry_checker/domain/expiry_repository.dart';
import '../../features/expiry_checker/presentation/bloc/expiry_checker_bloc.dart';
import '../../features/health_profile/data/mock_health_profile_repository.dart';
import '../../features/health_profile/domain/health_profile_repository.dart';
import '../../features/health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../features/history/data/mock_history_repository.dart';
import '../../features/history/domain/history_repository.dart';
import '../../features/history/presentation/bloc/history_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/notifications/data/mock_notification_repository.dart';
import '../../features/notifications/domain/notification_repository.dart';
import '../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/nyayaguide/data/mock_nyayaguide_repository.dart';
import '../../features/nyayaguide/domain/nyayaguide_repository.dart';
import '../../features/nyayaguide/presentation/bloc/nyayaguide_bloc.dart';
import '../../features/ocr/data/mlkit_ocr_service.dart';
import '../../features/ocr/domain/ocr_label_parser.dart';
import '../../features/onboarding/data/mock_onboarding_repository.dart';
import '../../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../features/product_comparison/presentation/bloc/comparison_cubit.dart';
import '../../features/products/data/mock_product_repository.dart';
import '../../features/products/domain/product_repository.dart';
import '../../features/products/presentation/bloc/product_bloc.dart';
import '../../features/scanner/data/mock_scanner_repository.dart';
import '../../features/scanner/domain/scanner_repository.dart';
import '../../features/scanner/presentation/bloc/scanner_bloc.dart';
import '../../features/settings/data/mock_settings_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/settings/presentation/bloc/theme_cubit.dart';
import '../../features/voice_assistant/data/mock_voice_assistant_repository.dart';
import '../../features/voice_assistant/domain/voice_assistant_repository.dart';
import '../../features/voice_assistant/presentation/bloc/voice_assistant_bloc.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../services/local_storage_service.dart';
import '../services/offline_cache_service.dart';
import '../services/platform_capabilities_service.dart';
import '../services/secure_storage_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator({
  LocalStorageService? storageOverride,
  SecureStorageService? secureStorageOverride,
  NetworkInfo? networkInfoOverride,
  bool enableHardwarePlugins = true,
  Duration scannerSimulatedDelay = const Duration(milliseconds: 220),
}) async {
  await sl.reset();

  if (storageOverride != null) {
    sl.registerSingleton<LocalStorageService>(storageOverride);
  } else {
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<LocalStorageService>(SharedPrefsStorageService(prefs));
  }

  sl.registerSingleton<SecureStorageService>(
    secureStorageOverride ??
        (storageOverride != null
            ? InMemorySecureStorageService()
            : FlutterSecureStorageService()),
  );

  sl.registerSingleton<NetworkInfo>(
    networkInfoOverride ??
        (enableHardwarePlugins
            ? ConnectivityNetworkInfo()
            : StaticNetworkInfo(connected: false)),
  );

  sl.registerSingleton<OfflineCacheService>(
    OfflineCacheService(sl<LocalStorageService>()),
  );

  sl.registerSingleton<ApiClient>(
    ApiClient(
      secureStorage: sl<SecureStorageService>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerSingleton<PlatformCapabilitiesService>(
    PlatformCapabilitiesService(enableHardwarePlugins: enableHardwarePlugins),
  );
  sl.registerSingleton<OcrLabelParser>(const OcrLabelParser());
  sl.registerSingleton<MlKitOcrService>(
    MlKitOcrService(parser: sl<OcrLabelParser>()),
  );
  sl.registerSingleton<ProductRiskEngine>(const ProductRiskEngine());

  // Repositories
  sl.registerLazySingleton<OnboardingRepository>(
    () => MockOnboardingRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => JeevanCheckAuthRepository(
      storage: sl<LocalStorageService>(),
      secureStorage: sl<SecureStorageService>(),
      apiClient: sl<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<HealthProfileRepository>(
    () => MockHealthProfileRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => MockProductRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<AnalysisRepository>(
    () => ApiAnalysisRepository(
      apiClient: sl<ApiClient>(),
      networkInfo: sl<NetworkInfo>(),
      cacheService: sl<OfflineCacheService>(),
      settingsRepository: sl<SettingsRepository>(),
      riskEngine: sl<ProductRiskEngine>(),
    ),
  );
  sl.registerLazySingleton<ScannerRepository>(
    () => MockScannerRepository(simulatedDelay: scannerSimulatedDelay),
  );
  sl.registerLazySingleton<HistoryRepository>(
    () => MockHistoryRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<ExpiryRepository>(
    () => MockExpiryRepository(riskEngine: sl<ProductRiskEngine>()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => MockNotificationRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<NyayaGuideRepository>(
    () => MockNyayaGuideRepository(sl<LocalStorageService>()),
  );
  sl.registerLazySingleton<VoiceAssistantRepository>(
    () => MockVoiceAssistantRepository(),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => MockSettingsRepository(sl<LocalStorageService>()),
  );

  // BLoCs & Cubits
  sl.registerFactory(() => OnboardingCubit(sl<OnboardingRepository>()));
  sl.registerFactory(() => AuthBloc(sl<AuthRepository>()));
  sl.registerFactory(() => HealthProfileBloc(sl<HealthProfileRepository>()));
  sl.registerFactory(() => ProductBloc(sl<ProductRepository>()));
  sl.registerFactory(
    () => AnalysisBloc(
      productRepository: sl<ProductRepository>(),
      analysisRepository: sl<AnalysisRepository>(),
    ),
  );
  sl.registerFactory(() => ScannerBloc(sl<ScannerRepository>()));
  sl.registerFactory(() => HistoryBloc(sl<HistoryRepository>()));
  sl.registerFactory(
    () => ComparisonCubit(riskEngine: sl<ProductRiskEngine>()),
  );
  sl.registerFactory(
    () => ExpiryCheckerBloc(
      repository: sl<ExpiryRepository>(),
      riskEngine: sl<ProductRiskEngine>(),
    ),
  );
  sl.registerFactory(() => NotificationBloc(sl<NotificationRepository>()));
  sl.registerFactory(
    () => HomeBloc(
      productRepository: sl<ProductRepository>(),
      historyRepository: sl<HistoryRepository>(),
      notificationRepository: sl<NotificationRepository>(),
    ),
  );
  sl.registerFactory(() => NyayaGuideBloc(sl<NyayaGuideRepository>()));
  sl.registerFactory(
    () => VoiceAssistantBloc(
      repository: sl<VoiceAssistantRepository>(),
      capabilities: sl<PlatformCapabilitiesService>(),
    ),
  );
  sl.registerFactory(() => ThemeCubit(sl<SettingsRepository>()));
  sl.registerFactory(() => SettingsBloc(sl<SettingsRepository>()));
}
