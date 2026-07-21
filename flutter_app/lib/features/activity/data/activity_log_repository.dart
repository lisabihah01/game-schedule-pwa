import 'package:cloud_firestore/cloud_firestore.dart';
import 'activity_log_model.dart';

class ActivityLogRepository {
  ActivityLogRepository._();
  static final ActivityLogRepository instance = ActivityLogRepository._();

  final _col = FirebaseFirestore.instance.collection('activityLogs');

  Stream<List<ActivityLogModel>> watchAll() {
    return _col
        .orderBy('datetime', descending: true)
        .limit(100)
        .snapshots()
        .map((s) => s.docs.map(ActivityLogModel.fromFirestore).toList());
  }

  Stream<List<ActivityLogModel>> watchBySchedule(String scheduleId) {
    return _col
        .where('scheduleId', isEqualTo: scheduleId)
        .orderBy('datetime', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ActivityLogModel.fromFirestore).toList());
  }

  Future<void> log({
    required String username,
    required String action,
    required String description,
    String? scheduleId,
    String? gameName,
  }) async {
    final ref = _col.doc();
    await ref.set(ActivityLogModel(
      id: ref.id,
      username: username,
      action: action,
      description: description,
      datetime: DateTime.now(),
      scheduleId: scheduleId,
      gameName: gameName,
    ).toFirestore());
  }
}
