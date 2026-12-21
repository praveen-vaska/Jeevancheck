import '../shared/models/user_and_alert_models.dart';

abstract final class MockComplaints {
  static final List<ComplaintDraft> sampleDrafts = [
    ComplaintDraft(
      id: 'draft_sample_01',
      productName: 'SunOrchard Mixed Fruit Nectar',
      brand: 'OrchardSip (Demo)',
      issueCategory: 'Misleading Front-of-Pack Claim',
      description:
          'Front packaging highlights "100% Natural Goodness", while back-of-pack ingredients state 18% concentrate with added cane sugar and preservative E211.',
      purchaseDetails: 'Local Mart, Receipt #DEMO-4812, ₹85',
      incidentDate: DateTime(2026, 11, 19),
      createdAt: DateTime(2026, 11, 20),
      evidenceNotes: const ['Front pack photo', 'Ingredients panel photo', 'Purchase receipt'],
      generatedLetter: '''
[EDUCATIONAL CONSUMER GRIEVANCE DRAFT — NOT AN OFFICIAL SUBMISSION]

Subject: Request for Clarification / Grievance Regarding Labeling of SunOrchard Mixed Fruit Nectar

To Customer Care / Consumer Grievance Desk,
OrchardSip (Demo)

I am writing to share a consumer concern regarding the product "SunOrchard Mixed Fruit Nectar" purchased on 19 Nov 2026 (Receipt #DEMO-4812).

Issue Observed:
The front label states "100% Natural Goodness", whereas the back-of-pack declaration lists 18% fruit concentrate, added cane sugar, and Sodium Benzoate (E211).

Requested Resolution:
1. Clear clarification on front-of-pack marketing representation.
2. Refund or replacement per store return policy if applicable.

Prepared for educational reference using JeevanCheck NyayaGuide.
''',
    ),
  ];

  static const List<String> nyayaTopics = [
    'Misleading product claims',
    'Expired products',
    'Defective products',
    'Incorrect labeling',
    'Suspected unsafe products',
    'Consumer complaints',
    'Food safety concerns',
  ];
}
