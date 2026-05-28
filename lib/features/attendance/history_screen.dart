import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils/date_format.dart';
import '../../data/models/attendance.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  AttendanceType? _filter;
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final emp = context.watch<AuthProvider>().employee;
    if (emp == null) return const SizedBox.shrink();
    final att = context.read<AttendanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.historyTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
                initialDateRange: _range,
              );
              if (picked != null) setState(() => _range = picked);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                FilterChip(
                  label: Text(l.historyFilterAll),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l.historyFilterIn),
                  selected: _filter == AttendanceType.clockIn,
                  onSelected: (_) => setState(() => _filter = AttendanceType.clockIn),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l.historyFilterOut),
                  selected: _filter == AttendanceType.clockOut,
                  onSelected: (_) => setState(() => _filter = AttendanceType.clockOut),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Attendance>>(
              stream: att.history(
                emp.id,
                from: _range?.start,
                to: _range?.end,
                type: _filter,
              ),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return EmptyState(message: l.historyEmpty);
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _AttendanceCard(item: items[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.item});
  final Attendance item;

  @override
  Widget build(BuildContext context) {
    final isIn = item.type == AttendanceType.clockIn;
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: item.selfieUrl.isEmpty
              ? Container(
                  width: 56,
                  height: 56,
                  color: AppColors.lightSurface,
                  child: const Icon(Icons.person),
                )
              : CachedNetworkImage(
                  imageUrl: item.selfieUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const Icon(Icons.person),
                ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isIn ? AppColors.success : AppColors.safetyOrange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isIn ? 'IN' : 'OUT',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Text(formatTime(item.timestamp)),
          ],
        ),
        subtitle: Text(
          '${formatDate(item.timestamp)} · ${item.distanceMeters.toStringAsFixed(0)} m',
        ),
        trailing: Icon(
          item.status == AttendanceStatus.verified
              ? Icons.verified
              : Icons.report_problem,
          color: item.status == AttendanceStatus.verified
              ? AppColors.success
              : AppColors.warning,
        ),
      ),
    );
  }
}
