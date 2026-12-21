import '../../../shared/models/user_and_alert_models.dart';

abstract class NotificationRepository {
  Future<List<SafetyAlertItem>> loadAlerts();
  Future<List<SafetyAlertItem>> markRead(String alertId);
  Future<List<SafetyAlertItem>> markAllRead();
}
