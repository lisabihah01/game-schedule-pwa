import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/activity_log_model.dart';

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(activityLogsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text(AppStrings.activityHistory)),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: logsAsync.when(
          data: (logs) {
            if (logs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.history_rounded,
                        color: AppColors.textMuted, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.noActivity,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 15),
                    ),
                  ],
                ),
              );
            }

            // Group by date
            final grouped = <String, List<ActivityLogModel>>{};
            for (final log in logs) {
              final key = DateFormatter.formatDate(log.datetime);
              grouped.putIfAbsent(key, () => []).add(log);
            }

            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: grouped.length,
                itemBuilder: (ctx, i) {
                  final dateKey = grouped.keys.elementAt(i);
                  final dayLogs = grouped[dateKey]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          dateKey,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      ...dayLogs.map((log) => _LogItem(log: log)),
                    ],
                  );
                },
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

class _LogItem extends StatelessWidget {
  const _LogItem({required this.log});
  final ActivityLogModel log;

  Color get _actionColor {
    switch (log.action) {
      case 'created':
        return AppColors.success;
      case 'updated':
        return AppColors.info;
      case 'deleted':
        return AppColors.error;
      case 'accepted':
        return AppColors.trackAdded;
      case 'rejected':
        return AppColors.trackRemoved;
      case 'requested':
        return AppColors.trackPending;
      default:
        return AppColors.textMuted;
    }
  }

  Color get _actionBg {
    switch (log.action) {
      case 'created':
        return AppColors.successBg;
      case 'updated':
        return AppColors.infoBg;
      case 'deleted':
        return AppColors.errorBg;
      case 'accepted':
        return AppColors.trackAddedBg;
      case 'rejected':
        return AppColors.trackRemovedBg;
      case 'requested':
        return AppColors.trackPendingBg;
      default:
        return AppColors.surfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _actionBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(log.actionIcon, style: const TextStyle(fontSize: 16)),
                ),
              ),
              Container(
                width: 2,
                height: 30,
                color: AppColors.divider,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          log.description,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _actionBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _actionLabel(log.action),
                          style: TextStyle(
                            color: _actionColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (log.gameName != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      log.gameName!,
                      style: const TextStyle(
                          color: AppColors.accent, fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    DateFormatter.formatDateTime(log.datetime),
                    style: const TextStyle(
                        color: AppColors.textHint, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _actionLabel(String action) {
    switch (action) {
      case 'created':
        return 'DICIPTA';
      case 'updated':
        return 'DIKEMAS KINI';
      case 'deleted':
        return 'DIPADAM';
      case 'accepted':
        return 'DITERIMA';
      case 'rejected':
        return 'DITOLAK';
      case 'requested':
        return 'DICADANGKAN';
      default:
        return action.toUpperCase();
    }
  }
}

// Tab wrapper for bottom nav
class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});
  @override
  Widget build(BuildContext context) => const ActivityHistoryScreen();
}
