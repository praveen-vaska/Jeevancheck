import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/platform_capabilities_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../../../../core/widgets/jc_risk_widgets.dart';
import '../../../../shared/models/analysis_models.dart';
import '../../domain/expiry_repository.dart';
import '../bloc/expiry_checker_bloc.dart';

class ExpiryCheckerPage extends StatefulWidget {
  const ExpiryCheckerPage({super.key});

  @override
  State<ExpiryCheckerPage> createState() => _ExpiryCheckerPageState();
}

class _ExpiryCheckerPageState extends State<ExpiryCheckerPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  DateTime _selectedExpiryDate = DateTime.now().add(const Duration(days: 45));
  DateTime? _selectedMfgDate;

  @override
  void dispose() {
    _nameController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isExpiry
          ? _selectedExpiryDate
          : (_selectedMfgDate ?? now.subtract(const Duration(days: 60))),
      firstDate: DateTime(2020),
      lastDate: DateTime(2032),
    );
    if (picked == null) return;
    setState(() {
      if (isExpiry) {
        _selectedExpiryDate = picked;
      } else {
        _selectedMfgDate = picked;
      }
    });
  }

  Future<void> _uploadExpiryPhoto() async {
    final path = await sl<PlatformCapabilitiesService>().pickImagePath();
    if (!mounted) return;
    context.read<ExpiryCheckerBloc>().add(ExpiryImageUploaded(path));
  }

  SafetyLevel _mapStatus(ExpiryStatus status) {
    return switch (status) {
      ExpiryStatus.valid => SafetyLevel.safe,
      ExpiryStatus.expiringSoon => SafetyLevel.caution,
      ExpiryStatus.expired => SafetyLevel.critical,
      ExpiryStatus.notDetected => SafetyLevel.incomplete,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    final l10n = context.l10n;
    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.expiryCheckerTitle,
        subtitle: l10n.expiryCheckerSub,
      ),
      body: SafeArea(
        child: BlocBuilder<ExpiryCheckerBloc, ExpiryCheckerState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    maxWidth: 1020,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JCDisclaimerBanner(
                          shortTitle: l10n.verifyLabelTitle,
                          text: l10n.ocrDisclaimerBody,
                        ),
                        const SizedBox(height: AppSpacing.base),
                        ResponsiveLayout(
                          builder: (context, sizeClass, _) {
                            final isWide =
                                sizeClass == WindowSizeClass.expanded ||
                                sizeClass == WindowSizeClass.largeDesktop ||
                                sizeClass == WindowSizeClass.extraLarge;
                            final inputCol = Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildScanSamplesCard(
                                  context,
                                  colors,
                                  textTheme,
                                ),
                                const SizedBox(height: AppSpacing.base),
                                _buildManualCard(context, colors, textTheme),
                              ],
                            );
                            final resultCol = _buildStatusCard(
                              context,
                              state.currentRecord,
                              state.recentChecks,
                              colors,
                              textTheme,
                            );

                            if (isWide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: inputCol),
                                  const SizedBox(width: AppSpacing.xl),
                                  Expanded(flex: 5, child: resultCol),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                resultCol,
                                const SizedBox(height: AppSpacing.base),
                                inputCol,
                              ],
                            );
                          },
                        ),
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

  Widget _buildScanSamplesCard(
    BuildContext context,
    JCColorTokens colors,
    TextTheme textTheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.scannerTitle, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              JCPrimaryButton(
                label: JCDomainL10n.expiryStatusLabel(
                  context,
                  ExpiryStatus.valid,
                ),
                icon: LucideIcons.scanLine,
                onPressed: () => context.read<ExpiryCheckerBloc>().add(
                  const ExpirySampleScanned('valid'),
                ),
              ),
              JCSecondaryButton(
                label: JCDomainL10n.expiryStatusLabel(
                  context,
                  ExpiryStatus.expiringSoon,
                ),
                icon: LucideIcons.clockAlert,
                onPressed: () => context.read<ExpiryCheckerBloc>().add(
                  const ExpirySampleScanned('expiring_soon'),
                ),
              ),
              JCSecondaryButton(
                label: JCDomainL10n.expiryStatusLabel(
                  context,
                  ExpiryStatus.expired,
                ),
                icon: LucideIcons.octagonAlert,
                onPressed: () => context.read<ExpiryCheckerBloc>().add(
                  const ExpirySampleScanned('expired'),
                ),
              ),
              JCSecondaryButton(
                label: context.l10n.modeGallery,
                icon: LucideIcons.imagePlus,
                onPressed: _uploadExpiryPhoto,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualCard(
    BuildContext context,
    JCColorTokens colors,
    TextTheme textTheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.expiryCheckerTitle, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _nameController,
            label: context.l10n.productNameLabel,
            hintText: '',
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _batchController,
            label: context.l10n.batchNumberFieldLabel,
            hintText: '',
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isExpiry: false),
                  icon: const Icon(LucideIcons.calendar, size: 17),
                  label: Text(
                    _selectedMfgDate == null
                        ? context.l10n.setExpiryDateBtn
                        : JCDomainL10n.localizedShortDate(
                            context,
                            _selectedMfgDate!,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isExpiry: true),
                  icon: const Icon(LucideIcons.calendarClock, size: 17),
                  label: Text(
                    '${context.l10n.expiryLabel}: ${JCDomainL10n.localizedShortDate(context, _selectedExpiryDate)}',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          JCPrimaryButton(
            label: context.l10n.scanNowCta,
            icon: LucideIcons.check,
            expand: true,
            onPressed: () {
              context.read<ExpiryCheckerBloc>().add(
                ExpiryManualChecked(
                  productLabel: _nameController.text,
                  expiryDate: _selectedExpiryDate,
                  manufacturedDate: _selectedMfgDate,
                  batchNumber: _batchController.text.trim().isEmpty
                      ? null
                      : _batchController.text.trim(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    ExpiryCheckRecord? record,
    List<ExpiryCheckRecord> recentChecks,
    JCColorTokens colors,
    TextTheme textTheme,
  ) {
    if (record == null) {
      return AppCard(
        child: JCEmptyState(
          title: context.l10n.expiryCheckerTitle,
          description: context.l10n.expiryCheckerSub,
        ),
      );
    }

    final level = _mapStatus(record.status);
    final accent = level.foreground(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          borderColor: accent.withValues(alpha: 0.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: level.background(colors),
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Icon(level.icon, color: accent, size: 24),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JCRiskBadge(
                          level: level,
                          customLabel: JCDomainL10n.expiryStatusLabel(
                            context,
                            record.status,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(record.productLabel, style: textTheme.titleMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (record.expiryDate != null)
                Text(
                  '${JCDomainL10n.localizedShortDate(context, record.expiryDate!)} • ${JCDomainL10n.formattedDaysRemaining(context, record.expiryDate!)}',
                  style: textTheme.titleSmall?.copyWith(color: accent),
                )
              else
                Text(
                  context.l10n.ocrDisclaimerBody,
                  style: textTheme.bodyMedium,
                ),
              if (record.batchNumber != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${context.l10n.batchLabel}: ${record.batchNumber}',
                  style: textTheme.bodySmall,
                ),
              ],
              if (record.isOcrSource && !record.isConfirmedByUser) ...[
                const SizedBox(height: AppSpacing.md),
                JCSecondaryButton(
                  label: context.l10n.verifyLabelTitle,
                  icon: LucideIcons.eye,
                  expand: true,
                  onPressed: () => context.read<ExpiryCheckerBloc>().add(
                    const ExpiryConfirmedByUser(),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (recentChecks.length > 1) ...[
          const SizedBox(height: AppSpacing.base),
          Text(context.l10n.recentScans, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final item in recentChecks.skip(1)) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(item.productLabel, style: textTheme.titleSmall),
                  ),
                  JCRiskBadge(
                    level: _mapStatus(item.status),
                    customLabel: JCDomainL10n.expiryStatusLabel(
                      context,
                      item.status,
                    ),
                    compact: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}
