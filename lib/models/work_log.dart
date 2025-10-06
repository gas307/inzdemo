import 'package:cloud_firestore/cloud_firestore.dart';

class WorkLog {
  final String id;
  final DateTime start;
  final DateTime end;
  final int minutes;
  final String workType;
  final String? note;

  const WorkLog({
    required this.id,
    required this.start,
    required this.end,
    required this.minutes,
    required this.workType,
    this.note,
  });

  factory WorkLog.fromMap(String id, Map<String, dynamic> m) {
    return WorkLog(
      id: id,
      start: (m['start'] as Timestamp).toDate(),
      end: (m['end'] as Timestamp).toDate(),
      minutes: (m['minutes'] ?? 0) as int,
      workType: (m['workType'] ?? 'general') as String,
      note: m['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'start': Timestamp.fromDate(start),
    'end': Timestamp.fromDate(end),
    'minutes': minutes,
    'workType': workType,
    'note': note,
  };
}
