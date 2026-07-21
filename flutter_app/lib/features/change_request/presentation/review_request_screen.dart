import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/services/user_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/glass_card.dart';
import '../../activity/data/activity_log_repository.dart';
import '../../schedule/data/schedule_model.dart';
import '../../schedule/data/schedule_repository.dart';
import '../data/change_request_model.dart';
import '../data/change_request_repository.dart';

class ReviewRequestScreen extends ConsumerStatefulWidget {
  const ReviewRequestScreen({
    super.key,
    required this.request,
    this.schedule,
  });
  final ChangeRequestModel request;
  final ScheduleModel? schedule;

  @override
  ConsumerState<ReviewRequestScreen> createState() =>
      _ReviewRequestScreenState();
}

class _ReviewRequestScreenState extends ConsumerState<ReviewRequestScreen> {
  bool _isLoading = false;

  Future<void> _handle(bool accept) async {
    setState(() => _isLoading = true);
    try {
      final user = UserService.instance;
      final repo = ChangeRequestRepository.instance;
      final req = widget.request;

      if (accept) {
        await repo.accept(req.id, user.displayName);
        if (widget.schedule != null) {
          final updates = <String, dynamic>{};
          if (req.hasDayChange && req.newDay != null) {
            updates['day'] = req.newDay;
          }
          if (req.hasTimeChange) {
            if (req.newStartTime != null) updates['startTime'] = req.newStartTime;
            if (req.newEndTime != null) updates['endTime'] = req.newEndTime;
          }
          if (req.hasDateChange && req.newDate != null) {
            updates['date'] = req.newDate;
          }
          if (updates.isNotEmpty) {
            await ScheduleRepository.instance
                .applyChanges(req.scheduleId, updates);
          }
        }
        await ActivityLogRepository.instance.log(
          username: user.displayName,
          action: 'accepted',
          description:
              '${user.displayName} menerima cadangan ${req.requestedBy}',
          scheduleId: req.scheduleId,
          gameName: widget.schedule?.gameName,
        );
        if (mounted) {
          context.showSnack(AppStrings.requestAccepted);
          Navigator.pop(context);
        }
      } else {
        await repo.reject(req.id, user.displayName);
        await ActivityLogRepository.instance.log(
          username: user.displayName,
          action: 'rejected',
          description:
              '${user.displayName} menolak cadangan ${req.requestedBy}',
          scheduleId: req.scheduleId,
          gameName: widget.schedule?.gameName,
        );
        if (mounted) {
          context.showSnack(AppStrings.requestRejected);
          Navigator.pop(context);
        }
      }
    } catch (_) {
      if (mounted) context.showSnack(AppStrings.errorGeneral, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final schedule = widget.schedule;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Semak Cadangan')),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Request info
              AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_rounded,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.requestedBy,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Diminta: ${DateFormatter.relativeTime(req.requestedAt)}',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Game info
              if (schedule != null) ...[
                AppCard(
                  gradient: AppColors.cardGradient,
                  showBorder: true,
                  borderColor: AppColors.divider,
                  child: Row(
                    children: [
                      const Icon(Icons.sports_esports_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        schedule.gameName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // ── Track Changes Block ────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.trackPending, width: 1.5),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.track_changes_rounded,
                            color: AppColors.warning, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          'Track Changes',
                          style: TextStyle(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (req.hasDayChange) ...[
                      _TrackSection(
                        label: 'Hari',
                        oldWidget: _OldValue(req.oldDay ?? ''),
                        newWidget: _NewValue(req.newDay ?? ''),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (req.hasDateChange) ...[
                      _TrackSection(
                        label: 'Tarikh',
                        oldWidget: _OldValue(req.oldDate ?? ''),
                        newWidget: _NewValue(req.newDate ?? ''),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (req.hasTimeChange) ...[
                      _TrackSection(
                        label: 'Masa Mula',
                        oldWidget: _OldValue(
                            DateFormatter.timeToDisplay(req.oldStartTime ?? '')),
                        newWidget: _NewValue(
                            DateFormatter.timeToDisplay(req.newStartTime ?? '')),
                      ),
                      const SizedBox(height: 12),
                      _TrackSection(
                        label: 'Masa Tamat',
                        oldWidget: _OldValue(
                            DateFormatter.timeToDisplay(req.oldEndTime ?? '')),
                        newWidget: _NewValue(
                            DateFormatter.timeToDisplay(req.newEndTime ?? '')),
                      ),
                    ],

                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text(
                          AppStrings.pendingBy,
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          req.requestedBy,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text(
                          'Diminta pada:',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.formatDateTime(req.requestedAt),
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text(
                          'Status:',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.trackPendingBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Pending',
                            style: TextStyle(
                                color: AppColors.trackPending,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Reason
              if (req.reason != null && req.reason!.isNotEmpty) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sebab',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        req.reason!,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Action buttons
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                Column(
                  children: [
                    AppButton(
                      label: AppStrings.acceptRequest,
                      onPressed: () => _handle(true),
                      icon: Icons.check_circle_rounded,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: AppStrings.rejectRequest,
                      onPressed: () => _handle(false),
                      gradient: null,
                      backgroundColor: AppColors.errorBg,
                      foregroundColor: AppColors.error,
                      icon: Icons.cancel_rounded,
                    ),
                  ],
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Track UI helpers ──────────────────────────────────────────────
class _TrackSection extends StatelessWidget {
  const _TrackSection({
    required this.label,
    required this.oldWidget,
    required this.newWidget,
  });
  final String label;
  final Widget oldWidget;
  final Widget newWidget;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: AppColors.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            oldWidget,
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.arrow_downward_rounded,
                  color: AppColors.textMuted, size: 16),
            ),
            newWidget,
          ],
        ),
      ],
    );
  }
}

class _OldValue extends StatelessWidget {
  const _OldValue(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.trackRemovedBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.trackRemoved,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.lineThrough,
          decorationColor: AppColors.trackRemoved,
          decorationThickness: 2,
        ),
      ),
    );
  }
}

class _NewValue extends StatelessWidget {
  const _NewValue(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.trackAddedBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.trackAdded,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
