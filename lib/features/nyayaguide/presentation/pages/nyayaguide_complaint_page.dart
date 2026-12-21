import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/platform_capabilities_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../../../../shared/models/user_and_alert_models.dart';
import '../bloc/nyayaguide_bloc.dart';

class NyayaGuideComplaintPage extends StatefulWidget {
  const NyayaGuideComplaintPage({super.key, this.initialDraft});

  final ComplaintDraft? initialDraft;

  @override
  State<NyayaGuideComplaintPage> createState() =>
      _NyayaGuideComplaintPageState();
}

class _NyayaGuideComplaintPageState extends State<NyayaGuideComplaintPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _productController;
  late final TextEditingController _brandController;
  late final TextEditingController _descController;
  late final TextEditingController _purchaseController;
  late final TextEditingController _letterEditController;

  String _issueCategory = 'Misleading Front-of-Pack Claim';
  DateTime _incidentDate = DateTime.now();
  final List<String> _evidenceTags = ['Product pack photo', 'Purchase receipt'];
  final List<String> _attachedImagePaths = [];
  bool _isEditingLetter = false;
  bool _isExportingPdf = false;

  static const _categories = [
    'Misleading Front-of-Pack Claim',
    'Expired Product Sold',
    'Defective / Damaged Seal',
    'Incorrect / Missing Labeling',
    'Suspected Unsafe Product',
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.initialDraft;
    _productController = TextEditingController(text: d?.productName ?? '');
    _brandController = TextEditingController(text: d?.brand ?? '');
    _descController = TextEditingController(text: d?.description ?? '');
    _purchaseController = TextEditingController(text: d?.purchaseDetails ?? '');
    _letterEditController = TextEditingController(
      text: d?.generatedLetter ?? '',
    );
    if (d != null) {
      _issueCategory = d.issueCategory;
      _incidentDate = d.incidentDate;
      _evidenceTags
        ..clear()
        ..addAll(d.evidenceNotes);
    }
  }

  @override
  void dispose() {
    _productController.dispose();
    _brandController.dispose();
    _descController.dispose();
    _purchaseController.dispose();
    _letterEditController.dispose();
    super.dispose();
  }

  Future<void> _pickIncidentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _incidentDate,
      firstDate: DateTime(2022),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _incidentDate = picked);
  }

  Future<void> _attachSupportingImage() async {
    final path = await sl<PlatformCapabilitiesService>().pickImagePath();
    if (!mounted || path == null || path.isEmpty) return;
    setState(() {
      if (!_attachedImagePaths.contains(path)) {
        _attachedImagePaths.add(path);
      }
      final name = path.split(RegExp(r'[/\\]')).last;
      final tag = 'Photo: $name';
      if (!_evidenceTags.contains(tag)) {
        _evidenceTags.add(tag);
      }
    });
  }

  void _generateDraft() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = ComplaintDraft(
      id: widget.initialDraft?.id ??
          'draft_${DateTime.now().millisecondsSinceEpoch}',
      productName: _productController.text.trim(),
      brand: _brandController.text.trim(),
      issueCategory: _issueCategory,
      description: _descController.text.trim(),
      purchaseDetails: _purchaseController.text.trim(),
      incidentDate: _incidentDate,
      createdAt: widget.initialDraft?.createdAt ?? DateTime.now(),
      evidenceNotes: List<String>.from(_evidenceTags),
    );
    context.read<NyayaGuideBloc>().add(NyayaComplaintGenerated(draft));
  }

  Future<Uint8List> _buildComplaintPdfBytes(ComplaintDraft draft) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'JeevanCheck Consumer Complaint Draft',
              style: const pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey500),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              'VERIFICATION NOTICE: This draft is user-editable and requires your verification before submission. JeevanCheck does not file complaints automatically or provide legal advice.',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Product: ${draft.productName} (${draft.brand})',
            style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('Category: ${draft.issueCategory}'),
          pw.Text(
            'Purchase / Observation Date: ${AppFormatters.formatShortDate(draft.incidentDate)}',
          ),
          if (draft.evidenceNotes.isNotEmpty)
            pw.Text('Evidence Checklist: ${draft.evidenceNotes.join(', ')}'),
          pw.SizedBox(height: 16),
          pw.Text(
            draft.generatedLetter,
            style: const pw.TextStyle(fontSize: 11, lineSpacing: 4),
          ),
        ],
      ),
    );
    return doc.save();
  }

  Future<void> _exportPdf(ComplaintDraft draft) async {
    setState(() => _isExportingPdf = true);
    try {
      final bytes = await _buildComplaintPdfBytes(draft);
      await Printing.layoutPdf(
        name: 'JeevanCheck_Complaint_${draft.id}.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF preview unavailable on this runner; copy or share text instead.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _shareDraft(ComplaintDraft draft) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: draft.generatedLetter,
          subject: 'Consumer Complaint Draft — ${draft.productName}',
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: draft.generatedLetter));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draft copied to clipboard for sharing.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const JCCustomAppBar(
        title: 'Consumer Complaint Generator',
        subtitle: 'Structured complaint draft & PDF export',
      ),
      body: SafeArea(
        child: BlocConsumer<NyayaGuideBloc, NyayaGuideState>(
          listenWhen: (prev, curr) =>
              curr.activeDraft != prev.activeDraft ||
              (curr.statusMessage != null &&
                  curr.statusMessage != prev.statusMessage),
          listener: (context, state) {
            if (state.activeDraft != null) {
              _letterEditController.text = state.activeDraft!.generatedLetter;
            }
            if (state.statusMessage != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.statusMessage!)));
            }
          },
          builder: (context, state) {
            final activeDraft = state.activeDraft ?? widget.initialDraft;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    maxWidth: 1080,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const JCDisclaimerBanner(
                          isWarning: true,
                          icon: LucideIcons.scale,
                          shortTitle:
                              'AI-assisted draft — verify all details before submission',
                          text: AppConstants.legalDisclaimer,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ResponsiveLayout(
                          builder: (context, sizeClass, _) {
                            final isWide =
                                sizeClass == WindowSizeClass.expanded ||
                                sizeClass == WindowSizeClass.largeDesktop ||
                                sizeClass == WindowSizeClass.extraLarge;
                            final formCard = _buildForm(context, textTheme);
                            final previewCard = _buildPreviewCard(
                              context,
                              activeDraft: activeDraft,
                              colors: colors,
                              textTheme: textTheme,
                            );

                            if (isWide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: formCard),
                                  const SizedBox(width: AppSpacing.xl),
                                  Expanded(flex: 5, child: previewCard),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                formCard,
                                const SizedBox(height: AppSpacing.lg),
                                previewCard,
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

  Widget _buildForm(BuildContext context, TextTheme textTheme) {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Complaint Details', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.base),
            AppTextField(
              controller: _productController,
              label: 'Product Name',
              hintText: 'e.g. SunOrchard Mixed Fruit Nectar',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter product name' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _brandController,
              label: 'Manufacturer / Brand Details',
              hintText: 'e.g. OrchardSip Foods Pvt. Ltd.',
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Complaint Category', style: textTheme.titleSmall),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _issueCategory,
              isExpanded: true,
              items: [
                for (final c in _categories)
                  DropdownMenuItem(
                    value: c,
                    child: Text(
                      c,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _issueCategory = val);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _descController,
              label: 'Complaint Description',
              hintText:
                  'Explain what was misleading, expired, damaged, or unclear...',
              maxLines: 4,
              validator: (v) => v == null || v.trim().length < 10
                  ? 'Please describe the issue briefly'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _purchaseController,
              label: 'Purchase Details (Store, Invoice, Price)',
              hintText: 'e.g. City Mart, Bill #4812, ₹85',
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickIncidentDate,
              icon: const Icon(LucideIcons.calendar, size: 17),
              label: Text(
                'Purchase Date: ${AppFormatters.formatShortDate(_incidentDate)}',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Supporting Evidence & Images',
                    style: textTheme.titleSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: _attachSupportingImage,
                  icon: const Icon(LucideIcons.imagePlus, size: 16),
                  label: const Text('Upload Image'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final item in [
                  'Product pack photo',
                  'Ingredient label photo',
                  'Expiry stamp photo',
                  'Purchase receipt',
                  ..._evidenceTags.where((t) => t.startsWith('Photo: ')),
                ])
                  FilterChip(
                    label: Text(item),
                    selected: _evidenceTags.contains(item),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _evidenceTags.add(item);
                        } else {
                          _evidenceTags.remove(item);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            JCPrimaryButton(
              label: 'Generate Structured Draft',
              icon: LucideIcons.fileCheck2,
              expand: true,
              onPressed: _generateDraft,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard(
    BuildContext context, {
    required ComplaintDraft? activeDraft,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    if (activeDraft == null || activeDraft.generatedLetter.isEmpty) {
      return const AppCard(
        child: JCEmptyState(
          title: 'Complaint Preview',
          description:
              'Fill in the details and tap "Generate Structured Draft" to preview, edit, export as PDF, or share.',
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Document Preview',
                  style: textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  if (_isEditingLetter) {
                    context.read<NyayaGuideBloc>().add(
                          NyayaComplaintUpdated(
                            activeDraft.copyWith(
                              generatedLetter: _letterEditController.text,
                            ),
                          ),
                        );
                  }
                  setState(() => _isEditingLetter = !_isEditingLetter);
                },
                icon: Icon(
                  _isEditingLetter ? LucideIcons.save : LucideIcons.pencil,
                  size: 16,
                ),
                label: Text(_isEditingLetter ? 'Save Edits' : 'Edit'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.subtleSurface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: colors.divider),
            ),
            child: _isEditingLetter
                ? TextField(
                    controller: _letterEditController,
                    maxLines: 14,
                    style: textTheme.bodySmall,
                  )
                : SelectableText(
                    activeDraft.generatedLetter,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.primaryText,
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              JCPrimaryButton(
                label: 'Export PDF',
                icon: LucideIcons.fileDown,
                isLoading: _isExportingPdf,
                onPressed: () => _exportPdf(activeDraft),
              ),
              JCSecondaryButton(
                label: 'Share',
                icon: LucideIcons.share2,
                onPressed: () => _shareDraft(activeDraft),
              ),
              JCSecondaryButton(
                label: 'Copy Text',
                icon: LucideIcons.copy,
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: activeDraft.generatedLetter),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Draft copied to clipboard.')),
                  );
                },
              ),
              JCSecondaryButton(
                label: 'Save Copy',
                icon: LucideIcons.bookmarkCheck,
                onPressed: () => context.read<NyayaGuideBloc>().add(
                      NyayaComplaintUpdated(activeDraft),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
