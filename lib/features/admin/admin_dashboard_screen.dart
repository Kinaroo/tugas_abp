import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/utils/date_format.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/admin_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().watch();
    });
  }

  Future<void> _export() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      await context.read<AdminProvider>().exportCsv(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.adminTitle),
        actions: [
          IconButton(
            icon: admin.exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.download),
            tooltip: l.adminExport,
            onPressed: admin.exporting ? null : _export,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _KpiTile(label: l.adminCheckIns, value: admin.totalCheckInsToday, color: AppColors.success),
              const SizedBox(width: 8),
              _KpiTile(label: l.adminCheckOuts, value: admin.totalCheckOutsToday, color: AppColors.safetyOrange),
              const SizedBox(width: 8),
              _KpiTile(label: l.adminOnSite, value: admin.onSiteCount, color: AppColors.deepNavy),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.adminWeeklyTrend,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: admin.weeklyTrend.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : LineChart(_buildChartData(admin.weeklyTrend)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.adminEmployees,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: l.adminSearch,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => admin.search = v,
          ),
          const SizedBox(height: 8),
          ...admin.employees.map(
            (e) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(e.name.isEmpty ? '?' : e.name[0]),
                ),
                title: Text(e.name),
                subtitle: Text('NIK ${e.nik} · ${e.role}'),
                trailing: Icon(
                  e.isAdmin ? Icons.shield : Icons.engineering,
                  color: AppColors.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData(List trend) {
    final spots = <FlSpot>[];
    for (var i = 0; i < trend.length; i++) {
      spots.add(FlSpot(i.toDouble(), trend[i].checkIns.toDouble()));
    }
    return LineChartData(
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i < 0 || i >= trend.length) return const SizedBox.shrink();
              return Text(formatDate(trend[i].date).substring(0, 6),
                  style: const TextStyle(fontSize: 10));
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          color: AppColors.safetyOrange,
          isCurved: true,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Text('$value',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
