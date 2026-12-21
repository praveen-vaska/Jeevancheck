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

  FlutterTts _getTts() {
    return _cachedTts ??= (_flutterTts ?? FlutterTts());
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
        imageQuality: 90,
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
        imageQuality: 90,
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

  /// Resolves the cleanest available language code + voice on the device TTS
  /// engine (falling back from `te-IN` -> `te`, `hi-IN` -> `hi`, etc.).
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

    try {
      final rawVoices = await tts.getVoices;
      if (rawVoices is List) {
        Map<String, String>? matchedVoice;
        for (final item in rawVoices) {
          if (item is Map) {
            final vLocale = (item['locale'] ?? '').toString().toLowerCase();
            final vName = (item['name'] ?? '').toString();
            if (vLocale == requestedLocale.toLowerCase() ||
                vLocale.startsWith('$shortLang-') ||
                vLocale == shortLang) {
              matchedVoice = {
                'name': vName,
                'locale': (item['locale'] ?? chosenLocale).toString(),
              };
              if (vLocale == requestedLocale.toLowerCase()) {
                break;
              }
            }
          }
        }
        if (matchedVoice != null && matchedVoice['name']!.isNotEmpty) {
          await tts.setVoice(matchedVoice);
        }
      }
    } catch (_) {}

    await tts.setLanguage(chosenLocale);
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

  /// Speaks [segments] sequentially from start to end without hitting Android
  /// TTS single-utterance buffer truncation. Cancels cleanly on stop/pause.
  Future<bool> speakSegments({
    required List<String> segments,
    required String languageCode,
    double speechRate = 0.34,
    void Function(int index, int total)? onSegmentChanged,
    VoidCallback? onComplete,
  }) async {
    final cleaned =
        segments.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (!enableHardwarePlugins || cleaned.isEmpty) {
      onComplete?.call();
      return false;
    }

    final session = ++_ttsSessionId;
    try {
      final tts = _getTts();
      if (!_ttsInitialized) {
        await tts.awaitSpeakCompletion(true);
        _ttsInitialized = true;
      }
      await tts.stop();
      if (session != _ttsSessionId) return false;

      final rate = speechRate.clamp(0.22, 0.50);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      await _configureTtsLocaleAndVoice(tts, languageCode);
      // Android TextToSpeech resets speed when changing voice/language on OEMs.
      await tts.setSpeechRate(rate);

      for (int i = 0; i < cleaned.length; i++) {
        if (session != _ttsSessionId) return false;
        onSegmentChanged?.call(i, cleaned.length);
        final result = await tts.speak(cleaned[i]);
        if (session != _ttsSessionId) return false;
        if (result != 1 && i == 0) {
          onComplete?.call();
          return false;
        }
      }

      if (session == _ttsSessionId) {
        onComplete?.call();
      }
      return true;
    } catch (_) {
      if (session == _ttsSessionId) {
        onComplete?.call();
      }
      return false;
    }
  }

  Future<void> pauseSpeaking() async {
    _ttsSessionId++;
    if (!enableHardwarePlugins) return;
    try {
      await _getTts().pause();
    } catch (_) {
      try {
        await _getTts().stop();
      } catch (_) {}
    }
  }

  Future<void> stopSpeaking() async {
    _ttsSessionId++;
    if (!enableHardwarePlugins) return;
    try {
      await _getTts().stop();
    } catch (_) {}
  }
}
