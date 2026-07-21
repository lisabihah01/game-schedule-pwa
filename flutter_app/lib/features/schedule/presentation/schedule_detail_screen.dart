import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/user_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/schedule_repository.dart';
import '../../activity/data/activity_log_repository.dart';
import 'schedule_form_screen.dart';
import '../../change_request/presentation/change_request_form_screen.dart';
import '../../change_request/presentation/change_requests_screen.dart';

class ScheduleDetailScreen extends ConsumerWidget {
  const ScheduleDetailScreen({super.key, required this.scheduleId});
  final String scheduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(scheduleByIdProvider(scheduleId));
    final isOwner = ref.watch(isOwnerProvider);
    final pendingRequests = ref.watch(requestsByScheduleProvider(scheduleId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Detail Jadual'),
        actions: [
          if (isOwner) ...[
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => scheduleAsync.value != null
                  ? Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScheduleFormScreen(
                            schedule: scheduleAsync.value),
                      ),
                    )
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, color: AppColors.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ],
      ),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: scheduleAsync.when(
          data: (schedule) {
            if (schedule == null) {
              return const Center(
                child: Text('Jadual tidak dijumpai',
                    style: TextStyle(color: AppColors.textMuted)),
              );
            }

            final pendingList = pendingRequests.value
                    ?.where((r) => r.isPending)
                    .toList() ??
                [];

            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Hero Card ────────────────────────────────────
                  AppCard(
                    gradient: AppColors.primaryGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                  Icons.sports_esports_rounded,
                                  color: Colors.white,
                                  size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                schedule.gameName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _InfoChip(
                              icon: Icons.calendar_today_rounded,
                              label: schedule.day,
                            ),
                            const SizedBox(width: 8),
                            _InfoChip(
                              icon: Icons.event_rounded,
                              label: schedule.date,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _InfoChip(
                              icon: Icons.access_time_rounded,
                              label:
                                  '${DateFormatter.timeToDisplay(schedule.startTime)} - ${DateFormatter.timeToDisplay(schedule.endTime)}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Details ──────────────────────────────────────
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailRow(
                          icon: Icons.alarm_rounded,
                          label: 'Peringatan',
                          value: schedule.reminders.isEmpty
                              ? 'Tiada'
                              : schedule.reminders
                                  .map(DateFormatter.reminderLabel)
                                  .join(', '),
                        ),
                        if (schedule.notes != null &&
                            schedule.notes!.isNotEmpty) ...[
                          const Divider(height: 20),
                          _DetailRow(
                            icon: Icons.notes_rounded,
                            label: 'Catatan',
                            value: schedule.notes!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Pending Track Changes ────────────────────────
                  if (pendingList.isNotEmpty) ...[
                    AppCard(
                      showBorder: true,
                      borderColor: AppColors.trackPending,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.pending_actions_rounded,
                                  color: AppColors.warning, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                '${pendingList.length} Cadangan Menunggu',
                                style: const TextStyle(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...pendingList.map((req) => _TrackChangeRow(
                                req: req,
                                schedule: schedule,
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Actions ──────────────────────────────────────
                  if (!isOwner) ...[
                    AppButton(
                      label: AppStrings.suggestChange,
                      icon: Icons.edit_note_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeRequestFormScreen(
                              schedule: schedule),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (isOwner && pendingList.isNotEmpty)
                    AppButton(
                      label: 'Semak Cadangan',
                      icon: Icons.rate_review_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChangeRequestsScreen()),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(
            child: Text(AppStrings.errorFirestore,
                style: TextStyle(color: AppColors.error)),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await context.showConfirmDialog(
      title: AppStrings.deleteConfirm,
      message: AppStrings.deleteWarning,
      confirmText: AppStrings.delete,
      isDangerous: true,
    );
    if (confirmed == true && context.mounted) {
      try {
        await ScheduleRepository.instance.delete(scheduleId);
        await ActivityLogRepository.instance.log(
          username: UserService.instance.displayName,
          action: 'deleted',
          description:
              '${UserService.instance.displayName} memadam jadual',
          scheduleId: scheduleId,
        );
        if (context.mounted) Navigator.pop(context);
      } catch (_) {
        if (context.mounted) {
          context.showSnack(AppStrings.errorGeneral, isError: true);
        }
      }
    }
  }
}

// ─── Info Chip ─────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Detail Row ────────────────────────────────────────────────────
class _DetailRow extends StatelessWidget {
  const _DetailRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}

// ─── Track Change Row ──────────────────────────────────────────────
class _TrackChangeRow extends StatelessWidget {
  const _TrackChangeRow({required this.req, required this.schedule});
  final dynamic req;
  final dynamic schedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.trackPendingBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.pendingBy}: ${req.requestedBy}',
            style: const TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
                fontSize: 12),
          ),
          const SizedBox(height: 6),
          if (req.hasTimeChange) ...[
            _ChangeField(
              label: 'Masa Mula',
              oldVal: DateFormatter.timeToDisplay(req.oldStartTime ?? ''),
              newVal: DateFormatter.timeToDisplay(req.newStartTime ?? ''),
            ),
            _ChangeField(
              label: 'Masa Tamat',
              oldVal: DateFormatter.timeToDisplay(req.oldEndTime ?? ''),
              newVal: DateFormatter.timeToDisplay(req.newEndTime ?? ''),
            ),
          ],
          if (req.hasDayChange)
            _ChangeField(
              label: 'Hari',
              oldVal: req.oldDay ?? '',
              newVal: req.newDay ?? '',
            ),
        ],
      ),
    );
  }
}

class _ChangeField extends StatelessWidget {
  const _ChangeField(
      {required this.label, required this.oldVal, required this.newVal});
  final String label;
  final String oldVal;
  final String newVal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$label: ',
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 11)),
          Text(
            oldVal,
            style: const TextStyle(
              color: AppColors.trackRemoved,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.trackRemoved,
            ),
          ),
          const Text('  →  ',
              style: TextStyle(
                  color: AppColors.textMuted, fontSize: 12)),
          Text(newVal,
              style: const TextStyle(
                color: AppColors.trackAdded,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}
