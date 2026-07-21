import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleModel {
  final String id;
  final String gameName;
  final String day;
  final String date; // yyyy-MM-dd
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String? notes;
  final List<int> reminders; // minutes before
  final String ownerId;
  final DateTime createdAt;

  const ScheduleModel({
    required this.id,
    required this.gameName,
    required this.day,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.notes,
    required this.reminders,
    required this.ownerId,
    required this.createdAt,
  });

  factory ScheduleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScheduleModel(
      id: doc.id,
      gameName: data['gameName'] as String? ?? '',
      day: data['day'] as String? ?? '',
      date: data['date'] as String? ?? '',
      startTime: data['startTime'] as String? ?? '',
      endTime: data['endTime'] as String? ?? '',
      notes: data['notes'] as String?,
      reminders: List<int>.from(data['reminders'] as List? ?? []),
      ownerId: data['ownerId'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'gameName': gameName,
        'day': day,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'notes': notes,
        'reminders': reminders,
        'ownerId': ownerId,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  ScheduleModel copyWith({
    String? id,
    String? gameName,
    String? day,
    String? date,
    String? startTime,
    String? endTime,
    String? notes,
    List<int>? reminders,
    String? ownerId,
    DateTime? createdAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      gameName: gameName ?? this.gameName,
      day: day ?? this.day,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      reminders: reminders ?? this.reminders,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
