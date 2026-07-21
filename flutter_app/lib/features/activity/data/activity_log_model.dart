import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityLogModel {
  final String id;
  final String username;
  final String action;
  final String description;
  final DateTime datetime;
  final String? scheduleId;
  final String? gameName;

  const ActivityLogModel({
    required this.id,
    required this.username,
    required this.action,
    required this.description,
    required this.datetime,
    this.scheduleId,
    this.gameName,
  });

  factory ActivityLogModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ActivityLogModel(
      id: doc.id,
      username: d['username'] as String? ?? '',
      action: d['action'] as String? ?? '',
      description: d['description'] as String? ?? '',
      datetime: (d['datetime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      scheduleId: d['scheduleId'] as String?,
      gameName: d['gameName'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'username': username,
        'action': action,
        'description': description,
        'datetime': Timestamp.fromDate(datetime),
        'scheduleId': scheduleId,
        'gameName': gameName,
      };

  String get actionIcon {
    switch (action) {
      case 'created':
        return '➕';
      case 'updated':
        return '✏️';
      case 'deleted':
        return '🗑️';
      case 'accepted':
        return '✅';
      case 'rejected':
        return '❌';
      case 'requested':
        return '📝';
      default:
        return '📋';
    }
  }
}
