import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../../../../core/widgets/jc_voice_waveform.dart';
import '../../../settings/domain/settings_repository.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../domain/voice_assistant_repository.dart';
import '../bloc/voice_assistant_bloc.dart';

class VoiceAssistantPage extends StatefulWidget {
  const VoiceAssistantPage({super.key});

  @override
  State<VoiceAssistantPage> createState() => _VoiceAssistantPageState();
}

class _VoiceAssistantPageState extends State<VoiceAssistantPage> {
  final TextEditingController _textAltController = TextEditingController();

  @override
  void dispose() {
    _textAltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final settings = context.select<SettingsBloc, AppSettings>(
      (b) => b.state.settings,
    );
    final reduceMotion = settings.reducedMotion;
    final l10n = context.l10n;

    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.voiceHelp,
        subtitle: 'English • తెలుగు • हिन्दी',
      ),
      body: SafeArea(
        child: BlocBuilder<VoiceAssistantBloc, VoiceAssistantState>(
          builder: (context, state) {
            final isListening = state.status == VoiceStatus.listening;
            final isSpeaking = state.status == VoiceStatus.speaking;
            final isProcessing = state.status == VoiceStatus.processing;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    maxWidth: Breakpoints.readingMaxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final lang in VoiceLanguage.values) ...[
                                ChoiceChip(
                                  label: Text(
                                    lang.isEnabledInDemo
                                        ? lang.displayName
                                        : '${lang.shortCode} (Soon)',
                                  ),
                                  selected: state.language == lang,
                                  onSelected: (_) => context
                                      .read<VoiceAssistantBloc>()
                                      .add(VoiceLanguageChanged(lang)),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        AppCard(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            children: [
                              Text(
                                _statusTitle(state.status),
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.language.displayName,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.brand,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              JCVoiceWaveform(
                                isActive: isListening || isSpeaking,
                                reduceMotion: reduceMotion,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Semantics(
                                button: true,
                                label: isListening
                                    ? 'Stop listening'
                                    : 'Start voice listening',
                                child: GestureDetector(
                                  onTap: () {
                                    final bloc = context
                                        .read<VoiceAssistantBloc>();
                                    if (isListening) {
                                      bloc.add(const VoiceListeningStopped());
                                    } else {
                                      bloc.add(const VoiceListeningStarted());
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    width: isListening ? 92 : 82,
                                    height: isListening ? 92 : 82,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: isListening
                                            ? [
                                                colors.highConcern,
                                                colors.critical,
                                              ]
                                            : [colors.brandDeep, colors.brand],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              (isListening
                                                      ? colors.critical
                                                      : colors.brand)
                                                  .withValues(alpha: 0.34),
                                          blurRadius: isListening ? 24 : 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      isListening
                                          ? LucideIcons.square
                                          : LucideIcons.mic,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  if (isListening)
                                    JCPrimaryButton(
                                      label: 'Done',
                                      icon: LucideIcons.check,
                                      onPressed: () => context
                                          .read<VoiceAssistantBloc>()
                                          .add(const VoiceListeningStopped()),
                                    ),
                                  if (state.latestTurn != null)
                                    isSpeaking
                                        ? JCSecondaryButton(
                                            label: 'Stop Audio',
                                            icon: LucideIcons.volumeX,
                                            onPressed: () => context
                                                .read<VoiceAssistantBloc>()
                                                .add(
                                                  const VoicePlaybackStopped(),
                                                ),
                                          )
                                        : JCSecondaryButton(
                                            label: l10n.tapToListen,
                                            icon: LucideIcons.volume2,
                                            onPressed: () => context
                                                .read<VoiceAssistantBloc>()
                                                .add(
                                                  VoicePlaybackStarted(
                                                    state.latestTurn!.response,
                                                    speechRate:
                                                        settings.ttsSpeechRate,
                                                  ),
                                                ),
                                          ),
                                ],
                              ),
                              if (isProcessing) ...[
                                const SizedBox(height: AppSpacing.md),
                                const LinearProgressIndicator(),
                              ],
                              if (state.infoMessage != null) ...[
                                const SizedBox(height: AppSpacing.md),
                                JCDisclaimerBanner(
                                  shortTitle: state.infoMessage!,
                                  text: state.infoMessage!,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _textAltController,
                                      label: 'Or Type Your Question',
                                      hintText:
                                          'Ask about sugar, salt, expiry...',
                                      onSubmitted: (q) {
                                        context.read<VoiceAssistantBloc>().add(
                                          VoiceQuerySubmitted(q),
                                        );
                                        _textAltController.clear();
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  JCPrimaryButton(
                                    label: 'Ask',
                                    icon: LucideIcons.send,
                                    onPressed: () {
                                      context.read<VoiceAssistantBloc>().add(
                                        VoiceQuerySubmitted(
                                          _textAltController.text,
                                        ),
                                      );
                                      _textAltController.clear();
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final sample in [
                                    'Too much sugar for diabetes?',
                                    'Salt & blood pressure?',
                                    'How to check expiry?',
                                  ])
                                    ActionChip(
                                      label: Text(sample),
                                      onPressed: () => context
                                          .read<VoiceAssistantBloc>()
                                          .add(VoiceQuerySubmitted(sample)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (state.history.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          const JCSectionHeader(title: 'Replies'),
                          const SizedBox(height: AppSpacing.sm),
                          for (final turn in state.history) ...[
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(turn.language.shortCode),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          turn.query,
                                          style: textTheme.titleSmall,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Read aloud',
                                        icon: const Icon(
                                          LucideIcons.volume2,
                                          size: 18,
                                        ),
                                        onPressed: () => context
                                            .read<VoiceAssistantBloc>()
                                            .add(
                                              VoicePlaybackStarted(
                                                turn.response,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    turn.response,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.formatTime(turn.timestamp),
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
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

  String _statusTitle(VoiceStatus status) {
    return switch (status) {
      VoiceStatus.idle => 'Tap Mic to Ask',
      VoiceStatus.listening => 'Listening...',
      VoiceStatus.processing => 'Thinking...',
      VoiceStatus.responding => 'Answer Ready',
      VoiceStatus.speaking => 'Speaking...',
    };
  }
}
