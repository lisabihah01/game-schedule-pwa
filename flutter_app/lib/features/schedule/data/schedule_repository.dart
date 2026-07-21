import 'package:cloud_firestore/cloud_firestore.dart';
import 'schedule_model.dart';

class ScheduleRepository {
  ScheduleRepository._();
  static final ScheduleRepository instance = ScheduleRepository._();

  final _col = FirebaseFirestore.instance.collection('schedules');

  // ─── Stream all schedules (real-time) ──────────────────────────
  Stream<List<ScheduleModel>> watchAll() {
    return _col
        .orderBy('date')
        .orderBy('startTime')
        .snapshots()
        .map((snap) => snap.docs.map(ScheduleModel.fromFirestore).toList());
  }

  // ─── Single schedule stream ─────────────────────────────────────
  Stream<ScheduleModel?> watchById(String id) {
    return _col.doc(id).snapshots().map(
          (doc) => doc.exists ? ScheduleModel.fromFirestore(doc) : null,
        );
  }

  // ─── Get by ID (one-shot) ───────────────────────────────────────
  Future<ScheduleModel?> getById(String id) async {
    final doc = await _col.doc(id).get();
    return doc.exists ? ScheduleModel.fromFirestore(doc) : null;
  }

  // ─── Schedules for a specific day ──────────────────────────────
  Stream<List<ScheduleModel>> watchByDay(String day) {
    return _col
        .where('day', isEqualTo: day)
        .orderBy('startTime')
        .snapshots()
        .map((snap) => snap.docs.map(ScheduleModel.fromFirestore).toList());
  }

  // ─── Upcoming schedules (date >= today) ────────────────────────
  Stream<List<ScheduleModel>> watchUpcoming() {
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return _col
        .where('date', isGreaterThanOrEqualTo: todayStr)
        .orderBy('date')
        .orderBy('startTime')
        .limit(10)
        .snapshots()
        .map((snap) => snap.docs.map(ScheduleModel.fromFirestore).toList());
  }

  // ─── Create ────────────────────────────────────────────────────
  Future<String> create(ScheduleModel schedule) async {
    final ref = _col.doc();
    final model = schedule.copyWith(id: ref.id);
    await ref.set(model.toFirestore());
    return ref.id;
  }

  // ─── Update (Owner direct edit) ────────────────────────────────
  Future<void> update(ScheduleModel schedule) async {
    await _col.doc(schedule.id).update(schedule.toFirestore());
  }

  // ─── Apply accepted change request ─────────────────────────────
  Future<void> applyChanges(
    String scheduleId,
    Map<String, dynamic> changes,
  ) async {
    await _col.doc(scheduleId).update(changes);
  }

  // ─── Delete ────────────────────────────────────────────────────
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
