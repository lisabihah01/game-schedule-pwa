import 'package:cloud_firestore/cloud_firestore.dart';

class ChangeRequestModel {
  final String id;
  final String scheduleId;
  final String requestedBy;
  final DateTime requestedAt;
  final String? oldDay;
  final String? newDay;
  final String? oldDate;
  final String? newDate;
  final String? oldStartTime;
  final String? newStartTime;
  final String? oldEndTime;
  final String? newEndTime;
  final String? oldNotes;
  final String? newNotes;
  final String? reason;
  final String status; // pending | accepted | rejected
  final String? reviewedBy;
  final DateTime? reviewedAt;

  const ChangeRequestModel({
    required this.id,
    required this.scheduleId,
    required this.requestedBy,
    required this.requestedAt,
    this.oldDay,
    this.newDay,
    this.oldDate,
    this.newDate,
    this.oldStartTime,
    this.newStartTime,
    this.oldEndTime,
    this.newEndTime,
    this.oldNotes,
    this.newNotes,
    this.reason,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
  });

  factory ChangeRequestModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ChangeRequestModel(
      id: doc.id,
      scheduleId: d['scheduleId'] as String? ?? '',
      requestedBy: d['requestedBy'] as String? ?? '',
      requestedAt:
          (d['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      oldDay: d['oldDay'] as String?,
      newDay: d['newDay'] as String?,
      oldDate: d['oldDate'] as String?,
      newDate: d['newDate'] as String?,
      oldStartTime: d['oldStartTime'] as String?,
      newStartTime: d['newStartTime'] as String?,
      oldEndTime: d['oldEndTime'] as String?,
      newEndTime: d['newEndTime'] as String?,
      oldNotes: d['oldNotes'] as String?,
      newNotes: d['newNotes'] as String?,
      reason: d['reason'] as String?,
      status: d['status'] as String? ?? 'pending',
      reviewedBy: d['reviewedBy'] as String?,
      reviewedAt: (d['reviewedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'scheduleId': scheduleId,
        'requestedBy': requestedBy,
        'requestedAt': Timestamp.fromDate(requestedAt),
        'oldDay': oldDay,
        'newDay': newDay,
        'oldDate': oldDate,
        'newDate': newDate,
        'oldStartTime': oldStartTime,
        'newStartTime': newStartTime,
        'oldEndTime': oldEndTime,
        'newEndTime': newEndTime,
        'oldNotes': oldNotes,
        'newNotes': newNotes,
        'reason': reason,
        'status': status,
        'reviewedBy': reviewedBy,
        'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      };

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  bool get hasTimeChange =>
      oldStartTime != newStartTime || oldEndTime != newEndTime;
  bool get hasDayChange => oldDay != newDay;
  bool get hasDateChange => oldDate != newDate;
  bool get hasNotesChange => oldNotes != newNotes;

  ChangeRequestModel copyWith({String? status, String? reviewedBy, DateTime? reviewedAt}) {
    return ChangeRequestModel(
      id: id,
      scheduleId: scheduleId,
      requestedBy: requestedBy,
      requestedAt: requestedAt,
      oldDay: oldDay,
      newDay: newDay,
      oldDate: oldDate,
      newDate: newDate,
      oldStartTime: oldStartTime,
      newStartTime: newStartTime,
      oldEndTime: oldEndTime,
      newEndTime: newEndTime,
      oldNotes: oldNotes,
      newNotes: newNotes,
      reason: reason,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
