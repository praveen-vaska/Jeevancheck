import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/di/service_locator.dart';
import '../core/network/api_client.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../features/analysis/presentation/bloc/analysis_bloc.dart';
import '../features/authentication/presentation/bloc/auth_bloc.dart';
import '../features/expiry_checker/presentation/bloc/expiry_checker_bloc.dart';
import '../features/health_profile/presentation/bloc/health_profile_bloc.dart';
import '../features/history/presentation/bloc/history_bloc.dart';
import '../features/home/presentation/bloc/home_bloc.dart';
import '../features/notifications/presentation/bloc/notification_bloc.dart';
import '../features/nyayaguide/presentation/bloc/nyayaguide_bloc.dart';
import '../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import '../features/product_comparison/presentation/bloc/comparison_cubit.dart';
import '../features/products/presentation/bloc/product_bloc.dart';
import '../features/scanner/presentation/bloc/scanner_bloc.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../features/settings/presentation/bloc/theme_cubit.dart';
import '../features/voice_assistant/presentation/bloc/voice_assistant_bloc.dart';
import '../generated/l10n/app_localizations.dart';
import 'app_router.dart';
import 'localization/l10n_ext.dart';
import 'router/route_guards.dart';

class JeevanCheckApp extends StatefulWidget {
  const JeevanCheckApp({
    super.key,
    this.initialLocation = '/splash',
    this.useGoogleFonts = true,
    this.splashDelay,
    this.enforceAuthGuard = true,
  });

  final String initialLocation;
  final bool useGoogleFonts;
  final Duration? splashDelay;
  final bool enforceAuthGuard;

  @override
  State<JeevanCheckApp> createState() => _JeevanCheckAppState();
}

class _JeevanCheckAppState extends State<JeevanCheckApp> {
  late final OnboardingCubit _onboardingCubit;
  late final AuthBloc _authBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    GoogleFonts.config.allowRuntimeFetching = false;
    _onboardingCubit = sl<OnboardingCubit>()..checkStatus();
    _authBloc = sl<AuthBloc>()..add(const AuthSessionChecked());
    _router = createAppRouter(
      initialLocation: widget.initialLocation,
      splashDelay: widget.splashDelay ?? const Duration(milliseconds: 1400),
      routeGuard: AppRouteGuard(
        authBloc: _authBloc,
        onboardingCubit: _onboardingCubit,
        enabled: widget.enforceAuthGuard,
      ),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _onboardingCubit.close();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()..loadTheme()),
        BlocProvider(
          create: (_) => sl<SettingsBloc>()..add(const SettingsLoaded()),
        ),
        BlocProvider.value(value: _onboardingCubit),
        BlocProvider.value(value: _authBloc),
        BlocProvider(
          create: (_) =>
              sl<HealthProfileBloc>()..add(const HealthProfileLoaded()),
        ),
        BlocProvider(
          create: (_) => sl<ProductBloc>()..add(const ProductsLoaded()),
        ),
        BlocProvider(create: (_) => sl<AnalysisBloc>()),
        BlocProvider(create: (_) => sl<ScannerBloc>()),
        BlocProvider(
          create: (_) => sl<HistoryBloc>()..add(const HistoryLoaded()),
        ),
        BlocProvider(create: (_) => sl<ComparisonCubit>()),
        BlocProvider(create: (_) => sl<ExpiryCheckerBloc>()),
        BlocProvider(
          create: (_) =>
              sl<NotificationBloc>()..add(const NotificationsLoaded()),
        ),
        BlocProvider(
          create: (_) => sl<HomeBloc>()..add(const HomeDashboardLoaded()),
        ),
        BlocProvider(create: (_) => sl<NyayaGuideBloc>()),
        BlocProvider(create: (_) => sl<VoiceAssistantBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<SettingsBloc, SettingsState>(
            buildWhen: (prev, curr) =>
                prev.settings.highContrast != curr.settings.highContrast ||
                prev.settings.largeTextBoost != curr.settings.largeTextBoost ||
                prev.settings.preferredLanguage !=
                    curr.settings.preferredLanguage ||
                prev.settings.themePalette != curr.settings.themePalette ||
                prev.settings.backendBaseUrl != curr.settings.backendBaseUrl,
            builder: (context, settingsState) {
              sl<ApiClient>().setBaseUrl(settingsState.settings.backendBaseUrl);
              final highContrast = settingsState.settings.highContrast;
              final largeTextBoost = settingsState.settings.largeTextBoost;
              final palette = JCAppThemePalette.fromId(
                settingsState.settings.themePalette,
              );
              final locale = AppLocales.fromLanguageName(
                settingsState.settings.preferredLanguage,
              );

              return MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                locale: locale,
                supportedLocales: AppLocales.supported,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                themeMode: themeMode,
                themeAnimationDuration: const Duration(milliseconds: 240),
                themeAnimationCurve: Curves.easeOutCubic,
                theme: AppTheme.light(
                  palette: palette,
                  highContrast: highContrast,
                  useGoogleFonts: widget.useGoogleFonts,
                ),
                darkTheme: AppTheme.dark(
                  palette: palette,
                  highContrast: highContrast,
                  useGoogleFonts: widget.useGoogleFonts,
                ),
                routerConfig: _router,
                builder: (context, child) {
                  if (!largeTextBoost) {
                    return child ?? const SizedBox.shrink();
                  }
                  final scaler = MediaQuery.textScalerOf(context);
                  final currentScale = scaler.scale(1.0);
                  final boosted = (currentScale * 1.15).clamp(1.15, 1.8);
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(boosted),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
