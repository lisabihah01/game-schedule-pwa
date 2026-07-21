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
import '../../activity/data/activity_log_repository.dart';
import '../../schedule/data/schedule_model.dart';
import '../../schedule/data/schedule_repository.dart';
import '../data/change_request_model.dart';
import '../data/change_request_repository.dart';
import 'review_request_screen.dart';

class ChangeRequestsScreen extends ConsumerWidget {
  const ChangeRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwner = ref.watch(isOwnerProvider);
    final requestsAsync = isOwner
        ? ref.watch(pendingRequestsProvider)
        : ref.watch(allChangeRequestsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(isOwner
            ? AppStrings.pendingRequests
            : AppStrings.changeRequests),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: requestsAsync.when(
          data: (requests) {
            if (requests.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded,
                        color: AppColors.textMuted, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      isOwner
                          ? AppStrings.noPendingRequests
                          : 'Tiada cadangan lagi',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 15),
                    ),
                  ],
                ),
              );
            }

            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: requests.length,
                itemBuilder: (ctx, i) =>
                    _RequestCard(request: requests[i], isOwner: isOwner),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(
            child: Text(AppStrings.errorFirestore,
                style: TextStyle(color: AppColors.error)),
          ),
        ),
      ),
    );
  }
}

// ─── Request Card ──────────────────────────────────────────────────
class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request, required this.isOwner});
  final ChangeRequestModel request;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync =
        ref.watch(scheduleByIdProvider(request.scheduleId));
    final schedule = scheduleAsync.value;

    Color borderColor;
    switch (request.status) {
      case 'pending':
        borderColor = AppColors.trackPending;
        break;
      case 'accepted':
        borderColor = AppColors.trackAdded;
        break;
      default:
        borderColor = AppColors.trackRemoved;
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      showBorder: true,
      borderColor: borderColor,
      onTap: request.isPending && isOwner
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReviewRequestScreen(
                    request: request,
                    schedule: schedule,
                  ),
                ),
              )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_rounded,
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.requestedBy,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'mencadangkan perubahan',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: 10),

          // Game name
          if (schedule != null) ...[
            Row(
              children: [
                const Icon(Icons.sports_esports_rounded,
                    color: AppColors.accent, size: 14),
                const SizedBox(width: 5),
                Text(
                  schedule.gameName,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],

          // Changes
          if (request.hasTimeChange) ...[
            _ChangeLine(
              label: 'Masa Mula',
              oldVal: DateFormatter.timeToDisplay(
                  request.oldStartTime ?? ''),
              newVal: DateFormatter.timeToDisplay(
                  request.newStartTime ?? ''),
            ),
            _ChangeLine(
              label: 'Masa Tamat',
              oldVal: DateFormatter.timeToDisplay(
                  request.oldEndTime ?? ''),
              newVal: DateFormatter.timeToDisplay(
                  request.newEndTime ?? ''),
            ),
          ],
          if (request.hasDayChange)
            _ChangeLine(
              label: 'Hari',
              oldVal: request.oldDay ?? '',
              newVal: request.newDay ?? '',
            ),
          if (request.reason != null && request.reason!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.chat_bubble_outline_rounded,
                    color: AppColors.textMuted, size: 12),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    request.reason!,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          // Time requested
          Text(
            'Diminta: ${DateFormatter.relativeTime(request.requestedAt)}',
            style: const TextStyle(
                color: AppColors.textHint, fontSize: 10),
          ),

          // Owner: Accept / Reject buttons inline
          if (isOwner && request.isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _AcceptRejectButtons(
                    request: request,
                    schedule: schedule,
                  ),
                ),
              ],
            ),
          ],

          // Review info
          if (!request.isPending && request.reviewedBy != null) ...[
            const SizedBox(height: 6),
            Text(
              'Oleh: ${request.reviewedBy} • ${request.reviewedAt != null ? DateFormatter.formatDateTime(request.reviewedAt!) : ""}',
              style: const TextStyle(
                  color: AppColors.textHint, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Accept / Reject Buttons ───────────────────────────────────────
class _AcceptRejectButtons extends ConsumerStatefulWidget {
  const _AcceptRejectButtons(
      {required this.request, required this.schedule});
  final ChangeRequestModel request;
  final ScheduleModel? schedule;

  @override
  ConsumerState<_AcceptRejectButtons> createState() =>
      _AcceptRejectButtonsState();
}

class _AcceptRejectButtonsState
    extends ConsumerState<_AcceptRejectButtons> {
  bool _loading = false;

  Future<void> _handle(bool accept) async {
    setState(() => _loading = true);
    try {
      final user = UserService.instance;
      final repo = ChangeRequestRepository.instance;
      final req = widget.request;

      if (accept) {
        await repo.accept(req.id, user.displayName);
        // Apply changes to schedule
        if (widget.schedule != null) {
          final updates = <String, dynamic>{};
          if (req.hasDayChange && req.newDay != null) {
            updates['day'] = req.newDay;
          }
          if (req.hasTimeChange) {
            if (req.newStartTime != null) updates['startTime'] = req.newStartTime;
            if (req.newEndTime != null) updates['endTime'] = req.newEndTime;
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
        if (mounted) context.showSnack(AppStrings.requestAccepted);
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
        if (mounted) context.showSnack(AppStrings.requestRejected);
      }
    } catch (_) {
      if (mounted) context.showSnack(AppStrings.errorGeneral, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(strokeWidth: 2));
    }
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: AppStrings.rejectRequest,
            onPressed: () => _handle(false),
            gradient: null,
            backgroundColor: AppColors.errorBg,
            foregroundColor: AppColors.error,
            height: 40,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: AppButton(
            label: AppStrings.acceptRequest,
            onPressed: () => _handle(true),
            height: 40,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// ─── Change Line ───────────────────────────────────────────────────
class _ChangeLine extends StatelessWidget {
  const _ChangeLine(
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
          SizedBox(
            width: 72,
            child: Text('$label:',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11)),
          ),
          Text(
            oldVal,
            style: const TextStyle(
              color: AppColors.trackRemoved,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.trackRemoved,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.arrow_forward_rounded,
                color: AppColors.textMuted, size: 12),
          ),
          Text(
            newVal,
            style: const TextStyle(
              color: AppColors.trackAdded,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status Badge ──────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'pending':
        bg = AppColors.trackPendingBg;
        fg = AppColors.trackPending;
        label = AppStrings.statusPending;
        break;
      case 'accepted':
        bg = AppColors.trackAddedBg;
        fg = AppColors.trackAdded;
        label = AppStrings.statusAccepted;
        break;
      default:
        bg = AppColors.trackRemovedBg;
        fg = AppColors.trackRemoved;
        label = AppStrings.statusRejected;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

// Tab wrapper for bottom nav
class ChangeRequestsTab extends StatelessWidget {
  const ChangeRequestsTab({super.key});
  @override
  Widget build(BuildContext context) => const ChangeRequestsScreen();
}
