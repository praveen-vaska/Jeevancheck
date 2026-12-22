import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Platform capability & hardware bridge wrapping permissions, camera,
/// image picker, speech-to-text, and text-to-speech with graceful fallbacks.
class PlatformCapabilitiesService {
  PlatformCapabilitiesService({
    this._imagePicker,
    this._speechToText,
    this._flutterTts,
    this.enableHardwarePlugins = true,
  });

  final ImagePicker? _imagePicker;
  final SpeechToText? _speechToText;
  final FlutterTts? _flutterTts;
  final bool enableHardwarePlugins;

  FlutterTts? _cachedTts;
  bool _ttsInitialized = false;
  int _ttsSessionId = 0;
  Completer<void>? _activeInterruptCompleter;

  // Saved cursor state for exact-position Pause -> Resume playback.
  List<String> _lastSegments = const [];
  String _lastLanguageCode = 'en-IN';
  double _lastSpeechRate = 0.34;
  int _resumeSegmentIdx = 0;
  int _resumeChunkIdx = 0;
  void Function(int index, int total)? _lastOnSegmentChanged;
  VoidCallback? _lastOnComplete;

  FlutterTts _getTts() {
    if (_cachedTts != null) return _cachedTts!;
    final instance = _flutterTts ?? FlutterTts();
    _cachedTts = instance;
    return instance;
  }

  Future<void> _ensureTtsConfigured(FlutterTts tts) async {
    if (_ttsInitialized) return;
    _ttsInitialized = true;
    await tts.awaitSpeakCompletion(true);
    tts.setErrorHandler((_) {
      if (!(_activeInterruptCompleter?.isCompleted ?? true)) {
        _activeInterruptCompleter?.complete();
      }
    });
    tts.setCancelHandler(() {
      if (!(_activeInterruptCompleter?.isCompleted ?? true)) {
        _activeInterruptCompleter?.complete();
      }
    });
  }

