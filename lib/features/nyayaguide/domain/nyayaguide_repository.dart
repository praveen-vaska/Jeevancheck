import 'package:equatable/equatable.dart';

import '../../../shared/models/user_and_alert_models.dart';

class NyayaChatMessage extends Equatable {
  const NyayaChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.attachmentLabel,
    this.actionSuggestions = const [],
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? attachmentLabel;
  final List<String> actionSuggestions;

  @override
  List<Object?> get props => [
        id,
        text,
        isUser,
        timestamp,
        attachmentLabel,
        actionSuggestions,
      ];
}

abstract class NyayaGuideRepository {
  Future<NyayaChatMessage> generateReply(String prompt, {String? attachment});
  Future<List<ComplaintDraft>> loadSavedDrafts();
  Future<ComplaintDraft> saveDraft(ComplaintDraft draft);
  Future<List<ComplaintDraft>> deleteDraft(String id);
  String buildComplaintDocument(ComplaintDraft draft);
}
