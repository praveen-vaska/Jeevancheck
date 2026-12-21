import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_illustrations.dart';
import '../../../../mock_data/mock_complaints.dart';
import '../bloc/nyayaguide_bloc.dart';

class NyayaGuidePage extends StatefulWidget {
  const NyayaGuidePage({super.key});

  @override
  State<NyayaGuidePage> createState() => _NyayaGuidePageState();
}

class _NyayaGuidePageState extends State<NyayaGuidePage> {
  @override
  void initState() {
    super.initState();
    context.read<NyayaGuideBloc>().add(const NyayaGuideInitialized());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    final l10n = context.l10n;
    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.nyayaGuideTitle,
        subtitle: l10n.nyayaGuideSub,
      ),
      body: SafeArea(
        child: BlocBuilder<NyayaGuideBloc, NyayaGuideState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    maxWidth: 1040,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            gradient: JCGradients.appArch(
                              colors,
                              Theme.of(context).brightness == Brightness.dark,
                            ),
                            borderRadius: AppRadius.heroAll,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final narrow = constraints.maxWidth < 460;
                              final copy = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Know Your Rights.\nTake Action.',
                                    style: textTheme.headlineMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Understand product issues and clear next steps.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: [
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: colors.brandDeep,
                                        ),
                                        onPressed: () =>
                                            context.push('/nyayaguide/chat'),
                                        icon: const Icon(
                                          LucideIcons.messageSquareText,
                                          size: 18,
                                        ),
                                        label: Text(l10n.askAiChatBtn),
                                      ),
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: BorderSide(
                                            color: Colors.white.withValues(
                                              alpha: 0.55,
                                            ),
                                          ),
                                        ),
                                        onPressed: () => context.push(
                                          '/nyayaguide/complaint',
                                        ),
                                        icon: const Icon(
                                          LucideIcons.filePenLine,
                                          size: 18,
                                        ),
                                        label: const Text('Draft Complaint'),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                              if (narrow) return copy;
                              return Row(
                                children: [
                                  Expanded(child: copy),
                                  const SizedBox(width: AppSpacing.lg),
                                  const JCIllustration(
                                    type: JCIllustrationType.nyayaGuide,
                                    size: 116,
                                    animate: true,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        JCDisclaimerBanner(
                          icon: LucideIcons.scale,
                          shortTitle: l10n.medicalDisclaimerShort,
                          text: l10n.medicalDisclaimerFull,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        JCSectionHeader(title: l10n.consumerComplaints),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final topic in MockComplaints.nyayaTopics)
                              ActionChip(
                                avatar: const Icon(
                                  LucideIcons.circleHelp,
                                  size: 15,
                                ),
                                label: Text(topic),
                                onPressed: () {
                                  context.read<NyayaGuideBloc>().add(
                                    NyayaMessageSent(topic),
                                  );
                                  context.push('/nyayaguide/chat');
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ResponsiveWrapGrid(
                          compactColumns: 1,
                          mediumColumns: 2,
                          expandedColumns: 2,
                          largeColumns: 2,
                          children: [
                            AppCard(
                              onTap: () => context.push('/nyayaguide/chat'),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: colors.brandSoft,
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    child: Icon(
                                      LucideIcons.botMessageSquare,
                                      color: colors.brand,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.askAiChatBtn,
                                          style: textTheme.titleSmall,
                                        ),
                                        Text(
                                          l10n.nyayaGuideSub,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    LucideIcons.chevronRight,
                                    color: colors.secondaryText,
                                  ),
                                ],
                              ),
                            ),
                            AppCard(
                              onTap: () =>
                                  context.push('/nyayaguide/complaint'),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: colors.brandSoft,
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    child: Icon(
                                      LucideIcons.fileText,
                                      color: colors.brand,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.draftComplaintBtn,
                                          style: textTheme.titleSmall,
                                        ),
                                        Text(
                                          l10n.consumerComplaints,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    LucideIcons.chevronRight,
                                    color: colors.secondaryText,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        JCSectionHeader(
                          title:
                              '${l10n.savedProducts} (${state.savedDrafts.length})',
                          actionLabel: l10n.addButton,
                          onAction: () => context.push('/nyayaguide/complaint'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (state.savedDrafts.isEmpty)
                          JCEmptyState(
                            title: l10n.noItemsFound,
                            description: l10n.consumerComplaints,
                            actionLabel: l10n.draftComplaintBtn,
                            onAction: () =>
                                context.push('/nyayaguide/complaint'),
                          )
                        else
                          for (final draft in state.savedDrafts) ...[
                            AppCard(
                              onTap: () => context.push(
                                '/nyayaguide/complaint',
                                extra: draft,
                              ),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          draft.productName,
                                          style: textTheme.titleSmall,
                                        ),
                                        Text(
                                          '${draft.issueCategory} • ${JCDomainL10n.localizedShortDate(context, draft.createdAt)}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete draft',
                                    icon: const Icon(
                                      LucideIcons.trash2,
                                      size: 18,
                                    ),
                                    onPressed: () => context
                                        .read<NyayaGuideBloc>()
                                        .add(NyayaComplaintDeleted(draft.id)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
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
