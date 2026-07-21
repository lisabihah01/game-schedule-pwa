import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/schedule/data/schedule_model.dart';
import '../../features/schedule/data/schedule_repository.dart';
import '../../features/change_request/data/change_request_model.dart';
import '../../features/change_request/data/change_request_repository.dart';
import '../../features/activity/data/activity_log_model.dart';
import '../../features/activity/data/activity_log_repository.dart';
import '../services/user_service.dart';
import '../services/notification_service.dart';

// ─── User ─────────────────────────────────────────────────────────
final userServiceProvider = Provider<UserService>((_) => UserService.instance);

final isOwnerProvider = Provider<bool>((ref) {
  return ref.watch(userServiceProvider).isOwner;
});

final displayNameProvider = Provider<String>((ref) {
  return ref.watch(userServiceProvider).displayName;
});

// ─── Notification ─────────────────────────────────────────────────
final notifServiceProvider =
    Provider<NotificationService>((_) => NotificationService.instance);

// ─── Schedule ─────────────────────────────────────────────────────
final scheduleRepoProvider =
    Provider<ScheduleRepository>((_) => ScheduleRepository.instance);

final schedulesStreamProvider = StreamProvider<List<ScheduleModel>>((ref) {
  return ref.watch(scheduleRepoProvider).watchAll();
});

final scheduleByIdProvider =
    StreamProvider.family<ScheduleModel?, String>((ref, id) {
  return ref.watch(scheduleRepoProvider).watchById(id);
});

final upcomingSchedulesProvider = StreamProvider<List<ScheduleModel>>((ref) {
  return ref.watch(scheduleRepoProvider).watchUpcoming();
});

final todaySchedulesProvider = StreamProvider<List<ScheduleModel>>((ref) {
  final now = DateTime.now();
  const dayNames = [
    'Isnin',
    'Selasa',
    'Rabu',
    'Khamis',
    'Jumaat',
    'Sabtu',
    'Ahad',
  ];
  final dayName = dayNames[(now.weekday - 1) % 7];
  return ref.watch(scheduleRepoProvider).watchByDay(dayName);
});

// ─── Change Requests ───────────────────────────────────────────────
final changeRequestRepoProvider = Provider<ChangeRequestRepository>(
    (_) => ChangeRequestRepository.instance);

final pendingRequestsProvider =
    StreamProvider<List<ChangeRequestModel>>((ref) {
  return ref.watch(changeRequestRepoProvider).watchPending();
});

final allChangeRequestsProvider =
    StreamProvider<List<ChangeRequestModel>>((ref) {
  return ref.watch(changeRequestRepoProvider).watchAll();
});

final requestsByScheduleProvider =
    StreamProvider.family<List<ChangeRequestModel>, String>((ref, scheduleId) {
  return ref.watch(changeRequestRepoProvider).watchBySchedule(scheduleId);
});

final pendingCountProvider = StreamProvider<int>((ref) {
  return ref.watch(changeRequestRepoProvider).watchPendingCount();
});

// ─── Activity Log ──────────────────────────────────────────────────
final activityRepoProvider =
    Provider<ActivityLogRepository>((_) => ActivityLogRepository.instance);

final activityLogsProvider = StreamProvider<List<ActivityLogModel>>((ref) {
  return ref.watch(activityRepoProvider).watchAll();
});
