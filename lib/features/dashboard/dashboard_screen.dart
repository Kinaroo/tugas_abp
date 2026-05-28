import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils/date_format.dart';
import '../../data/models/attendance.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/primary_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final emp = context.read<AuthProvider>().employee;
      if (emp != null) {
        context.read<AttendanceProvider>().watchToday(emp.id);
        context.read<AttendanceProvider>().loadFactory(emp.factoryId);
        context.read<NotificationProvider>().watch(emp.id);
      }
    });
  }

  void _onNavTap(int i) {
    switch (i) {
      case 0:
        break;
      case 1:
        context.push(AppRoutes.history);
        break;
      case 2:
        context.push(AppRoutes.notifications);
        break;
      case 3:
        context.push(AppRoutes.profile);
        break;
    }
    setState(() => _navIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final att = context.watch<AttendanceProvider>();
    final notif = context.watch<NotificationProvider>();
    final emp = auth.employee;
    final latest = att.latestToday;
    final next = att.expectedNext;

    String statusText;
    if (latest == null) {
      statusText = l.dashboardStatusNotClockedIn;
    } else if (latest.type == AttendanceType.clockIn) {
      statusText = l.dashboardStatusClockedInAt(formatTime(latest.timestamp));
    } else {
      statusText = l.dashboardStatusClockedOutAt(formatTime(latest.timestamp));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(emp == null ? l.appTitle : l.dashboardGreeting(emp.name)),
        actions: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.dashboard_customize_outlined),
              onPressed: () => context.push(AppRoutes.admin),
              tooltip: l.navAdmin,
            ),
          IconButton(
            icon: Badge(
              isLabelVisible: notif.unreadCount > 0,
              label: Text('${notif.unreadCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final empId = emp?.id;
          if (empId != null) {
            context.read<AttendanceProvider>().watchToday(empId);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDayLabel(DateTime.now()),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      statusText,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (emp != null) ...[
                      const SizedBox(height: 8),
                      Text('NIK: ${emp.nik}', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: next == AttendanceType.clockIn
                  ? l.dashboardClockIn
                  : l.dashboardClockOut,
              icon: Icons.fingerprint,
              onPressed: () {
                context.push(
                  '${AppRoutes.gpsValidation}?type=${next.value}',
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.history),
                    icon: const Icon(Icons.history),
                    label: Text(l.navHistory),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.profile),
                    icon: const Icon(Icons.person_outline),
                    label: Text(l.navProfile),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: _onNavTap,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: l.navHome),
          BottomNavigationBarItem(icon: const Icon(Icons.history), label: l.navHistory),
          BottomNavigationBarItem(icon: const Icon(Icons.notifications_outlined), label: l.navNotifications),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: l.navProfile),
        ],
      ),
    );
  }
}
