import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../../../../shared/models/product_models.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../domain/ocr_models.dart';

/// Stage 3 of the OCR -> AI pipeline: lets users verify and correct extracted
/// label fields before submitting structured data for analysis.
class OcrReviewPage extends StatefulWidget {
  const OcrReviewPage({super.key, this.initialDraft});

  final OcrParsedLabel? initialDraft;

  @override
  State<OcrReviewPage> createState() => _OcrReviewPageState();
}

class _OcrReviewPageState extends State<OcrReviewPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _manufacturerController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _allergensController;
  late final TextEditingController _servingController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _carbsController;
  late final TextEditingController _sugarController;
  late final TextEditingController _addedSugarController;
  late final TextEditingController _sodiumController;
  late final TextEditingController _fatController;
  late final TextEditingController _satFatController;
  late final TextEditingController _proteinController;
  late final TextEditingController _fiberController;
  late final TextEditingController _strengthController;
  late final TextEditingController _dosageController;
  late final TextEditingController _warningsController;
  late final TextEditingController _usageController;
  late final TextEditingController _batchController;
  late ProductCategory _category;
  DateTime? _expiryDate;
  bool _showRawText = false;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDraft;
    _category = d?.category ?? ProductCategory.food;
    _expiryDate = d?.expiryDate;
    _nameController = TextEditingController(text: d?.productName ?? '');
    _manufacturerController = TextEditingController(text: d?.manufacturer ?? '');
    _ingredientsController = TextEditingController(
      text: d?.ingredients.join(', ') ?? '',
    );
    _allergensController = TextEditingController(
      text: d?.allergens.join(', ') ?? '',
    );
    _servingController = TextEditingController(text: d?.servingSize ?? '');
    _caloriesController = TextEditingController(
      text: d?.caloriesKcal?.toString() ?? '',
    );
    _carbsController = TextEditingController(
      text: d?.carbsG?.toString() ?? '',
    );
    _sugarController = TextEditingController(text: d?.sugarG?.toString() ?? '');
    _addedSugarController = TextEditingController(
      text: d?.addedSugarG?.toString() ?? '',
    );
    _sodiumController = TextEditingController(
      text: d?.sodiumMg?.toString() ?? '',
    );
    _fatController = TextEditingController(
      text: d?.totalFatG?.toString() ?? '',
    );
    _satFatController = TextEditingController(
      text: d?.saturatedFatG?.toString() ?? '',
    );
    _proteinController = TextEditingController(
      text: d?.proteinG?.toString() ?? '',
    );
    _fiberController = TextEditingController(text: d?.fiberG?.toString() ?? '');
    _strengthController = TextEditingController(text: d?.strength ?? '');
    _dosageController = TextEditingController(
      text: d?.dosageInstructions ?? '',
    );
    _warningsController = TextEditingController(
      text: d?.cosmeticWarnings ?? '',
    );
    _usageController = TextEditingController(
      text: d?.usageInstructions ?? '',
    );
    _batchController = TextEditingController(text: d?.batchNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _ingredientsController.dispose();
    _allergensController.dispose();
    _servingController.dispose();
    _caloriesController.dispose();
    _carbsController.dispose();
    _sugarController.dispose();
    _addedSugarController.dispose();
    _sodiumController.dispose();
    _fatController.dispose();
    _satFatController.dispose();
    _proteinController.dispose();
    _fiberController.dispose();
    _strengthController.dispose();
    _dosageController.dispose();
    _warningsController.dispose();
    _usageController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  double? _parseNum(TextEditingController c) =>
      double.tryParse(c.text.trim());

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  void _submitForAnalysis() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ingredientsList = _ingredientsController.text
        .split(RegExp(r'[,;\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final allergensList = _allergensController.text
        .split(RegExp(r'[,;\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final base = widget.initialDraft;
    final verified = OcrParsedLabel(
      rawText: base?.rawText ?? '',
      category: _category,
      confidence: 0.90,
      blocks: base?.blocks ?? const <OcrTextBlockInfo>[],
      imagePath: base?.imagePath,
      productName: _nameController.text.trim(),
      manufacturer: _manufacturerController.text.trim(),
      ingredients: ingredientsList,
      allergens: allergensList,
      servingSize: _servingController.text.trim().isEmpty
          ? null
          : _servingController.text.trim(),
      caloriesKcal: _parseNum(_caloriesController),
      carbsG: _parseNum(_carbsController),
      sugarG: _parseNum(_sugarController),
      addedSugarG: _parseNum(_addedSugarController),
      sodiumMg: _parseNum(_sodiumController),
      totalFatG: _parseNum(_fatController),
      saturatedFatG: _parseNum(_satFatController),
      proteinG: _parseNum(_proteinController),
      fiberG: _parseNum(_fiberController),
      expiryDate: _expiryDate,
      manufacturingDate: base?.manufacturingDate,
      batchNumber: _batchController.text.trim().isEmpty
          ? null
          : _batchController.text.trim(),
      activeIngredients: _category == ProductCategory.medicines
          ? ingredientsList
          : const [],
      strength: _strengthController.text.trim(),
      dosageInstructions: _dosageController.text.trim(),
      cosmeticWarnings: _warningsController.text.trim(),
      usageInstructions: _usageController.text.trim(),
      scanMethod: base?.scanMethod ?? 'User-Verified OCR',
    );

    final product = verified.toProduct();
    final profile = context.read<HealthProfileBloc>().state.profile;
    context.push(
      '/analysis/loading',
      extra: {
        'product': product,
        'ocrDraft': verified,
        'profile': profile,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final draft = widget.initialDraft;
    final confPct = ((draft?.confidence ?? 0.85) * 100).round();

    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.verifyLabelTitle,
        subtitle: l10n.verifyLabelSub,
      ),
      body: SafeArea(
        child: ResponsiveConstrainedContainer(
          maxWidth: Breakpoints.readingMaxWidth,
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                JCDisclaimerBanner(
                  isWarning: draft?.requiresManualReview ?? false,
                  shortTitle:
                      '${l10n.confidencePrefix}: $confPct% — ${l10n.verifyLabelSub}',
                  text: l10n.ocrDisclaimerBody,
                ),
                if (draft != null && draft.qualityWarnings.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    backgroundColor: colors.cautionContainer,
                    borderColor: colors.caution.withValues(alpha: 0.4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final w in draft.qualityWarnings)
                          Text('• $w', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
                if (draft?.imagePath != null &&
                    File(draft!.imagePath!).existsSync()) ...[
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: AppRadius.lgAll,
                    child: Image.file(
                      File(draft.imagePath!),
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.productDetailsTitle, style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _nameController,
                        label: l10n.productNameLabel,
                        hintText: 'e.g. Peanut Chikki',
                        validator: (v) => v == null || v.trim().isEmpty
                            ? l10n.productNameLabel
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _manufacturerController,
                        label: l10n.brandOptionalLabel,
                        hintText: 'e.g. Local Craft Foods',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(l10n.categoryFieldLabel, style: textTheme.labelLarge),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final cat in ProductCategory.values)
                            ChoiceChip(
                              label: Text(JCDomainL10n.category(context, cat)),
                              selected: _category == cat,
                              onSelected: (_) => setState(() => _category = cat),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _ingredientsController,
                        label: l10n.ingredientsCsvLabel,
                        hintText: 'e.g. Peanuts, Sugar, Jaggery',
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? l10n.ingredientsCsvLabel
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _allergensController,
                        label: l10n.allergensOptionalLabel,
                        hintText: 'e.g. Peanuts, Milk',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_category == ProductCategory.food ||
                    _category == ProductCategory.beverages)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.nutritionFactsTitle,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _servingController,
                          label: l10n.servingSizeLabel,
                          hintText: 'e.g. 30g',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _caloriesController,
                                label:
                                    '${l10n.nutritionCalories} (${l10n.caloriesPerServingUnit})',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppTextField(
                                controller: _carbsController,
                                label:
                                    '${l10n.nutritionCarbs} (${l10n.gramsUnit})',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _sugarController,
                                label: l10n.totalSugarG,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppTextField(
                                controller: _addedSugarController,
                                label: l10n.addedSugarG,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _sodiumController,
                                label: l10n.sodiumMg,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppTextField(
                                controller: _proteinController,
                                label: l10n.proteinG,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _fatController,
                                label: l10n.totalFatG,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppTextField(
                                controller: _satFatController,
                                label: l10n.saturatedFatG,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _fiberController,
                          label: l10n.fiberG,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_category == ProductCategory.medicines)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.medicineFieldsTitle, style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _strengthController,
                          label: l10n.strengthFieldLabel,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _dosageController,
                          label: l10n.printedDosageFieldLabel,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                if (_category == ProductCategory.cosmetics ||
                    _category == ProductCategory.personalCare)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.cosmeticFieldsTitle, style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _usageController,
                          label: l10n.usageInstructionsFieldLabel,
                          maxLines: 2,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _warningsController,
                          label: l10n.packageWarningsFieldLabel,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.batchExpiryTitle, style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: _batchController,
                        label: l10n.batchNumberFieldLabel,
                        hintText: 'e.g. BN-204',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: _pickExpiryDate,
                        icon: const Icon(LucideIcons.calendarClock, size: 17),
                        label: Text(
                          _expiryDate == null
                              ? l10n.setExpiryDateBtn
                              : '${l10n.expiryLabel}: ${JCDomainL10n.localizedShortDate(context, _expiryDate!)}',
                        ),
                      ),
                    ],
                  ),
                ),
                if ((draft?.rawText ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showRawText = !_showRawText),
                    icon: Icon(
                      _showRawText
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 16,
                    ),
                    label: Text(
                      _showRawText
                          ? l10n.hideRawOcrBtn
                          : '${l10n.viewRawOcrPrefix} (${draft!.blocks.length})',
                    ),
                  ),
                  if (_showRawText)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.subtleSurface,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: SelectableText(
                        draft!.rawText,
                        style: textTheme.bodySmall,
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.lg),
                JCPrimaryButton(
                  label: l10n.analyzeProductBtn,
                  icon: LucideIcons.sparkles,
                  expand: true,
                  onPressed: _submitForAnalysis,
                ),
                const SizedBox(height: AppSpacing.base),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
