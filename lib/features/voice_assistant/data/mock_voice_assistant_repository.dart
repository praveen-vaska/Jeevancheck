import '../domain/voice_assistant_repository.dart';

class MockVoiceAssistantRepository implements VoiceAssistantRepository {
  @override
  Future<VoiceTurn> processQuery({
    required String query,
    required VoiceLanguage language,
  }) async {
    final q = query.trim().toLowerCase();
    final String reply;

    switch (language) {
      case VoiceLanguage.telugu:
        if (q.contains('sugar') || q.contains('చక్కెర') || q.contains('diabetes')) {
          reply =
              'ఈ డెమో ఉదాహరణలో 10g కంటే ఎక్కువ చక్కెర ఉన్న ఉత్పత్తులు డయాబెటిస్ ప్రొఫైల్ కోసం హెచ్చరికగా చూపబడతాయి. దయచేసి వైద్య సలహా తీసుకోండి.';
        } else if (q.contains('expir') || q.contains('గడువు')) {
          reply =
              'గడువు తేదీ తనిఖీ చేయడానికి ఎక్స్‌పైరీ చెకర్‌లో ప్యాక్ ఫొటో అప్‌లోడ్ చేయండి లేదా తేదీని నమోదు చేయండి.';
        } else {
          reply =
              'జీవన్‌చెక్ వాయిస్ సహాయకం సిద్ధంగా ఉంది. ఉత్పత్తి లేబుల్, అలర్జీలు లేదా వినియోగదారు హక్కుల గురించి అడగండి.';
        }
      case VoiceLanguage.hindi:
        if (q.contains('sugar') || q.contains('चीनी') || q.contains('diabetes')) {
          reply =
              'इस डेमो नियम में 10 ग्राम से अधिक चीनी वाले उत्पादों पर डायबिटीज प्रोफ़ाइल के लिए चेतावनी दिखाई जाती है। कृपया डॉक्टर से परामर्श लें।';
        } else if (q.contains('expir') || q.contains('तारीख')) {
          reply =
              'उत्पाद की समाप्ति तिथि जांचने के लिए एक्सपायरी चेकर में पैकेट की फोटो या तारीख दर्ज करें।';
        } else {
          reply =
              'जीवनचेक वॉइस असिस्टेंट तैयार है। आप सामग्री, एलर्जी, या उपभोक्ता अधिकारों के बारे में पूछ सकते हैं।';
        }
      case VoiceLanguage.tamil:
      case VoiceLanguage.kannada:
        reply =
            '${language.displayName} voice support is prepared in the language architecture for upcoming releases. Here is your guidance in English: Check sugar, sodium, allergens, and expiry clearly on the Analysis screen.';
      case VoiceLanguage.english:
        if (q.contains('sugar') || q.contains('diabet')) {
          reply =
              'Under JeevanCheck demo thresholds, items with over 10g sugar per serving trigger a diabetes-aware note, while 25g+ or 35g+ per 100g trigger general sugar cautions. Confirm dietary targets with your doctor.';
        } else if (q.contains('sodium') || q.contains('salt') || q.contains('bp')) {
          reply =
              'Instant noodles and salted snacks often carry over 500mg sodium per serving. If your Blood Pressure awareness toggle is enabled, JeevanCheck highlights those products immediately.';
        } else if (q.contains('expir') || q.contains('batch')) {
          reply =
              'Open the Expiry Checker tool to verify manufacturing and expiry dates manually or via simulated packaging OCR.';
        } else if (q.contains('right') || q.contains('complaint') || q.contains('nyaya')) {
          reply =
              'NyayaGuide helps you understand misleading claims, expired goods, and prepare an educational complaint letter draft with purchase evidence.';
        } else {
          reply =
              'You can scan a barcode, review ingredient explanations in plain language, or check personalized allergy matches from your Health Profile.';
        }
    }

    return VoiceTurn(
      id: 'voice_${DateTime.now().microsecondsSinceEpoch}',
      query: query.trim(),
      response: reply,
      language: language,
      timestamp: DateTime.now(),
    );
  }
}
