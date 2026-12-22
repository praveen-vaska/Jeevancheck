import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/models/product_models.dart';
import '../../../../shared/models/user_and_alert_models.dart';
import '../../../analysis/presentation/bloc/analysis_bloc.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../../../notifications/presentation/bloc/notification_bloc.dart';

class AnalysisLoadingPage extends StatefulWidget {
  const AnalysisLoadingPage({super.key, this.payload});

  final Map<String, dynamic>? payload;

  @override
  State<AnalysisLoadingPage> createState() => _AnalysisLoadingPageState();
}

class _AnalysisLoadingPageState extends State<AnalysisLoadingPage> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    final product = widget.payload?['product'] as Product?;
    final productId = widget.payload?['productId'] as String?;
    final profile = (widget.payload?['profile'] as HealthProfile?) ??
        context.read<HealthProfileBloc>().state.profile;
    final alerts = context.read<NotificationBloc>().state.alerts;

    if (product != null) {
      context.read<AnalysisBloc>().add(
            AnalysisCustomProductRequested(
              product: product,
              profile: profile,
              activeAlerts: alerts,
            ),
          );
    } else if (productId != null) {
      context.read<AnalysisBloc>().add(
            AnalysisRequested(
              productId: productId,
              profile: profile,
              activeAlerts: alerts,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = AnimationConfig.reduceMotion(context);

    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.analyzingLabelTitle,
        subtitle: l10n.analyzingLabelSub,
      ),
      body: JCAmbientAuroraBackdrop(
        primaryGlow: colors.brand,
        secondaryGlow: colors.accentTeal,
        tertiaryGlow: colors.brandSecondary,
        animate: !reduceMotion,
        child: SafeArea(
          child: BlocConsumer<AnalysisBloc, AnalysisState>(
            listener: (context, state) {
              if (!_navigated &&
                  !state.isLoading &&
                  state.errorMessage == null &&
                  state.product != null &&
                  state.result != null) {
                _navigated = true;
                final prod = state.product!;
                final result = state.result!;
                context.read<HistoryBloc>().add(
                      HistoryEntryRecorded(
                        ScanHistoryEntry(
                          id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
                          productId: prod.id,
                          productName: prod.name,
                          brand: prod.brand,
                          category: prod.category,
                          generalLevel: result.overallDisplayLevel,
                          hasPersonalizedAlert: result.personalized.hasAlerts,
                          scannedAt: DateTime.now(),
                          scanMethod: prod.dataSource,
                        ),
                      ),
                    );
                context.pushReplacement(
                  '/analysis/result/${prod.id}',
                  extra: prod,
                );
              }
            },
            builder: (context, state) {
              if (!state.isLoading && state.errorMessage != null) {
                return JCErrorState(
                  title: l10n.analysisFailedTitle,
                  message: state.errorMessage!,
                  onRetry: _start,
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: AppCard(
                      gradient: JCGradients.homeSpotlightCard(colors, isDark),
                      borderColor: colors.brand.withValues(alpha: 0.28),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          JCPulseGlow(
                            glowColor: colors.brand,
                            reduceMotion: reduceMotion,
                            child: JCShimmerSheen(
                              enabled: !reduceMotion,
                              child: Container(
                                width: 74,
                                height: 74,
                                decoration: BoxDecoration(
                                  gradient: JCGradients.ctaPrimary(
                                    colors,
                                    isDark,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.sparkles,
                                  size: 34,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.interpretingLabelTitle,
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.interpretingLabelSub,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              color: colors.brand,
                              backgroundColor: colors.subtleSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
