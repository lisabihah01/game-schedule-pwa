import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/user_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/glass_card.dart';
import '../../activity/data/activity_log_repository.dart';
import '../../schedule/data/schedule_model.dart';
import '../data/change_request_model.dart';
import '../data/change_request_repository.dart';

class ChangeRequestFormScreen extends ConsumerStatefulWidget {
  const ChangeRequestFormScreen({super.key, required this.schedule});
  final ScheduleModel schedule;

  @override
  ConsumerState<ChangeRequestFormScreen> createState() =>
      _ChangeRequestFormScreenState();
}

class _ChangeRequestFormScreenState
    extends ConsumerState<ChangeRequestFormScreen> {
  final _reasonCtrl = TextEditingController();

  String? _newDay;
  TimeOfDay? _newStartTime;
  TimeOfDay? _newEndTime;
  DateTime? _newDate;
  bool _isLoading = false;

  TimeOfDay _parseTime(String hhmm) {
    final p = hhmm.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  String _timeString(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _newDay = widget.schedule.day;
    _newStartTime = _parseTime(widget.schedule.startTime);
    _newEndTime = _parseTime(widget.schedule.endTime);
    try {
      _newDate = DateTime.parse(widget.schedule.date);
    } catch (_) {}
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final s = widget.schedule;
    final newStart = _newStartTime != null ? _timeString(_newStartTime!) : s.startTime;
    final newEnd = _newEndTime != null ? _timeString(_newEndTime!) : s.endTime;
    final newDateStr = _newDate != null
        ? '${_newDate!.year}-${_newDate!.month.toString().padLeft(2, '0')}-${_newDate!.day.toString().padLeft(2, '0')}'
        : s.date;
    return newStart != s.startTime ||
        newEnd != s.endTime ||
        _newDay != s.day ||
        newDateStr != s.date;
  }

  Future<void> _submit() async {
    if (!_hasChanges) {
      context.showSnack('Tiada perubahan yang dibuat', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final s = widget.schedule;
      final user = UserService.instance;
      final newStart = _newStartTime != null ? _timeString(_newStartTime!) : s.startTime;
      final newEnd = _newEndTime != null ? _timeString(_newEndTime!) : s.endTime;
      final newDateStr = _newDate != null
          ? '${_newDate!.year}-${_newDate!.month.toString().padLeft(2, '0')}-${_newDate!.day.toString().padLeft(2, '0')}'
          : s.date;

      final req = ChangeRequestModel(
        id: '',
        scheduleId: s.id,
        requestedBy: user.displayName,
        requestedAt: DateTime.now(),
        oldDay: s.day,
        newDay: _newDay,
        oldDate: s.date,
        newDate: newDateStr,
        oldStartTime: s.startTime,
        newStartTime: newStart,
        oldEndTime: s.endTime,
        newEndTime: newEnd,
        oldNotes: s.notes,
        newNotes: s.notes,
        reason: _reasonCtrl.text.trim().isEmpty
            ? null
            : _reasonCtrl.text.trim(),
        status: 'pending',
      );

      await ChangeRequestRepository.instance.create(req);
      await ActivityLogRepository.instance.log(
        username: user.displayName,
        action: 'requested',
        description:
            '${user.displayName} mencadangkan perubahan untuk ${s.gameName}',
        scheduleId: s.id,
        gameName: s.gameName,
      );

      // Notify owner via local notification
      await NotificationService.instance.showInstant(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '📝 Cadangan Baru',
        body:
            '${user.displayName} mencadangkan perubahan untuk ${s.gameName}',
      );

      if (mounted) {
        context.showSnack(AppStrings.requestSubmitted);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) context.showSnack(AppStrings.errorGeneral, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isStart ? _newStartTime! : _newEndTime!,
    );
    if (t != null) {
      setState(() {
        if (isStart) {
          _newStartTime = t;
        } else {
          _newEndTime = t;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;
    final oldStart = DateFormatter.timeToDisplay(s.startTime);
    final oldEnd = DateFormatter.timeToDisplay(s.endTime);
    final newStart = _newStartTime != null
        ? _newStartTime!.format(context)
        : oldStart;
    final newEnd =
        _newEndTime != null ? _newEndTime!.format(context) : oldEnd;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text(AppStrings.changeRequest)),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Original schedule info
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jadual Asal',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.gameName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.day} • $oldStart - $oldEnd',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Track Changes Preview ──────────────────────────
              AppCard(
                showBorder: true,
                borderColor: AppColors.trackPending,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pratonton Perubahan',
                      style: TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                          fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _TrackField(
                        label: 'Hari', oldVal: s.day, newVal: _newDay ?? s.day),
                    _TrackField(
                        label: 'Masa Mula', oldVal: oldStart, newVal: newStart),
                    _TrackField(
                        label: 'Masa Tamat', oldVal: oldEnd, newVal: newEnd),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Day Selector
              const _FormLabel(label: 'Hari Baru'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppStrings.days.map((d) {
                  final sel = _newDay == d;
                  return ChoiceChip(
                    label: Text(d),
                    selected: sel,
                    onSelected: (_) => setState(() => _newDay = d),
                    selectedColor: AppColors.primary.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: sel ? AppColors.primary : AppColors.textSecondary,
                      fontWeight:
                          sel ? FontWeight.w700 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Time selectors
              const _FormLabel(label: 'Masa Baru'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickTime(true),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Mula',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(
                              newStart,
                              style: TextStyle(
                                color: newStart != oldStart
                                    ? AppColors.trackAdded
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickTime(false),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tamat',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(
                              newEnd,
                              style: TextStyle(
                                color: newEnd != oldEnd
                                    ? AppColors.trackAdded
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Reason
              AppTextField(
                label: AppStrings.reason,
                hint: AppStrings.reasonHint,
                controller: _reasonCtrl,
                maxLines: 2,
                prefixIcon:
                    const Icon(Icons.chat_bubble_outline_rounded,
                        color: AppColors.textMuted),
              ),
              const SizedBox(height: 28),

              AppButton(
                label: AppStrings.submitRequest,
                onPressed: _submit,
                isLoading: _isLoading,
                icon: Icons.send_rounded,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Track Field (preview) ─────────────────────────────────────────
class _TrackField extends StatelessWidget {
  const _TrackField(
      {required this.label, required this.oldVal, required this.newVal});
  final String label;
  final String oldVal;
  final String newVal;

  @override
  Widget build(BuildContext context) {
    final changed = oldVal != newVal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12)),
          ),
          if (changed) ...[
            Text(
              oldVal,
              style: const TextStyle(
                color: AppColors.trackRemoved,
                fontSize: 13,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppColors.trackRemoved,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.arrow_forward_rounded,
                  color: AppColors.textMuted, size: 14),
            ),
            Text(
              newVal,
              style: const TextStyle(
                color: AppColors.trackAdded,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ] else
            Text(
              oldVal,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600),
    );
  }
}
