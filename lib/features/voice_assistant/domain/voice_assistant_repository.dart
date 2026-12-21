import 'package:equatable/equatable.dart';

enum VoiceLanguage {
  english('English', 'en-IN', 'EN', true),
  telugu('తెలుగు (Telugu)', 'te-IN', 'TE', true),
  hindi('हिन्दी (Hindi)', 'hi-IN', 'HI', true),
  tamil('தமிழ் (Tamil)', 'ta-IN', 'TA', false),
  kannada('ಕನ್ನಡ (Kannada)', 'kn-IN', 'KN', false);

  const VoiceLanguage(
    this.displayName,
    this.localeCode,
    this.shortCode,
    this.isEnabledInDemo,
  );

  final String displayName;
  final String localeCode;
  final String shortCode;
  final bool isEnabledInDemo;
}

class VoiceTurn extends Equatable {
  const VoiceTurn({
    required this.id,
    required this.query,
    required this.response,
    required this.language,
    required this.timestamp,
  });

  final String id;
  final String query;
  final String response;
  final VoiceLanguage language;
  final DateTime timestamp;

  @override
  List<Object?> get props => [id, query, response, language, timestamp];
}

abstract class VoiceAssistantRepository {
  Future<VoiceTurn> processQuery({
    required String query,
    required VoiceLanguage language,
  });
}
