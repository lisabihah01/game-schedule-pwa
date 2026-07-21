import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/user_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/extensions/context_extensions.dart';
import '../data/schedule_model.dart';
import '../data/schedule_repository.dart';
import '../../activity/data/activity_log_repository.dart';

class ScheduleFormScreen extends ConsumerStatefulWidget {
  const ScheduleFormScreen({super.key, this.schedule});
  final ScheduleModel? schedule;

  @override
  ConsumerState<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends ConsumerState<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedDay;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  DateTime? _selectedDate;
  List<int> _selectedReminders = [15];
  bool _isLoading = false;

  bool get _isEditing => widget.schedule != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final s = widget.schedule!;
      _gameCtrl.text = s.gameName;
      _notesCtrl.text = s.notes ?? '';
      _selectedDay = s.day;
      _selectedReminders = List.from(s.reminders);
      try {
        final parts = s.startTime.split(':');
        _startTime = TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        final eParts = s.endTime.split(':');
        _endTime = TimeOfDay(
            hour: int.parse(eParts[0]), minute: int.parse(eParts[1]));
        _selectedDate = DateTime.parse(s.date);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _gameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _timeOfDayToString(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(bool isStart) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? const TimeOfDay(hour: 21, minute: 0))
          : (_endTime ?? const TimeOfDay(hour: 22, minute: 0)),
    );
    if (t != null) {
      setState(() {
        if (isStart) {
          _startTime = t;
        } else {
          _endTime = t;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDay == null) {
      context.showSnack('Sila pilih hari', isError: true);
      return;
    }
    if (_startTime == null || _endTime == null) {
      context.showSnack('Sila pilih masa mula dan tamat', isError: true);
      return;
    }
    if (_selectedDate == null) {
      context.showSnack('Sila pilih tarikh', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repo = ScheduleRepository.instance;
      final user = UserService.instance;
      final now = DateTime.now();
      final dateStr =
          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

      if (_isEditing) {
        final updated = widget.schedule!.copyWith(
          gameName: _gameCtrl.text.trim(),
          day: _selectedDay,
          date: dateStr,
          startTime: _timeOfDayToString(_startTime!),
          endTime: _timeOfDayToString(_endTime!),
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          reminders: _selectedReminders,
        );
        await repo.update(updated);
        await ActivityLogRepository.instance.log(
          username: user.displayName,
          action: 'updated',
          description: '${user.displayName} mengemaskini jadual ${_gameCtrl.text.trim()}',
          scheduleId: updated.id,
          gameName: updated.gameName,
        );
        _scheduleNotifications(updated);
      } else {
        final schedule = ScheduleModel(
          id: '',
          gameName: _gameCtrl.text.trim(),
          day: _selectedDay!,
          date: dateStr,
          startTime: _timeOfDayToString(_startTime!),
          endTime: _timeOfDayToString(_endTime!),
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          reminders: _selectedReminders,
          ownerId: user.userId,
          createdAt: now,
        );
        final id = await repo.create(schedule);
        await ActivityLogRepository.instance.log(
          username: user.displayName,
          action: 'created',
          description: '${user.displayName} mencipta jadual ${_gameCtrl.text.trim()}',
          scheduleId: id,
          gameName: _gameCtrl.text.trim(),
        );
        _scheduleNotifications(schedule.copyWith(id: id));
      }

      if (mounted) {
        context.showSnack(_isEditing ? 'Jadual dikemas kini!' : 'Jadual dicipta!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) context.showSnack(AppStrings.errorGeneral, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _scheduleNotifications(ScheduleModel s) {
    try {
      final notif = NotificationService.instance;
      // Cancel old notifications
      final oldIds = [
        ...AppStrings.reminderMinutes
            .map((m) => NotificationService.reminderNotifId(s.id, m)),
        NotificationService.startNotifId(s.id),
      ];
      notif.cancelRange(oldIds);

      // Build game start DateTime
      final dateParts = s.date.split('-');
      final startParts = s.startTime.split(':');
      final gameStart = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(startParts[0]),
        int.parse(startParts[1]),
      );

      // Schedule reminders
      for (final m in s.reminders) {
        notif.scheduleReminder(
          id: NotificationService.reminderNotifId(s.id, m),
          gameName: s.gameName,
          gameStart: gameStart,
          minutesBefore: m,
        );
      }
      // Schedule game-start notification
      notif.scheduleGameStart(
        id: NotificationService.startNotifId(s.id),
        gameName: s.gameName,
        gameStart: gameStart,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_isEditing
            ? AppStrings.editSchedule
            : AppStrings.addSchedule),
      ),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Game Name
                AppTextField(
                  label: AppStrings.gameName,
                  hint: AppStrings.gameNameHint,
                  controller: _gameCtrl,
                  prefixIcon: const Icon(Icons.sports_esports_rounded,
                      color: AppColors.primary),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Nama game diperlukan';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Day Selector
                _SectionLabel(label: AppStrings.day),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: AppStrings.days.map((d) {
                    final selected = _selectedDay == d;
                    return ChoiceChip(
                      label: Text(d),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedDay = d),
                      selectedColor: AppColors.primary.withOpacity(0.3),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Date Picker
                _SectionLabel(label: AppStrings.date),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate != null
                              ? DateFormatter.formatDate(_selectedDate!)
                              : 'Pilih tarikh...',
                          style: TextStyle(
                            color: _selectedDate != null
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Time
                _SectionLabel(label: 'Masa Mula & Tamat'),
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
                              const Text(
                                'Mula',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 11),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _startTime != null
                                    ? _startTime!.format(context)
                                    : '--:-- --',
                                style: TextStyle(
                                  color: _startTime != null
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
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
                              const Text(
                                'Tamat',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 11),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _endTime != null
                                    ? _endTime!.format(context)
                                    : '--:-- --',
                                style: TextStyle(
                                  color: _endTime != null
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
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

                // Notes
                AppTextField(
                  label: AppStrings.notes,
                  hint: AppStrings.notesHint,
                  controller: _notesCtrl,
                  maxLines: 3,
                  prefixIcon: const Icon(Icons.notes_rounded,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),

                // Reminder
                _SectionLabel(label: AppStrings.reminder),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: AppStrings.reminderMinutes.map((m) {
                    final selected = _selectedReminders.contains(m);
                    return FilterChip(
                      label: Text(DateFormatter.reminderLabel(m)),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selectedReminders.add(m);
                          } else {
                            _selectedReminders.remove(m);
                          }
                        });
                      },
                      selectedColor: AppColors.primary.withOpacity(0.3),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Save Button
                AppButton(
                  label: AppStrings.saveSchedule,
                  onPressed: _onSave,
                  isLoading: _isLoading,
                  icon: Icons.check_rounded,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
