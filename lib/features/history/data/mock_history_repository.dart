import 'dart:convert';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/product_models.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/history_repository.dart';

class MockHistoryRepository implements HistoryRepository {
  MockHistoryRepository(this._storage);

  final LocalStorageService _storage;

  static List<ScanHistoryEntry> get _seedEntries {
    final now = DateTime.now();
    return [
      ScanHistoryEntry(
        id: 'hist_1',
        productId: 'prod_juice_04',
        productName: 'SunOrchard Mixed Fruit Nectar',
        brand: 'OrchardSip (Demo)',
        category: ProductCategory.food,
        generalLevel: SafetyLevel.caution,
        hasPersonalizedAlert: true,
        scannedAt: now.subtract(const Duration(hours: 3)),
        scanMethod: 'Barcode',
      ),
      ScanHistoryEntry(
        id: 'hist_2',
        productId: 'prod_noodle_03',
        productName: 'QuickBite Masala Instant Noodles',
        brand: 'NoodleCraft (Demo)',
        category: ProductCategory.food,
        generalLevel: SafetyLevel.highConcern,
        hasPersonalizedAlert: false,
        scannedAt: now.subtract(const Duration(days: 1, hours: 2)),
        scanMethod: 'Label OCR',
      ),
      ScanHistoryEntry(
        id: 'hist_3',
        productId: 'prod_ors_08',
        productName: 'HydraPlus Oral Rehydration Drink',
        brand: 'CareHydrate (Demo)',
        category: ProductCategory.beverages,
        generalLevel: SafetyLevel.safe,
        hasPersonalizedAlert: true,
        scannedAt: now.subtract(const Duration(days: 3)),
        scanMethod: 'Barcode',
      ),
      ScanHistoryEntry(
        id: 'hist_4',
        productId: 'prod_moist_17',
        productName: 'HydroSilk Daily Barrier Moisturizer',
        brand: 'PureSkin (Demo)',
        category: ProductCategory.cosmetics,
        generalLevel: SafetyLevel.safe,
        hasPersonalizedAlert: false,
        scannedAt: now.subtract(const Duration(days: 6)),
        scanMethod: 'Barcode',
      ),
    ];
  }

  @override
  Future<List<ScanHistoryEntry>> loadHistory() async {
    final raw = await _storage.getString(AppConstants.keyHistoryJson);
    if (raw == null) {
      final seeded = _seedEntries;
      await _save(seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ScanHistoryEntry.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ScanHistoryEntry>> addEntry(ScanHistoryEntry entry) async {
    final list = List<ScanHistoryEntry>.from(await loadHistory());
    list.removeWhere((e) => e.productId == entry.productId);
    list.insert(0, entry);
    await _save(list);
    return list;
  }

  @override
  Future<List<ScanHistoryEntry>> removeEntry(String id) async {
    final list = (await loadHistory()).where((e) => e.id != id).toList();
    await _save(list);
    return list;
  }

  @override
  Future<List<ScanHistoryEntry>> clearAll() async {
    await _save([]);
    return [];
  }

  Future<void> _save(List<ScanHistoryEntry> entries) async {
    await _storage.setString(
      AppConstants.keyHistoryJson,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }
}
