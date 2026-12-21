import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../mock_data/mock_alerts.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/notification_repository.dart';

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<SafetyAlertItem>> loadAlerts() async {
    final readIds =
        (await _storage.getStringList(AppConstants.keyReadAlertIds))?.toSet() ??
            <String>{};
    return MockAlerts.all
        .map((a) => a.copyWith(isRead: readIds.contains(a.id)))
        .toList();
  }

  @override
  Future<List<SafetyAlertItem>> markRead(String alertId) async {
    final readIds =
        (await _storage.getStringList(AppConstants.keyReadAlertIds))?.toSet() ??
            <String>{};
    readIds.add(alertId);
    await _storage.setStringList(AppConstants.keyReadAlertIds, readIds.toList());
    return loadAlerts();
  }

  @override
  Future<List<SafetyAlertItem>> markAllRead() async {
    final allIds = MockAlerts.all.map((e) => e.id).toList();
    await _storage.setStringList(AppConstants.keyReadAlertIds, allIds);
    return loadAlerts();
  }
}
