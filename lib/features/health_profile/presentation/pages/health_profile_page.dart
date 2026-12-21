import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../../../../mock_data/mock_health_profiles.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../bloc/health_profile_bloc.dart';

class HealthProfilePage extends StatefulWidget {
  const HealthProfilePage({super.key, this.isGuidedSetup = false});

  final bool isGuidedSetup;

  @override
  State<HealthProfilePage> createState() => _HealthProfilePageState();
}

class _HealthProfilePageState extends State<HealthProfilePage> {
  final PageController _wizardController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _otherConditionController =
      TextEditingController();
  final TextEditingController _allergySearchController =
      TextEditingController();
  final TextEditingController _customAllergyController =
      TextEditingController();
  final TextEditingController _customDietController = TextEditingController();

  int _step = 0;
  AllergySeverity _selectedSeverity = AllergySeverity.moderate;
  String _allergyQuery = '';
  bool _controllersSeeded = false;

  static const _stepTitles = [
    'Personal Info',
    'Health Conditions',
    'Allergies',
    'Dietary Needs',
    'Profile Summary',
  ];

  @override
  void dispose() {
    _wizardController.dispose();
    _nameController.dispose();
    _countryController.dispose();
    _otherConditionController.dispose();
    _allergySearchController.dispose();
    _customAllergyController.dispose();
    _customDietController.dispose();
    super.dispose();
  }

  void _seedControllers(HealthProfile profile) {
    if (_controllersSeeded) return;
    _controllersSeeded = true;
    final authName = context.read<AuthBloc>().state.user?.name ?? '';
    _nameController.text =
        profile.fullName.isNotEmpty ? profile.fullName : authName;
    _countryController.text =
        profile.country.isNotEmpty ? profile.country : 'India';
    _otherConditionController.text = profile.otherConsiderations.join(', ');
    _customDietController.text = profile.customDietaryNote;
  }

  void _updateProfile(HealthProfile updated) {
    context.read<HealthProfileBloc>().add(HealthProfileUpdated(updated));
    final settingsBloc = context.read<SettingsBloc>();
    if (settingsBloc.state.settings.preferredLanguage !=
        updated.preferredLanguage) {
      settingsBloc.add(
        SettingsUpdated(
          settingsBloc.state.settings.copyWith(
            preferredLanguage: updated.preferredLanguage,
          ),
        ),
      );
    }
  }

  void _addCustomAllergy() {
    final text = _customAllergyController.text.trim();
    if (text.isEmpty) return;
    context.read<HealthProfileBloc>().add(
          HealthProfileAllergyAdded(
            AllergyEntry(name: text, severity: _selectedSeverity, isCustom: true),
          ),
        );
    _customAllergyController.clear();
  }

  Future<void> _pickDateOfBirth(HealthProfile profile) async {
    final now = DateTime.now();
    final initial = profile.dateOfBirth ?? DateTime(1998, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null) {
      final age = now.year - picked.year;
      final group = age < 12
          ? AgeGroup.child
          : age < 18
              ? AgeGroup.teen
              : age < 60
                  ? AgeGroup.adult
                  : AgeGroup.senior;
      _updateProfile(profile.copyWith(dateOfBirth: picked, ageGroup: group));
    }
  }

  Future<void> _completeSetup({bool skipped = false}) async {
    await sl<LocalStorageService>().setBool(
      AppConstants.keyHealthProfileSetupDone,
      true,
    );
    if (!mounted) return;
    if (skipped) {
      context.go('/home');
      return;
    }
    final profile = context.read<HealthProfileBloc>().state.profile;
    _updateProfile(
      profile.copyWith(
        fullName: _nameController.text.trim(),
        country: _countryController.text.trim().isEmpty
            ? 'India'
            : _countryController.text.trim(),
      ),
    );
    context.go('/home');
  }

