import 'dart:convert';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../mock_data/mock_complaints.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/nyayaguide_repository.dart';

class MockNyayaGuideRepository implements NyayaGuideRepository {
  MockNyayaGuideRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<NyayaChatMessage> generateReply(
    String prompt, {
    String? attachment,
  }) async {
    final q = prompt.toLowerCase();
    final now = DateTime.now();
    final attachmentNote = attachment != null && attachment.isNotEmpty
        ? 'I noted your attached item ("$attachment"). '
        : '';

    String reply;
    List<String> suggestions;

    if (q.contains('expir')) {
      reply =
          '${attachmentNote}Selling past-expiry food, cosmetics, or medicines is an unfair consumer practice. Keep the item sealed if possible, photograph the batch/expiry stamp clearly alongside your bill, request a refund or replacement from the seller first, and keep written proof of their response.';
      suggestions = const [
        'Draft an expired product complaint',
        'What evidence should I photograph?',
      ];
    } else if (q.contains('mislead') || q.contains('claim') || q.contains('natural')) {
      reply =
          '${attachmentNote}When front-of-pack claims (like "100% Natural" or "Zero Sugar") clash with the back-of-pack ingredient list, consumers have the right to accurate product information. Save photos of both the front claim and ingredient table so you can seek clarification or file a misleading-advertisement grievance.';
      suggestions = const [
        'Start a misleading claim draft',
        'Where can consumers report food label issues?',
      ];
    } else if (q.contains('defect') || q.contains('damage') || q.contains('seal')) {
      reply =
          '${attachmentNote}For defective goods or broken tamper seals, avoid consuming the product. Record your purchase invoice, batch number, and an unboxing/seal photo immediately. Under general consumer protection rules, you can seek replacement, repair, or refund from the retailer or brand grievance officer.';
      suggestions = const [
        'Draft defective product notice',
        'How to escalate if store refuses refund?',
      ];
    } else if (q.contains('food safety') || q.contains('fssai') || q.contains('unsafe')) {
      reply =
          '${attachmentNote}For suspected unsafe food or missing mandatory label declarations (such as missing FSSAI license, allergen declaration, or date marking), preserve the packet, note the store location, and prepare a factual complaint. JeevanCheck provides educational guidance — official submissions must be sent by you on official portals such as the National Consumer Helpline or food safety portals.';
      suggestions = const [
        'Open Complaint Drafting Assistant',
        'What details are required for food complaints?',
      ];
    } else if (q.contains('label') || q.contains('allergen') || q.contains('incorrect')) {
      reply =
          '${attachmentNote}Incorrect or illegible ingredient and allergen labels can put sensitive consumers at risk. Document the unclear text in good lighting, check whether a valid batch code is printed, and ask the manufacturer customer desk for batch verification.';
      suggestions = const [
        'Draft incorrect labeling grievance',
        'Scan or upload label again',
      ];
    } else {
      reply =
          '${attachmentNote}Here are practical next steps for consumer issues:\n1. Preserve the product packaging, batch code, and purchase receipt.\n2. Contact the retailer or brand grievance desk with clear photos.\n3. If unresolved, use official consumer helpline or e-filing channels.\n\nNote: This is educational guidance, not formal legal advice.';
      suggestions = const [
        'Draft a formal complaint letter',
        'Explain my rights for expired goods',
      ];
    }

    return NyayaChatMessage(
      id: 'nyaya_${now.microsecondsSinceEpoch}',
      text: reply,
      isUser: false,
      timestamp: now,
      actionSuggestions: suggestions,
    );
  }

  @override
  Future<List<ComplaintDraft>> loadSavedDrafts() async {
    final raw = await _storage.getString(AppConstants.keyComplaintsJson);
    if (raw == null) {
      final seeded = MockComplaints.sampleDrafts;
      await _saveList(seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ComplaintDraft.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<ComplaintDraft> saveDraft(ComplaintDraft draft) async {
    final built = draft.copyWith(
      generatedLetter: draft.generatedLetter.trim().isEmpty
          ? buildComplaintDocument(draft)
          : draft.generatedLetter,
    );
    final list = List<ComplaintDraft>.from(await loadSavedDrafts());
    final idx = list.indexWhere((d) => d.id == built.id);
    if (idx >= 0) {
      list[idx] = built;
    } else {
      list.insert(0, built);
    }
    await _saveList(list);
    return built;
  }

  @override
  Future<List<ComplaintDraft>> deleteDraft(String id) async {
    final list = (await loadSavedDrafts()).where((d) => d.id != id).toList();
    await _saveList(list);
    return list;
  }

  @override
  String buildComplaintDocument(ComplaintDraft draft) {
    final evidenceLine = draft.evidenceNotes.isEmpty
        ? 'Product packaging photos and purchase bill (if available)'
        : draft.evidenceNotes.join(', ');
    return '''
[EDUCATIONAL CONSUMER GRIEVANCE DRAFT — NOT AN OFFICIAL SUBMISSION]

Subject: Consumer Grievance Regarding ${draft.productName} (${draft.issueCategory})

To Customer Care / Grievance Redressal Desk,
${draft.brand.isEmpty ? 'Manufacturer / Seller' : draft.brand}

Dear Team,

I am writing to formally record a consumer issue regarding the product "${draft.productName}" (${draft.issueCategory}), observed on ${AppFormatters.formatShortDate(draft.incidentDate)}.

Purchase Details:
${draft.purchaseDetails.isEmpty ? 'Not specified' : draft.purchaseDetails}

Issue Summary:
${draft.description}

Supporting Evidence Attached / Available:
$evidenceLine

Requested Action:
1. Written clarification / quality verification on the concerned batch.
2. Appropriate replacement, refund, or corrective labeling response.

Disclaimer: Generated via JeevanCheck NyayaGuide as an educational draft. This document has NOT been officially filed with any authority.
''';
  }

  Future<void> _saveList(List<ComplaintDraft> list) async {
    await _storage.setString(
      AppConstants.keyComplaintsJson,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
