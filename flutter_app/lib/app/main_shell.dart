import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_schedule_reminder/core/constants/app_colors.dart';
import 'package:game_schedule_reminder/core/providers/app_providers.dart';
import 'package:game_schedule_reminder/features/dashboard/presentation/dashboard_screen.dart';
import 'package:game_schedule_reminder/features/schedule/presentation/schedule_list_screen.dart';
import 'package:game_schedule_reminder/features/change_request/presentation/change_requests_screen.dart';
import 'package:game_schedule_reminder/features/activity/presentation/activity_history_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _DashboardTab(),
    ScheduleListScreen(),
    ChangeRequestsScreen(),
    ActivityHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final pendingCount = ref.watch(pendingCountProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_rounded),
              label: 'Jadual',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible:
                    pendingCount.value != null && pendingCount.value! > 0,
                label: Text('${pendingCount.value ?? 0}'),
                child: const Icon(Icons.track_changes_rounded),
              ),
              label: 'Cadangan',
            ),
            const NavigationDestination(
              icon: Icon(Icons.history_rounded),
              label: 'Sejarah',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: DashboardScreen(),
    );
  }
}