  void _jumpToStep(int step) {
    final clamped = step.clamp(0, _stepTitles.length - 1);
    setState(() => _step = clamped);
    _wizardController.animateToPage(
      clamped,
      duration: AnimationConfig.effectiveDuration(
        context,
        AnimationConfig.medium,
      ),
      curve: AnimationConfig.standardCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<HealthProfileBloc, HealthProfileState>(
      listenWhen: (prev, curr) => curr.isSaved && !prev.isSaved,
      listener: (context, state) {
        if (!widget.isGuidedSetup) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.healthPreferencesSavedMsg),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      builder: (context, state) {
        final profile = state.profile;
        _seedControllers(profile);

        if (widget.isGuidedSetup) {
          return _buildGuidedWizard(
            context,
            profile: profile,
            colors: colors,
            textTheme: textTheme,
          );
        }

        return _buildManageView(
          context,
          profile: profile,
          colors: colors,
          textTheme: textTheme,
        );
      },
    );
  }

  Widget _buildGuidedWizard(
    BuildContext context, {
    required HealthProfile profile,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final filteredCatalog = MockHealthProfiles.commonAllergensCatalog
        .where(
          (a) =>
              _allergyQuery.isEmpty ||
              a.toLowerCase().contains(_allergyQuery.toLowerCase()),
        )
        .toList();

    final l10n = context.l10n;
    final wizardTitles = [
      l10n.personalInfoShort,
      l10n.healthConditionsTitle,
      l10n.allergyLabel,
      l10n.dietLabel,
      l10n.reviewPreferencesTitle,
    ];
    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.healthProfileSetupTitle,
        subtitle: '${_step + 1} / ${wizardTitles.length} • ${wizardTitles[_step]}',
        showBack: false,
        actions: [
          TextButton(
            onPressed: () => _completeSetup(skipped: true),
            child: Text(l10n.skip),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (_step + 1) / _stepTitles.length,
                          minHeight: 7,
                          backgroundColor: colors.subtleSurface,
                          valueColor: AlwaysStoppedAnimation<Color>(colors.brand),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const JCDisclaimerBanner(
                        icon: LucideIcons.shieldCheck,
                        shortTitle:
                            'Optional & private — used only to personalize label insights',
                        text:
                            'Your health preferences are optional. Missing conditions never indicate zero restrictions. You can update or delete this data anytime.',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _wizardController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _wrapWizardStep(
                        _buildPersonalInfoCard(
                          context,
                          profile: profile,
                          textTheme: textTheme,
                        ),
                      ),
                      _wrapWizardStep(
                        _buildConditionsCard(
                          context,
                          profile: profile,
                          colors: colors,
                          textTheme: textTheme,
                        ),
                      ),
                      _wrapWizardStep(
                        _buildAllergiesCard(
                          context,
                          profile: profile,
                          filteredCatalog: filteredCatalog,
                          colors: colors,
                          textTheme: textTheme,
                        ),
                      ),
                      _wrapWizardStep(
                        _buildDietaryCard(
                          context,
                          profile: profile,
                          textTheme: textTheme,
                        ),
                      ),
                      _wrapWizardStep(
                        _buildSummaryStepCard(
                          context,
                          profile: profile,
                          colors: colors,
                          textTheme: textTheme,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.divider)),
                  ),
                  child: Row(
                    children: [
                      if (_step > 0) ...[
                        JCSecondaryButton(
                          label: context.l10n.back,
                          icon: LucideIcons.arrowLeft,
                          onPressed: () => _jumpToStep(_step - 1),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: JCPrimaryButton(
                          label: _step == _stepTitles.length - 1
                              ? (JCDomainL10n.langCode(context) == 'en'
                                  ? 'Save & Continue'
                                  : context.l10n.healthPreferencesSavedMsg)
                              : context.l10n.next,
                          icon: _step == _stepTitles.length - 1
                              ? LucideIcons.circleCheck
                              : LucideIcons.arrowRight,
                          expand: true,
                          onPressed: () {
                            if (_step == _stepTitles.length - 1) {
                              _completeSetup();
                            } else {
                              _jumpToStep(_step + 1);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wrapWizardStep(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: child,
    );
  }

  Widget _buildManageView(
    BuildContext context, {
    required HealthProfile profile,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final filteredCatalog = MockHealthProfiles.commonAllergensCatalog
        .where(
          (a) =>
              _allergyQuery.isEmpty ||
              a.toLowerCase().contains(_allergyQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: JCCustomAppBar(
        title: context.l10n.healthProfileTitle,
        subtitle: context.l10n.healthProfileSubtitle,
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/health-profile?setup=true'),
            icon: const Icon(LucideIcons.sparkles, size: 16),
            label: Text(context.l10n.guidedModeLabel),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ResponsiveConstrainedContainer(
                maxWidth: 1020,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JCDisclaimerBanner(
                      icon: LucideIcons.heartHandshake,
                      shortTitle: context.l10n.medicalDisclaimerShort,
                      text: context.l10n.medicalDisclaimerFull,
                    ),
                    const SizedBox(height: AppSpacing.base),
                    ResponsiveLayout(
                      builder: (context, sizeClass, _) {
                        final isWide =
                            sizeClass == WindowSizeClass.expanded ||
                            sizeClass == WindowSizeClass.largeDesktop ||
                            sizeClass == WindowSizeClass.extraLarge;
                        final formSection = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPersonalInfoCard(
                              context,
                              profile: profile,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.base),
                            _buildConditionsCard(
                              context,
                              profile: profile,
                              colors: colors,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.base),
                            _buildAllergiesCard(
                              context,
                              profile: profile,
                              filteredCatalog: filteredCatalog,
                              colors: colors,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.base),
                            _buildDietaryCard(
                              context,
                              profile: profile,
                              textTheme: textTheme,
                            ),
                          ],
                        );

                        final summarySection = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            JCHealthProfileCard(
                              profile: profile,
                              onEdit: () =>
                                  context.push('/health-profile?setup=true'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    value: profile.privacyConsentAccepted,
                                    title: Text(context.l10n.useProfileOnScans),
                                    subtitle: Text(context.l10n.optionalConsentSub),
                                    onChanged: (val) => _updateProfile(
                                      profile.copyWith(
                                        privacyConsentAccepted: val,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  JCSecondaryButton(
                                    label: context.l10n.resetOptionalInfo,
                                    icon: LucideIcons.rotateCcw,
                                    expand: true,
                                    onPressed: () async {
                                      final ok =
                                          await showJCConfirmationDialog(
                                        context,
                                        title: context.l10n.resetProfileConfirmTitle,
                                        message: context.l10n.resetProfileConfirmMsg,
                                        confirmLabel: context.l10n.resetFilterLabel,
                                        isDestructive: true,
                                      );
                                      if (ok && context.mounted) {
                                        context.read<HealthProfileBloc>().add(
                                              const HealthProfileResetRequested(),
                                            );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: formSection),
                              const SizedBox(width: AppSpacing.xl),
                              Expanded(flex: 4, child: summarySection),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            summarySection,
                            const SizedBox(height: AppSpacing.base),
                            formSection,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard(
    BuildContext context, {
    required HealthProfile profile,
    required TextTheme textTheme,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.personalInfoTitle, style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            context.l10n.healthProfileSubtitle,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.base),
          AppTextField(
            controller: _nameController,
            label: context.l10n.nameFieldLabel,
            hintText: context.l10n.fullNameLabel,
            prefixIcon: LucideIcons.user,
            onChanged: (v) =>
                _updateProfile(profile.copyWith(fullName: v.trim())),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDateOfBirth(profile),
                  icon: const Icon(LucideIcons.calendar, size: 17),
                  label: Text(
                    profile.dateOfBirth != null
                        ? JCDomainL10n.localizedShortDate(
                            context,
                            profile.dateOfBirth!,
                          )
                        : context.l10n.ageGroupLabel,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(context.l10n.ageGroupLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs + 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final age in AgeGroup.values)
                ChoiceChip(
                  label: Text(JCDomainL10n.ageGroup(context, age)),
                  selected: profile.ageGroup == age,
                  onSelected: (_) =>
                      _updateProfile(profile.copyWith(ageGroup: age)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(context.l10n.genderOptionalLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs + 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in [
                (id: 'Prefer not to say', label: context.l10n.genderPreferNot),
                (id: 'Female', label: context.l10n.genderFemale),
                (id: 'Male', label: context.l10n.genderMale),
                (id: 'Other', label: context.l10n.genderOther),
              ])
                ChoiceChip(
                  label: Text(g.label),
                  selected:
                      (profile.gender.isEmpty ? 'Prefer not to say' : profile.gender) ==
                          g.id,
                  onSelected: (_) => _updateProfile(
                    profile.copyWith(
                      gender: g.id == 'Prefer not to say' ? '' : g.id,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _countryController,
            label: context.l10n.countryFieldLabel,
            hintText: 'India',
            prefixIcon: LucideIcons.mapPin,
            onChanged: (v) =>
                _updateProfile(profile.copyWith(country: v.trim())),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(context.l10n.languageLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs + 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final lang in ['English', 'Telugu', 'Hindi'])
                ChoiceChip(
                  label: Text(JCDomainL10n.localizedLanguageName(context, lang)),
                  selected: profile.preferredLanguage == lang,
                  onSelected: (_) =>
                      _updateProfile(profile.copyWith(preferredLanguage: lang)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConditionsCard(
    BuildContext context, {
    required HealthProfile profile,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Health Conditions', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Optional awareness indicators. Leaving these off does not imply zero restrictions.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.candyOff, color: colors.brand),
            title: Text(context.l10n.conditionDiabetes),
            value: profile.hasDiabetes,
            onChanged: (v) => _updateProfile(
              profile.copyWith(hasDiabetes: v, noKnownConditions: false),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.heartPulse, color: colors.highConcern),
            title: Text(context.l10n.conditionBp),
            value: profile.hasHighBloodPressure,
            onChanged: (v) => _updateProfile(
              profile.copyWith(
                hasHighBloodPressure: v,
                noKnownConditions: false,
              ),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.heart, color: colors.critical),
            title: Text(context.l10n.conditionHeart),
            value: profile.hasHeartConcerns,
            onChanged: (v) => _updateProfile(
              profile.copyWith(hasHeartConcerns: v, noKnownConditions: false),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.activity, color: colors.caution),
            title: Text(context.l10n.conditionCholesterol),
            value: profile.hasHighCholesterol,
            onChanged: (v) => _updateProfile(
              profile.copyWith(
                hasHighCholesterol: v,
                noKnownConditions: false,
              ),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.baby, color: colors.info),
            title: Text(context.l10n.conditionPregnancy),
            value: profile.isPregnantOrNursing,
            onChanged: (v) => _updateProfile(
              profile.copyWith(
                isPregnantOrNursing: v,
                noKnownConditions: false,
              ),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(LucideIcons.sparkles, color: colors.brandSecondary),
            title: Text(context.l10n.conditionSkin),
            value: profile.hasSensitiveSkin,
            onChanged: (v) => _updateProfile(
              profile.copyWith(hasSensitiveSkin: v, noKnownConditions: false),
            ),
          ),
          Divider(color: colors.divider),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.noneSelectedRightNow),
            subtitle: Text(context.l10n.skipConditionAlertsSub),
            value: profile.noKnownConditions,
            onChanged: (v) => _updateProfile(
              v
                  ? profile.copyWith(
                      noKnownConditions: true,
                      hasDiabetes: false,
                      hasHighBloodPressure: false,
                      hasHeartConcerns: false,
                      hasHighCholesterol: false,
                      isPregnantOrNursing: false,
                      hasSensitiveSkin: false,
                    )
                  : profile.copyWith(noKnownConditions: false),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _otherConditionController,
            label: context.l10n.otherConditionsOptional,
            hintText: 'e.g. Thyroid',
            onChanged: (val) {
              final items = val
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              _updateProfile(profile.copyWith(otherConsiderations: items));
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(context.l10n.intolerancesLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs + 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in MockHealthProfiles.commonIntolerancesCatalog)
                FilterChip(
                  label: Text(JCDomainL10n.intolerance(context, item)),
                  selected: profile.intolerances.contains(item),
                  onSelected: (_) => context.read<HealthProfileBloc>().add(
                        HealthProfileIntoleranceToggled(item),
                      ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllergiesCard(
    BuildContext context, {
    required HealthProfile profile,
    required List<String> filteredCatalog,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final activeAllergyNames =
        profile.allergies.map((a) => a.name.toLowerCase()).toSet();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.allergyLabel, style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            context.l10n.healthProfileSubtitle,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          if (profile.allergies.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final allergy in profile.allergies)
                  InputChip(
                    avatar: Icon(
                      LucideIcons.circleAlert,
                      size: 16,
                      color: allergy.severity == AllergySeverity.severe
                          ? colors.critical
                          : colors.highConcern,
                    ),
                    label: Text(
                      JCDomainL10n.langCode(context) == 'en'
                          ? '${allergy.name} (${allergy.severity.name})'
                          : '${JCDomainL10n.allergen(context, allergy.name)} (${JCDomainL10n.allergySeverity(context, allergy.severity)})',
                    ),
                    onDeleted: () => context.read<HealthProfileBloc>().add(
                          HealthProfileAllergyRemoved(allergy.name),
                        ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
          ],
          Text(context.l10n.severityLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs + 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sev in AllergySeverity.values)
                ChoiceChip(
                  label: Text(JCDomainL10n.allergySeverity(context, sev)),
                  selected: _selectedSeverity == sev,
                  onSelected: (_) => setState(() => _selectedSeverity = sev),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          JCSearchBar(
            controller: _allergySearchController,
            hintText: context.l10n.searchHint,
            onChanged: (q) => setState(() => _allergyQuery = q),
            onClear: () {
              _allergySearchController.clear();
              setState(() => _allergyQuery = '');
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final allergen in filteredCatalog)
                FilterChip(
                  label: Text(JCDomainL10n.allergen(context, allergen)),
                  selected: activeAllergyNames.contains(allergen.toLowerCase()),
                  onSelected: (selected) {
                    if (selected) {
                      context.read<HealthProfileBloc>().add(
                            HealthProfileAllergyAdded(
                              AllergyEntry(
                                name: allergen,
                                severity: _selectedSeverity,
                              ),
                            ),
                          );
                    } else {
                      context.read<HealthProfileBloc>().add(
                            HealthProfileAllergyRemoved(allergen),
                          );
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _customAllergyController,
                  label: context.l10n.addCustomAllergen,
                  hintText: JCDomainL10n.langCode(context) == 'en'
                      ? 'e.g. Sesame, Artificial Red 40'
                      : JCDomainL10n.allergen(context, 'Sesame'),
                  onSubmitted: (_) => _addCustomAllergy(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              JCPrimaryButton(
                label: context.l10n.addButton,
                icon: LucideIcons.plus,
                onPressed: _addCustomAllergy,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDietaryCard(
    BuildContext context, {
    required HealthProfile profile,
    required TextTheme textTheme,
  }) {
    final options = [
      DietaryPreference.vegetarian,
      DietaryPreference.vegan,
      DietaryPreference.eggetarian,
      DietaryPreference.nonVegetarian,
      DietaryPreference.jain,
      DietaryPreference.glutenFree,
      DietaryPreference.lowSugar,
      DietaryPreference.other,
      DietaryPreference.none,
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.dietLabel, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final diet in options)
                ChoiceChip(
                  label: Text(JCDomainL10n.diet(context, diet)),
                  selected: profile.dietaryPreference == diet,
                  onSelected: (_) =>
                      _updateProfile(profile.copyWith(dietaryPreference: diet)),
                ),
            ],
          ),
          if (profile.dietaryPreference == DietaryPreference.other) ...[
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _customDietController,
              label: context.l10n.specifyDietLabel,
              hintText: '',
              onChanged: (v) =>
                  _updateProfile(profile.copyWith(customDietaryNote: v.trim())),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryStepCard(
    BuildContext context, {
    required HealthProfile profile,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final conditions = <String>[
      if (profile.hasDiabetes) l10n.conditionDiabetes,
      if (profile.hasHighBloodPressure) l10n.conditionBp,
      if (profile.hasHeartConcerns) l10n.conditionHeart,
      if (profile.hasHighCholesterol) l10n.conditionCholesterol,
      if (profile.isPregnantOrNursing) l10n.conditionPregnancy,
      if (profile.hasSensitiveSkin) l10n.conditionSkin,
      ...profile.otherConsiderations,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.reviewPreferencesTitle, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                l10n.healthProfileSubtitle,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.base),
              _SummaryRow(
                title: l10n.personalInfoShort,
                value:
                    '${_nameController.text.trim().isEmpty ? l10n.noneListed : _nameController.text.trim()} • ${JCDomainL10n.ageGroup(context, profile.ageGroup)} • ${profile.country} (${JCDomainL10n.localizedLanguageName(context, profile.preferredLanguage)})',
                onEdit: () => _jumpToStep(0),
              ),
              Divider(color: colors.divider),
              _SummaryRow(
                title: l10n.healthConditionsTitle,
                value: conditions.isEmpty ? l10n.noneListed : conditions.join(', '),
                onEdit: () => _jumpToStep(1),
              ),
              Divider(color: colors.divider),
              _SummaryRow(
                title: l10n.allergyLabel,
                value: profile.allergies.isEmpty
                    ? l10n.noneListed
                    : profile.allergies
                        .map(
                          (a) => JCDomainL10n.langCode(context) == 'en'
                              ? '${a.name} (${a.severity.name})'
                              : '${JCDomainL10n.allergen(context, a.name)} (${JCDomainL10n.allergySeverity(context, a.severity)})',
                        )
                        .join(', '),
                onEdit: () => _jumpToStep(2),
              ),
              Divider(color: colors.divider),
              _SummaryRow(
                title: l10n.dietLabel,
                value: JCDomainL10n.diet(context, profile.dietaryPreference),
                onEdit: () => _jumpToStep(3),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: profile.privacyConsentAccepted,
                title: Text(l10n.consentPersonalizeLabel),
                subtitle: Text(l10n.privacyDisclaimerBody),
                onChanged: (v) =>
                    _updateProfile(profile.copyWith(privacyConsentAccepted: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    required this.onEdit,
  });

  final String title;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(value, style: textTheme.bodySmall),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: Text(context.l10n.editProfile)),
        ],
      ),
    );
  }
}
