import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/core/services/platform_capabilities_service.dart';
import 'package:jeevancheck/features/voice_assistant/domain/voice_assistant_repository.dart';

enum VoiceStatus {
  idle,
  listening,
  processing,
  responding,
  speaking,
}

sealed class VoiceAssistantEvent extends Equatable {
  const VoiceAssistantEvent();
  @override
  List<Object?> get props => [];
}

class VoiceLanguageChanged extends VoiceAssistantEvent {
  const VoiceLanguageChanged(this.language);
  final VoiceLanguage language;
  @override
  List<Object?> get props => [language];
}

class VoiceListeningStarted extends VoiceAssistantEvent {
  const VoiceListeningStarted();
}

class VoiceListeningStopped extends VoiceAssistantEvent {
  const VoiceListeningStopped({this.transcript});
  final String? transcript;
  @override
  List<Object?> get props => [transcript];
}

class VoiceQuerySubmitted extends VoiceAssistantEvent {
  const VoiceQuerySubmitted(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class VoicePlaybackStarted extends VoiceAssistantEvent {
  const VoicePlaybackStarted(this.text, {this.speechRate = 0.34});
  final String text;
  final double speechRate;
  @override
  List<Object?> get props => [text, speechRate];
}

class VoicePlaybackStopped extends VoiceAssistantEvent {
  const VoicePlaybackStopped();
}

class VoiceAssistantState extends Equatable {
  const VoiceAssistantState({
    this.status = VoiceStatus.idle,
    this.language = VoiceLanguage.english,
    this.liveTranscript = '',
    this.history = const [],
    this.infoMessage,
  });

  final VoiceStatus status;
  final VoiceLanguage language;
  final String liveTranscript;
  final List<VoiceTurn> history;
  final String? infoMessage;

  VoiceTurn? get latestTurn => history.isNotEmpty ? history.first : null;

  VoiceAssistantState copyWith({
    VoiceStatus? status,
    VoiceLanguage? language,
    String? liveTranscript,
    List<VoiceTurn>? history,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return VoiceAssistantState(
      status: status ?? this.status,
      language: language ?? this.language,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      history: history ?? this.history,
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        language,
        liveTranscript,
        history,
        infoMessage,
      ];
}

class VoiceAssistantBloc
    extends Bloc<VoiceAssistantEvent, VoiceAssistantState> {
  VoiceAssistantBloc({
    required this._repository,
    required this._capabilities,
  })  : super(const VoiceAssistantState()) {
    on<VoiceLanguageChanged>(_onLanguageChanged);
    on<VoiceListeningStarted>(_onStartListening);
    on<VoiceListeningStopped>(_onStopListening);
    on<VoiceQuerySubmitted>(_onSubmitQuery);
    on<VoicePlaybackStarted>(_onSpeak);
    on<VoicePlaybackStopped>(_onStopSpeak);
  }

  final VoiceAssistantRepository _repository;
  final PlatformCapabilitiesService _capabilities;

  void _onLanguageChanged(
    VoiceLanguageChanged event,
    Emitter<VoiceAssistantState> emit,
  ) {
    emit(state.copyWith(
      language: event.language,
      infoMessage: event.language.isEnabledInDemo
          ? 'Voice language set to ${event.language.displayName}.'
          : '${event.language.displayName} is structured for upcoming localization; replies preview in English.',
    ));
  }

  Future<void> _onStartListening(
    VoiceListeningStarted event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    await _capabilities.stopSpeaking();
    emit(state.copyWith(
      status: VoiceStatus.listening,
      liveTranscript: '',
      clearInfo: true,
    ));

    final ready = await _capabilities.initializeSpeech();
    if (ready) {
      await _capabilities.startListening(
        localeId: state.language.localeCode,
        onResult: (words, isFinal) {
          if (isFinal && words.trim().isNotEmpty) {
            add(VoiceListeningStopped(transcript: words));
          }
        },
      );
    } else {
      emit(state.copyWith(
        infoMessage:
            'Microphone speech plugin unavailable on this device — simulated voice mode & text input are active.',
      ));
    }
  }

  Future<void> _onStopListening(
    VoiceListeningStopped event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    await _capabilities.stopListening();
    final transcript = (event.transcript != null && event.transcript!.trim().isNotEmpty)
        ? event.transcript!.trim()
        : _defaultSampleForLanguage(state.language);
    await _processText(transcript, emit);
  }

  Future<void> _onSubmitQuery(
    VoiceQuerySubmitted event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    if (event.query.trim().isEmpty) return;
    await _processText(event.query.trim(), emit);
  }

  Future<void> _processText(
    String query,
    Emitter<VoiceAssistantState> emit,
  ) async {
    emit(state.copyWith(
      status: VoiceStatus.processing,
      liveTranscript: query,
      clearInfo: true,
    ));
    final turn = await _repository.processQuery(
      query: query,
      language: state.language,
    );
    emit(state.copyWith(
      status: VoiceStatus.responding,
      history: [turn, ...state.history],
    ));
  }

  Future<void> _onSpeak(
    VoicePlaybackStarted event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    emit(state.copyWith(status: VoiceStatus.speaking));
    final started = await _capabilities.speak(
      text: event.text,
      languageCode: state.language.localeCode,
      speechRate: event.speechRate,
      onComplete: () => add(const VoicePlaybackStopped()),
    );
    if (!started) {
      emit(state.copyWith(
        infoMessage: 'Audio TTS unavailable in this environment; showing full transcript playback state.',
      ));
    }
  }

  Future<void> _onStopSpeak(
    VoicePlaybackStopped event,
    Emitter<VoiceAssistantState> emit,
  ) async {
    await _capabilities.stopSpeaking();
    emit(state.copyWith(
      status: state.history.isNotEmpty
          ? VoiceStatus.responding
          : VoiceStatus.idle,
    ));
  }

  String _defaultSampleForLanguage(VoiceLanguage lang) {
    return switch (lang) {
      VoiceLanguage.telugu => 'ఈ ఉత్పత్తిలో చక్కెర ఎక్కువగా ఉందా?',
      VoiceLanguage.hindi => 'क्या इस उत्पाद में चीनी अधिक है?',
      _ => 'Does this snack have too much sugar for diabetes?',
    };
  }
}
