import '../../../shared/models/user_and_alert_models.dart';

enum HistoryDateFilter {
  all('All time'),
  today('Last 24h'),
  week('Last 7 days'),
  month('Last 30 days');

  const HistoryDateFilter(this.label);

  final String label;
}

abstract class HistoryRepository {
  Future<List<ScanHistoryEntry>> loadHistory();
  Future<List<ScanHistoryEntry>> addEntry(ScanHistoryEntry entry);
  Future<List<ScanHistoryEntry>> removeEntry(String id);
  Future<List<ScanHistoryEntry>> clearAll();
}
