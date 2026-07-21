import 'package:cloud_firestore/cloud_firestore.dart';
import 'change_request_model.dart';

class ChangeRequestRepository {
  ChangeRequestRepository._();
  static final ChangeRequestRepository instance =
      ChangeRequestRepository._();

  final _col =
      FirebaseFirestore.instance.collection('changeRequests');

  // ─── Watch all pending requests ─────────────────────────────────
  Stream<List<ChangeRequestModel>> watchPending() {
    return _col
        .where('status', isEqualTo: 'pending')
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ChangeRequestModel.fromFirestore).toList());
  }

  // ─── Watch requests for a specific schedule ─────────────────────
  Stream<List<ChangeRequestModel>> watchBySchedule(String scheduleId) {
    return _col
        .where('scheduleId', isEqualTo: scheduleId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ChangeRequestModel.fromFirestore).toList());
  }

  // ─── Watch all (for history) ────────────────────────────────────
  Stream<List<ChangeRequestModel>> watchAll() {
    return _col
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ChangeRequestModel.fromFirestore).toList());
  }

  // ─── Create change request ──────────────────────────────────────
  Future<String> create(ChangeRequestModel req) async {
    final ref = _col.doc();
    await ref.set(req.toFirestore());
    return ref.id;
  }

  // ─── Accept request ─────────────────────────────────────────────
  Future<void> accept(String id, String reviewedBy) async {
    await _col.doc(id).update({
      'status': 'accepted',
      'reviewedBy': reviewedBy,
      'reviewedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // ─── Reject request ─────────────────────────────────────────────
  Future<void> reject(String id, String reviewedBy) async {
    await _col.doc(id).update({
      'status': 'rejected',
      'reviewedBy': reviewedBy,
      'reviewedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // ─── Count pending ──────────────────────────────────────────────
  Stream<int> watchPendingCount() {
    return _col
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) => s.docs.length);
  }
}
