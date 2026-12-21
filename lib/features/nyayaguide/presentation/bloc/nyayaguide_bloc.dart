import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/nyayaguide/domain/nyayaguide_repository.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

sealed class NyayaGuideEvent extends Equatable {
  const NyayaGuideEvent();
  @override
  List<Object?> get props => [];
}

class NyayaGuideInitialized extends NyayaGuideEvent {
  const NyayaGuideInitialized();
}

class NyayaMessageSent extends NyayaGuideEvent {
  const NyayaMessageSent(this.text, {this.attachment});
  final String text;
  final String? attachment;
  @override
  List<Object?> get props => [text, attachment];
}

class NyayaComplaintGenerated extends NyayaGuideEvent {
  const NyayaComplaintGenerated(this.draft);
  final ComplaintDraft draft;
  @override
  List<Object?> get props => [draft];
}

class NyayaComplaintUpdated extends NyayaGuideEvent {
  const NyayaComplaintUpdated(this.draft);
  final ComplaintDraft draft;
  @override
  List<Object?> get props => [draft];
}

class NyayaComplaintDeleted extends NyayaGuideEvent {
  const NyayaComplaintDeleted(this.draftId);
  final String draftId;
  @override
  List<Object?> get props => [draftId];
}

class NyayaGuideState extends Equatable {
  const NyayaGuideState({
    this.messages = const [],
    this.isTyping = false,
    this.savedDrafts = const [],
    this.activeDraft,
    this.statusMessage,
  });

  final List<NyayaChatMessage> messages;
  final bool isTyping;
  final List<ComplaintDraft> savedDrafts;
  final ComplaintDraft? activeDraft;
  final String? statusMessage;

  NyayaGuideState copyWith({
    List<NyayaChatMessage>? messages,
    bool? isTyping,
    List<ComplaintDraft>? savedDrafts,
    ComplaintDraft? activeDraft,
    bool clearActiveDraft = false,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return NyayaGuideState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      savedDrafts: savedDrafts ?? this.savedDrafts,
      activeDraft:
          clearActiveDraft ? null : (activeDraft ?? this.activeDraft),
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  List<Object?> get props => [
        messages,
        isTyping,
        savedDrafts,
        activeDraft,
        statusMessage,
      ];
}

class NyayaGuideBloc extends Bloc<NyayaGuideEvent, NyayaGuideState> {
  NyayaGuideBloc(this._repository) : super(const NyayaGuideState()) {
    on<NyayaGuideInitialized>(_onInit);
    on<NyayaMessageSent>(_onSend);
    on<NyayaComplaintGenerated>(_onGenerateDraft);
    on<NyayaComplaintUpdated>(_onUpdateDraft);
    on<NyayaComplaintDeleted>(_onDeleteDraft);
  }

  final NyayaGuideRepository _repository;

  Future<void> _onInit(
    NyayaGuideInitialized event,
    Emitter<NyayaGuideState> emit,
  ) async {
    final drafts = await _repository.loadSavedDrafts();
    final initialMessages = state.messages.isNotEmpty
        ? state.messages
        : [
            NyayaChatMessage(
              id: 'nyaya_welcome',
              text:
                  'Namaste! I am NyayaGuide. Ask about misleading product claims, expired items, defective seals, or how to prepare a consumer grievance draft. (Educational guidance only — not formal legal advice.)',
              isUser: false,
              timestamp: DateTime.now(),
              actionSuggestions: const [
                'What if I bought an expired product?',
                'Front label says 100% Natural but has added sugar',
              ],
            ),
          ];
    emit(state.copyWith(
      messages: initialMessages,
      savedDrafts: drafts,
      clearStatus: true,
    ));
  }

  Future<void> _onSend(
    NyayaMessageSent event,
    Emitter<NyayaGuideState> emit,
  ) async {
    if (event.text.trim().isEmpty) return;
    final userMsg = NyayaChatMessage(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      text: event.text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
      attachmentLabel: event.attachment,
    );
    emit(state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true,
      clearStatus: true,
    ));

    final reply = await _repository.generateReply(
      event.text.trim(),
      attachment: event.attachment,
    );
    emit(state.copyWith(
      messages: [...state.messages, reply],
      isTyping: false,
    ));
  }

  Future<void> _onGenerateDraft(
    NyayaComplaintGenerated event,
    Emitter<NyayaGuideState> emit,
  ) async {
    final letter = _repository.buildComplaintDocument(event.draft);
    final saved = await _repository.saveDraft(
      event.draft.copyWith(generatedLetter: letter),
    );
    final drafts = await _repository.loadSavedDrafts();
    emit(state.copyWith(
      activeDraft: saved,
      savedDrafts: drafts,
      statusMessage:
          'Mock complaint draft saved locally. Remember: this has NOT been officially submitted.',
    ));
  }

  Future<void> _onUpdateDraft(
    NyayaComplaintUpdated event,
    Emitter<NyayaGuideState> emit,
  ) async {
    final saved = await _repository.saveDraft(event.draft);
    final drafts = await _repository.loadSavedDrafts();
    emit(state.copyWith(
      activeDraft: saved,
      savedDrafts: drafts,
      statusMessage: 'Complaint draft changes saved locally.',
    ));
  }

  Future<void> _onDeleteDraft(
    NyayaComplaintDeleted event,
    Emitter<NyayaGuideState> emit,
  ) async {
    final drafts = await _repository.deleteDraft(event.draftId);
    emit(state.copyWith(
      savedDrafts: drafts,
      clearActiveDraft: state.activeDraft?.id == event.draftId,
      statusMessage: 'Draft deleted.',
    ));
  }
}
