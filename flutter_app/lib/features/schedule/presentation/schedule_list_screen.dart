import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/schedule_model.dart';
import 'schedule_detail_screen.dart';
import 'schedule_form_screen.dart';

class ScheduleListScreen extends ConsumerWidget {
  const ScheduleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedulesAsync = ref.watch(schedulesStreamProvider);
    final isOwner = ref.watch(isOwnerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(AppStrings.schedules),
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleFormScreen()),
              ),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: schedulesAsync.when(
          data: (schedules) {
            if (schedules.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: AppColors.textMuted, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.noSchedules,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    if (isOwner) ...[
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.addFirstSchedule,
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            // Group by day
            final grouped = <String, List<ScheduleModel>>{};
            for (final s in schedules) {
              grouped.putIfAbsent(s.day, () => []).add(s);
            }

            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: grouped.length,
                itemBuilder: (ctx, i) {
                  final day = grouped.keys.elementAt(i);
                  final daySchedules = grouped[day]!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 18,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              day,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      ...daySchedules.map(
                        (s) => ScheduleCard(schedule: s),
                      ),
                    ],
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(AppStrings.errorFirestore,
                style: const TextStyle(color: AppColors.error)),
          ),
        ),
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleFormScreen()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppStrings.addSchedule),
            )
          : null,
    );
  }
}

// ─── Schedule Card (shared / exported) ────────────────────────────
class ScheduleCard extends ConsumerWidget {
  const ScheduleCard({super.key, required this.schedule});
  final ScheduleModel schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingForThis = ref
            .watch(requestsByScheduleProvider(schedule.id))
            .value
            ?.where((r) => r.isPending)
            .length ??
        0;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ScheduleDetailScreen(scheduleId: schedule.id),
        ),
      ),
      child: Row(
        children: [
          // Time indicator
          Container(
            width: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  DateFormatter.timeToDisplay(schedule.startTime)
                      .replaceAll(' AM', '')
                      .replaceAll(' PM', ''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  DateFormatter.timeToDisplay(schedule.startTime)
                          .contains('PM')
                      ? 'PM'
                      : 'AM',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        schedule.gameName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (pendingForThis > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warningBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$pendingForThis pending',
                          style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${DateFormatter.timeToDisplay(schedule.startTime)} - ${DateFormatter.timeToDisplay(schedule.endTime)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (schedule.notes != null && schedule.notes!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    schedule.notes!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textMuted, size: 20),
        ],
      ),
    );
  }
}
