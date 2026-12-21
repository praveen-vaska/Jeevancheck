import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../shared/models/user_and_alert_models.dart';
import '../bloc/notification_bloc.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<NotificationBloc>();
    if (bloc.state.alerts.isEmpty) {
      bloc.add(const NotificationsLoaded());
    }
  }

  void _openAlertDetail(BuildContext context, SafetyAlertItem alert) {
    final l10n = context.l10n;
    context.read<NotificationBloc>().add(NotificationMarkedRead(alert.id));
    showJCBottomSheet<void>(
      context,
      title: JCDomainL10n.alertType(context, alert.type),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            JCDomainL10n.alertTitle(context, alert),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${JCDomainL10n.localizedShortDate(context, alert.publishedAt)} • ${JCDomainL10n.alertSource(context, alert)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            JCDomainL10n.alertDescription(context, alert),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (alert.affectedBatch != null) ...[
            const SizedBox(height: AppSpacing.md),
            Chip(label: Text('${l10n.batchLabel}: ${alert.affectedBatch}')),
          ],
          const SizedBox(height: AppSpacing.md),
          JCDisclaimerBanner(
            isWarning: alert.isOfficialNotice,
            shortTitle: l10n.tapForSourceRecall,
            text: l10n.dataSourceVerificationTitle,
          ),
          if (alert.affectedProductId != null) ...[
            const SizedBox(height: AppSpacing.base),
            JCPrimaryButton(
              label: l10n.viewFullAnalysis,
              icon: LucideIcons.arrowRight,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/product/${alert.affectedProductId}');
              },
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JCCustomAppBar(
        title: context.l10n.notificationsTitle,
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationBloc>().add(
              const NotificationsAllMarkedRead(),
            ),
            child: Text(context.l10n.filterAll),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            final items = state.filteredAlerts;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    maxWidth: 980,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JCDisclaimerBanner(
                          shortTitle: context.l10n.tapForSourceRecall,
                          text: context.l10n.medicalDisclaimerFull,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: Text(context.l10n.filterAll),
                                selected: state.selectedFilter == null,
                                onSelected: (_) => context
                                    .read<NotificationBloc>()
                                    .add(const NotificationFilterChanged(null)),
                              ),
                              const SizedBox(width: 8),
                              for (final type in SafetyAlertType.values) ...[
                                FilterChip(
                                  label: Text(
                                    JCDomainL10n.alertType(context, type),
                                  ),
                                  selected: state.selectedFilter == type,
                                  onSelected: (_) => context
                                      .read<NotificationBloc>()
                                      .add(NotificationFilterChanged(type)),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        if (state.isLoading)
                          const JCSkeletonLoader(height: 110)
                        else if (items.isEmpty)
                          JCEmptyState(
                            title: context.l10n.noItemsFound,
                            description: context.l10n.noMatchingItemsSub,
                            actionLabel: context.l10n.filterAll,
                            onAction: () => context
                                .read<NotificationBloc>()
                                .add(const NotificationFilterChanged(null)),
                          )
                        else
                          for (int i = 0; i < items.length; i++) ...[
                            JCNotificationTile(
                              alert: items[i],
                              onTap: () => _openAlertDetail(context, items[i]),
                              onMarkRead: () => context
                                  .read<NotificationBloc>()
                                  .add(NotificationMarkedRead(items[i].id)),
                            ),
                            if (i < items.length - 1)
                              const SizedBox(height: AppSpacing.sm + 2),
                          ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
