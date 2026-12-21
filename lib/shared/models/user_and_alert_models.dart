import 'dart:convert';
import 'package:equatable/equatable.dart';

import 'analysis_models.dart';
import 'product_models.dart';

class DemoUser extends Equatable {
  const DemoUser({
    required this.id,
    required this.name,
    required this.email,
    required this.isGuest,
    this.phone = '',
  });

  final String id;
  final String name;
  final String email;
  final bool isGuest;
  final String phone;

  static const guest = DemoUser(
    id: 'guest_demo',
    name: 'Guest Explorer',
    email: 'guest@jeevancheck.demo',
    isGuest: true,
  );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'isGuest': isGuest,
        'phone': phone,
      };

  factory DemoUser.fromJson(Map<String, dynamic> json) => DemoUser(
        id: json['id'] as String? ?? 'demo_user',
        name: json['name'] as String? ?? 'Aarav Sharma',
        email: json['email'] as String? ?? 'demo@jeevancheck.demo',
        isGuest: json['isGuest'] as bool? ?? false,
        phone: json['phone'] as String? ?? '',
      );

  String encode() => jsonEncode(toJson());

  static DemoUser? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return DemoUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, name, email, isGuest, phone];
}

class ScanHistoryEntry extends Equatable {
  const ScanHistoryEntry({
    required this.id,
    required this.productId,
    required this.productName,
    required this.brand,
    required this.category,
    required this.generalLevel,
    required this.hasPersonalizedAlert,
    required this.scannedAt,
    this.scanMethod = 'Barcode',
  });

  final String id;
  final String productId;
  final String productName;
  final String brand;
  final ProductCategory category;
  final SafetyLevel generalLevel;
  final bool hasPersonalizedAlert;
  final DateTime scannedAt;
  final String scanMethod;

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'brand': brand,
        'category': category.name,
        'generalLevel': generalLevel.name,
        'hasPersonalizedAlert': hasPersonalizedAlert,
        'scannedAt': scannedAt.toIso8601String(),
        'scanMethod': scanMethod,
      };

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScanHistoryEntry(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      category: ProductCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => ProductCategory.food,
      ),
      generalLevel: SafetyLevel.values.firstWhere(
        (l) => l.name == json['generalLevel'],
        orElse: () => SafetyLevel.caution,
      ),
      hasPersonalizedAlert: json['hasPersonalizedAlert'] as bool? ?? false,
      scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime(2026, 11, 20),
      scanMethod: json['scanMethod'] as String? ?? 'Barcode',
    );
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        productName,
        brand,
        category,
        generalLevel,
        hasPersonalizedAlert,
        scannedAt,
        scanMethod,
      ];
}

enum SafetyAlertType {
  verifiedRecall('Verified Recall (Demo)'),
  officialWarning('Official Safety Notice (Demo)'),
  savedProductUpdate('Saved Product Update'),
  generalAwareness('Consumer Awareness'),
  appNotification('App Notice');

  const SafetyAlertType(this.label);

  final String label;
}

class SafetyAlertItem extends Equatable {
  const SafetyAlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.source,
    required this.publishedAt,
    required this.isOfficialNotice,
    this.affectedProductId,
    this.affectedBatch,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String description;
  final SafetyAlertType type;
  final String source;
  final DateTime publishedAt;
  final bool isOfficialNotice;
  final String? affectedProductId;
  final String? affectedBatch;
  final bool isRead;

  SafetyAlertItem copyWith({bool? isRead}) => SafetyAlertItem(
        id: id,
        title: title,
        description: description,
        type: type,
        source: source,
        publishedAt: publishedAt,
        isOfficialNotice: isOfficialNotice,
        affectedProductId: affectedProductId,
        affectedBatch: affectedBatch,
        isRead: isRead ?? this.isRead,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        type,
        source,
        publishedAt,
        isOfficialNotice,
        affectedProductId,
        affectedBatch,
        isRead,
      ];
}

class ComplaintDraft extends Equatable {
  const ComplaintDraft({
    required this.id,
    required this.productName,
    required this.brand,
    required this.issueCategory,
    required this.description,
    required this.purchaseDetails,
    required this.incidentDate,
    required this.createdAt,
    this.evidenceNotes = const [],
    this.generatedLetter = '',
  });

  final String id;
  final String productName;
  final String brand;
  final String issueCategory;
  final String description;
  final String purchaseDetails;
  final DateTime incidentDate;
  final DateTime createdAt;
  final List<String> evidenceNotes;
  final String generatedLetter;

  ComplaintDraft copyWith({
    String? productName,
    String? brand,
    String? issueCategory,
    String? description,
    String? purchaseDetails,
    DateTime? incidentDate,
    List<String>? evidenceNotes,
    String? generatedLetter,
  }) {
    return ComplaintDraft(
      id: id,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      issueCategory: issueCategory ?? this.issueCategory,
      description: description ?? this.description,
      purchaseDetails: purchaseDetails ?? this.purchaseDetails,
      incidentDate: incidentDate ?? this.incidentDate,
      createdAt: createdAt,
      evidenceNotes: evidenceNotes ?? this.evidenceNotes,
      generatedLetter: generatedLetter ?? this.generatedLetter,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productName': productName,
        'brand': brand,
        'issueCategory': issueCategory,
        'description': description,
        'purchaseDetails': purchaseDetails,
        'incidentDate': incidentDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'evidenceNotes': evidenceNotes,
        'generatedLetter': generatedLetter,
      };

  factory ComplaintDraft.fromJson(Map<String, dynamic> json) => ComplaintDraft(
        id: json['id'] as String? ?? '',
        productName: json['productName'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        issueCategory: json['issueCategory'] as String? ?? 'Misleading Claim',
        description: json['description'] as String? ?? '',
        purchaseDetails: json['purchaseDetails'] as String? ?? '',
        incidentDate: DateTime.tryParse(json['incidentDate'] as String? ?? '') ??
            DateTime(2026, 11, 20),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime(2026, 11, 20),
        evidenceNotes: (json['evidenceNotes'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        generatedLetter: json['generatedLetter'] as String? ?? '',
      );

  @override
  List<Object?> get props => [
        id,
        productName,
        brand,
        issueCategory,
        description,
        purchaseDetails,
        incidentDate,
        createdAt,
        evidenceNotes,
        generatedLetter,
      ];
}
