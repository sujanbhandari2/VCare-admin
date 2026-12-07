import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Extra due-date fields the tasks API requires alongside `dueDate`.
///
/// Mirrors the web `getTaskDueDateDetails`: `dueDateTimestamp` is the start of
/// the due calendar day in the device's local zone (serialized as UTC) and
/// `dueDateTimeZone` is the IANA zone name (e.g. `Asia/Kathmandu`).
class TaskDueDateDetails {
  const TaskDueDateDetails({
    required this.dueDateTimestamp,
    required this.dueDateTimeZone,
  });

  final String dueDateTimestamp;
  final String dueDateTimeZone;

  static String? _cachedTimeZone;

  /// Device IANA time zone, cached after the first lookup.
  static Future<String> resolveTimeZone() async {
    final cached = _cachedTimeZone;
    if (cached != null) return cached;

    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final identifier = info.identifier.trim();
      if (identifier.isNotEmpty) {
        return _cachedTimeZone = identifier;
      }
    } catch (error) {
      debugPrint('Unable to resolve local time zone: $error');
    }
    return 'UTC';
  }

  /// Builds the details for a due date picked in local time.
  static Future<TaskDueDateDetails> fromLocal(DateTime due) async {
    final local = due.toLocal();
    final startOfDay = DateTime(local.year, local.month, local.day);
    return TaskDueDateDetails(
      dueDateTimestamp: startOfDay.toUtc().toIso8601String(),
      dueDateTimeZone: await resolveTimeZone(),
    );
  }
}
