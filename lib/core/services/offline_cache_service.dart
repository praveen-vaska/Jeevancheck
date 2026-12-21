import 'dart:convert';

import '../constants/app_constants.dart';
import 'local_storage_service.dart';

/// Structured offline cache for scanned products, analysis results, and
/// pending synchronization drafts when the device has no connectivity.
class OfflineCacheService {
  OfflineCacheService(this._storage);

  final LocalStorageService _storage;

  Future<void> cacheAnalysisJson(
    String productId,
    Map<String, dynamic> payload,
  ) async {
    final map = await _readMap(AppConstants.keyCachedAnalysesJson);
    map[productId] = payload;
    await _storage.setString(
      AppConstants.keyCachedAnalysesJson,
      jsonEncode(map),
    );
  }

  Future<Map<String, dynamic>?> getCachedAnalysisJson(String productId) async {
    final map = await _readMap(AppConstants.keyCachedAnalysesJson);
    final raw = map[productId];
    return raw is Map<String, dynamic> ? raw : null;
  }

  Future<void> enqueuePendingRequest({
    required String type,
    required Map<String, dynamic> payload,
  }) async {
    final queue = await getPendingRequests();
    queue.add({
      'id': 'pending_${DateTime.now().millisecondsSinceEpoch}',
      'type': type,
      'payload': payload,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await _storage.setString(
      AppConstants.keyPendingSyncQueueJson,
      jsonEncode(queue),
    );
  }

  Future<List<Map<String, dynamic>>> getPendingRequests() async {
    final raw = await _storage.getString(AppConstants.keyPendingSyncQueueJson);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearPendingRequest(String id) async {
    final queue = await getPendingRequests();
    queue.removeWhere((item) => item['id'] == id);
    await _storage.setString(
      AppConstants.keyPendingSyncQueueJson,
      jsonEncode(queue),
    );
  }

  Future<Map<String, dynamic>> _readMap(String key) async {
    final raw = await _storage.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? Map<String, dynamic>.from(decoded)
          : {};
    } catch (_) {
      return {};
    }
  }
}
