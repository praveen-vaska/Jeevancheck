import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../mock_data/mock_complaints.dart';
import '../../domain/nyayaguide_repository.dart';
import '../bloc/nyayaguide_bloc.dart';

class NyayaGuideChatPage extends StatefulWidget {
  const NyayaGuideChatPage({super.key});

  @override
  State<NyayaGuideChatPage> createState() => _NyayaGuideChatPageState();
}

class _NyayaGuideChatPageState extends State<NyayaGuideChatPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedAttachment;

  @override
  void initState() {
    super.initState();
    context.read<NyayaGuideBloc>().add(const NyayaGuideInitialized());
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? overrideText]) {
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty) return;
    context.read<NyayaGuideBloc>().add(
          NyayaMessageSent(text, attachment: _selectedAttachment),
        );
    if (overrideText == null) _inputController.clear();
    setState(() => _selectedAttachment = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: JCCustomAppBar(
        title: 'NyayaGuide AI Chat',
        subtitle: 'Educational consumer guidance',
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/nyayaguide/complaint'),
            icon: const Icon(LucideIcons.filePenLine, size: 17),
            label: const Text('Draft Letter'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.readingMaxWidth),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: JCDisclaimerBanner(
                    text: AppConstants.legalDisclaimer,
                  ),
                ),
                Expanded(
                  child: BlocBuilder<NyayaGuideBloc, NyayaGuideState>(
                    builder: (context, state) {
                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppSpacing.base),
                        itemCount: state.messages.length + (state.isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (state.isTyping && index == state.messages.length) {
                            return _TypingBubble(colors: colors);
                          }
                          final msg = state.messages[index];
                          return _ChatBubble(
                            message: msg,
                            colors: colors,
                            textTheme: textTheme,
                            onCopy: () async {
                              await Clipboard.setData(
                                ClipboardData(text: msg.text),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Response copied.')),
                              );
                            },
                            onSuggestionTap: (prompt) => _send(prompt),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final topic in MockComplaints.nyayaTopics.take(4)) ...[
                          ActionChip(
                            label: Text(topic),
                            onPressed: () => _send(topic),
                          ),
                          const SizedBox(width: AppSpacing.xs + 2),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_selectedAttachment != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InputChip(
                        avatar: const Icon(LucideIcons.paperclip, size: 15),
                        label: Text(_selectedAttachment!),
                        onDeleted: () =>
                            setState(() => _selectedAttachment = null),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  child: Row(
                    children: [
                      JCIconButton(
                        icon: LucideIcons.paperclip,
                        tooltip: 'Attach sample evidence',
                        onPressed: () {
                          setState(() {
                            _selectedAttachment =
                                'Sample Label & Purchase Bill Photo';
                          });
                        },
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      JCIconButton(
                        icon: LucideIcons.mic,
                        tooltip: 'Voice input',
                        onPressed: () => context.push('/voice-assistant'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Ask about consumer rights or labeling...',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      JCPrimaryButton(
                        label: 'Send',
                        icon: LucideIcons.send,
                        onPressed: () => _send(),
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
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.colors,
    required this.textTheme,
    required this.onCopy,
    required this.onSuggestionTap,
  });

  final NyayaChatMessage message;
  final JCColorTokens colors;
  final TextTheme textTheme;
  final VoidCallback onCopy;
  final ValueChanged<String> onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            color: isUser ? colors.brand : colors.surface,
            borderRadius: AppRadius.lgAll,
            border: isUser ? null : Border.all(color: colors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.attachmentLabel != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'Attached: ${message.attachmentLabel}',
                    style: textTheme.labelSmall?.copyWith(
                      color: isUser
                          ? Colors.white.withValues(alpha: 0.9)
                          : colors.brand,
                    ),
                  ),
                ),
              Text(
                message.text,
                style: textTheme.bodyMedium?.copyWith(
                  color: isUser ? Colors.white : colors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppFormatters.formatTime(message.timestamp),
                    style: textTheme.labelSmall?.copyWith(
                      color: isUser
                          ? Colors.white.withValues(alpha: 0.8)
                          : colors.secondaryText,
                    ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: onCopy,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.copy,
                            size: 13,
                            color: colors.secondaryText,
                          ),
                          const SizedBox(width: 4),
                          Text('Copy', style: textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              if (!isUser && message.actionSuggestions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in message.actionSuggestions)
                      ActionChip(
                        label: Text(s),
                        onPressed: () => onSuggestionTap(s),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.colors});

  final JCColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: colors.divider),
        ),
        child: Text(
          'NyayaGuide is typing guidance...',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