  bool get supportsLiveCamera {
    if (!enableHardwarePlugins) return false;
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool get supportsSpeechInput {
    if (!enableHardwarePlugins) return false;
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows;
  }

  Future<bool> ensureCameraPermission() async {
    if (!enableHardwarePlugins || kIsWeb) return true;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    try {
      final status = await Permission.camera.status;
      if (status.isGranted) return true;
      final requested = await Permission.camera.request();
      return requested.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<String?> capturePhotoFromCamera() async {
    if (!enableHardwarePlugins) return null;
    try {
      final picker = _imagePicker ?? ImagePicker();
      final captured = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );
      return captured?.path;
    } catch (_) {
      return null;
    }
  }

  Future<String?> pickImagePath() async {
    if (!enableHardwarePlugins) return null;
    try {
      final picker = _imagePicker ?? ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );
      return picked?.path;
    } catch (_) {
      return null;
    }
  }

  Future<bool> initializeSpeech({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    if (!supportsSpeechInput) return false;
    try {
      final stt = _speechToText ?? SpeechToText();
      return await stt.initialize(
        onStatus: onStatus,
        onError: (err) => onError?.call(err.errorMsg),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
  }) async {
    if (!supportsSpeechInput) return;
    try {
      final stt = _speechToText ?? SpeechToText();
      if (!stt.isAvailable) return;
      await stt.listen(
        listenOptions: SpeechListenOptions(localeId: localeId),
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
    } catch (_) {}
  }

  Future<void> stopListening() async {
    if (!supportsSpeechInput) return;
    try {
      final stt = _speechToText ?? SpeechToText();
      if (stt.isListening) {
        await stt.stop();
      }
    } catch (_) {}
  }

  /// Splits any long segment into natural sentence/clause chunks <= [maxChars]
  /// so Android/iOS TTS engines never drop or truncate long utterances.
  @visibleForTesting
  static List<String> splitIntoNaturalSentences(
    String raw, {
    int maxChars = 190,
  }) {
    final normalized = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) return const [];
    if (normalized.length <= maxChars) return [normalized];

    final sentences = normalized
        .split(RegExp(r'(?<=[.!?।])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final chunks = <String>[];
    for (final sentence in sentences) {
      if (sentence.length <= maxChars) {
        chunks.add(sentence);
        continue;
      }
      // Split oversized sentences along commas/semicolons first, then words.
      final clauses = sentence
          .split(RegExp(r'(?<=[,;:])\s+'))
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty);
      var current = StringBuffer();
      for (final clause in clauses) {
        if (clause.length > maxChars) {
          if (current.isNotEmpty) {
            chunks.add(current.toString().trim());
            current = StringBuffer();
          }
          for (final word in clause.split(' ')) {
            if (current.isNotEmpty &&
                current.length + word.length + 1 > maxChars) {
              chunks.add(current.toString().trim());
              current = StringBuffer();
            }
            if (current.isNotEmpty) current.write(' ');
            current.write(word);
          }
        } else {
          if (current.isNotEmpty &&
              current.length + clause.length + 1 > maxChars) {
            chunks.add(current.toString().trim());
            current = StringBuffer();
          }
          if (current.isNotEmpty) current.write(' ');
          current.write(clause);
        }
      }
      if (current.isNotEmpty) {
        chunks.add(current.toString().trim());
      }
    }
    return chunks.where((c) => c.isNotEmpty).toList();
  }

  /// Configures the cleanest installed local voice & language for [requestedLocale].
  /// Always applies `setLanguage` before `setVoice` (when an installed local
  /// voice matches cleanly) so OEM engines never revert voice or fail offline.
  Future<void> _configureTtsLocaleAndVoice(
    FlutterTts tts,
    String requestedLocale,
  ) async {
    final shortLang = requestedLocale.split('-').first.toLowerCase();
    final candidates = <String>[
      requestedLocale,
      shortLang,
      if (shortLang == 'en') 'en-US',
    ];

    String chosenLocale = requestedLocale;
    for (final candidate in candidates) {
      try {
        final avail = await tts.isLanguageAvailable(candidate);
        if (avail == true || avail == 1) {
          chosenLocale = candidate;
          break;
        }
      } catch (_) {}
    }

    await tts.setLanguage(chosenLocale);

    try {
      final rawVoices = await tts.getVoices;
      if (rawVoices is List) {
        Map<String, String>? exactLocalVoice;
        Map<String, String>? shortLocalVoice;
        for (final item in rawVoices) {
          if (item is Map) {
            final vLocale = (item['locale'] ?? '').toString().toLowerCase();
            final vName = (item['name'] ?? '').toString();
            final features = (item['features'] ?? '').toString().toLowerCase();
            final networkReq = (item['network_required'] ?? '0').toString();
            if (vName.isEmpty ||
                features.contains('notinstalled') ||
                networkReq == '1') {
              continue;
            }
            if (vLocale == chosenLocale.toLowerCase() ||
                vLocale == requestedLocale.toLowerCase()) {
              exactLocalVoice ??= {
                'name': vName,
                'locale': (item['locale'] ?? chosenLocale).toString(),
              };
              break;
            } else if (vLocale.startsWith('$shortLang-') ||
                vLocale == shortLang) {
              shortLocalVoice ??= {
                'name': vName,
                'locale': (item['locale'] ?? chosenLocale).toString(),
              };
            }
          }
        }
        final picked = exactLocalVoice ?? shortLocalVoice;
        if (picked != null) {
          await tts.setVoice(picked);
        } else {
          await tts.clearVoice();
          await tts.setLanguage(chosenLocale);
        }
      }
    } catch (_) {}
  }

  Future<bool> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.34,
    VoidCallback? onComplete,
  }) {
    return speakSegments(
      segments: [text],
      languageCode: languageCode,
      speechRate: speechRate,
      onComplete: onComplete,
    );
  }

  /// Speaks [segments] sequentially from start to end by chunking into short
  /// natural sentences so long multi-section reports play smoothly without
  /// truncation. Supports exact-position [pauseSpeaking] and [resumeSpeaking].
  Future<bool> speakSegments({
    required List<String> segments,
    required String languageCode,
    double speechRate = 0.34,
    void Function(int index, int total)? onSegmentChanged,
    VoidCallback? onComplete,
    int startSegmentIndex = 0,
    int startChunkIndex = 0,
  }) async {
    final cleaned =
        segments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (!enableHardwarePlugins || cleaned.isEmpty) {
      onComplete?.call();
      return false;
    }

    _lastSegments = cleaned;
    _lastLanguageCode = languageCode;
    _lastSpeechRate = speechRate;
    _lastOnSegmentChanged = onSegmentChanged;
    _lastOnComplete = onComplete;

    final session = ++_ttsSessionId;
    try {
      final tts = _getTts();
      await _ensureTtsConfigured(tts);
      if (!(_activeInterruptCompleter?.isCompleted ?? true)) {
        _activeInterruptCompleter?.complete();
      }
      await tts.stop();
      if (session != _ttsSessionId) return false;

      final rate = speechRate.clamp(0.24, 0.54);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      await _configureTtsLocaleAndVoice(tts, languageCode);
      // Android TextToSpeech resets speed when changing voice/language on OEMs.
      await tts.setSpeechRate(rate);

      final safeStartSeg = startSegmentIndex.clamp(0, cleaned.length - 1);
      for (int i = safeStartSeg; i < cleaned.length; i++) {
        if (session != _ttsSessionId) return false;
        _resumeSegmentIdx = i;
        onSegmentChanged?.call(i, cleaned.length);

        final sentenceChunks = splitIntoNaturalSentences(cleaned[i]);
        final firstChunk = (i == safeStartSeg)
            ? startChunkIndex.clamp(0, sentenceChunks.length)
            : 0;

        for (int c = firstChunk; c < sentenceChunks.length; c++) {
          if (session != _ttsSessionId) return false;
          _resumeSegmentIdx = i;
          _resumeChunkIdx = c;

          final chunk = sentenceChunks[c];
          final interrupt = Completer<void>();
          _activeInterruptCompleter = interrupt;
          final timeout = Duration(
            milliseconds: (chunk.length * 160 + 6000).clamp(7000, 32000),
          );

          final result = await Future.any<dynamic>([
            tts.speak(chunk),
            interrupt.future.then((_) => -1),
            Future<dynamic>.delayed(timeout, () => -2),
          ]);

          if (session != _ttsSessionId) return false;
          if (result == -1 || result == -2) {
            await tts.stop();
          }
          _resumeChunkIdx = c + 1;
        }
        _resumeChunkIdx = 0;
      }

      if (session == _ttsSessionId) {
        _resumeSegmentIdx = 0;
        _resumeChunkIdx = 0;
        onComplete?.call();
      }
      return true;
    } catch (_) {
      if (session == _ttsSessionId) {
        _resumeSegmentIdx = 0;
        _resumeChunkIdx = 0;
        onComplete?.call();
      }
      return false;
    }
  }

  Future<bool> resumeSpeaking({
    void Function(int index, int total)? onSegmentChanged,
    VoidCallback? onComplete,
  }) {
    if (_lastSegments.isEmpty) {
      (onComplete ?? _lastOnComplete)?.call();
      return Future.value(false);
    }
    return speakSegments(
      segments: _lastSegments,
      languageCode: _lastLanguageCode,
      speechRate: _lastSpeechRate,
      onSegmentChanged: onSegmentChanged ?? _lastOnSegmentChanged,
      onComplete: onComplete ?? _lastOnComplete,
      startSegmentIndex: _resumeSegmentIdx,
      startChunkIndex: _resumeChunkIdx,
    );
  }

  Future<void> pauseSpeaking() async {
    _ttsSessionId++;
    if (!(_activeInterruptCompleter?.isCompleted ?? true)) {
      _activeInterruptCompleter?.complete();
    }
    if (!enableHardwarePlugins) return;
    try {
      await _getTts().stop();
    } catch (_) {}
  }

  Future<void> stopSpeaking() async {
    _ttsSessionId++;
    _resumeSegmentIdx = 0;
    _resumeChunkIdx = 0;
    if (!(_activeInterruptCompleter?.isCompleted ?? true)) {
      _activeInterruptCompleter?.complete();
    }
    if (!enableHardwarePlugins) return;
    try {
      await _getTts().stop();
    } catch (_) {}
  }
}
