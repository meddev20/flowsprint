import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/settings_provider.dart';
import '../../models/models.dart';
import '../history/history_screen.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    final color = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Productivity Insights')),
      body: historyAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(child: Text('Add some focus sessions to see insights!'));
          }

          final stats = _calculateInsights(sessions);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSummaryCard(context, stats, color),
              const SizedBox(height: 24),
              Text('Weekly Trend', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _buildTrendChart(stats.weeklyTrend, color),
              ),
              const SizedBox(height: 24),
              _buildMetricGrid(stats),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, InsightStats stats, Color color) {
    return Card(
      elevation: 0,
      color: color.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: color.withOpacity(0.1))),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Focus This Week', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Text(
              '${stats.totalWeeklyFocusMinutes}m',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatDetail(label: 'Avg session', value: '${stats.avgSessionMinutes}m'),
                _StatDetail(label: 'Best day', value: stats.bestDayName),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(List<double> data, Color color) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
            isCurved: true,
            color: color,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: color.withOpacity(0.1)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGrid(InsightStats stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _MetricCard(label: 'Total Sessions', value: stats.totalSessions.toString(), icon: Icons.check_circle_outline),
        _MetricCard(label: 'Unique Tasks', value: stats.uniqueTasks.toString(), icon: Icons.assignment_outlined),
        _MetricCard(label: 'Most Used Tag', value: stats.mostUsedTag ?? 'None', icon: Icons.label_outline),
        _MetricCard(label: 'Focus Ratio', value: '${stats.focusToBreakRatio}%', icon: Icons.pie_chart_outline),
      ],
    );
  }

  InsightStats _calculateInsights(List<FocusSession> sessions) {
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    
    final weeklySessions = sessions.where((s) => s.timestamp.isAfter(oneWeekAgo) && s.type == SessionType.focus).toList();
    final totalFocusSeconds = weeklySessions.fold(0, (sum, s) => sum + s.durationSeconds);
    
    // Group by day for trend (7 days)
    final trend = List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      return sessions
          .where((s) => 
            s.timestamp.year == day.year && 
            s.timestamp.month == day.month && 
            s.timestamp.day == day.day && 
            s.type == SessionType.focus)
          .fold(0.0, (sum, s) => sum + (s.durationSeconds / 60));
    });

    // Best day
    final dayMap = <int, int>{};
    for (var s in weeklySessions) {
      final day = s.timestamp.weekday;
      dayMap[day] = (dayMap[day] ?? 0) + s.durationSeconds;
    }
    int bestDay = 1;
    int maxSeconds = 0;
    dayMap.forEach((k, v) {
      if (v > maxSeconds) {
        maxSeconds = v;
        bestDay = k;
      }
    });

    // Tag stats
    final tagMap = <String, int>{};
    for (var s in sessions) {
      if (s.tag != null) tagMap[s.tag!] = (tagMap[s.tag!] ?? 0) + 1;
    }
    String? topTag;
    int maxTagCount = 0;
    tagMap.forEach((k, v) {
      if (v > maxTagCount) {
        maxTagCount = v;
        topTag = k;
      }
    });

    return InsightStats(
      totalWeeklyFocusMinutes: totalFocusSeconds ~/ 60,
      avgSessionMinutes: weeklySessions.isEmpty ? 0 : (totalFocusSeconds ~/ 60) ~/ weeklySessions.length,
      bestDayName: weeklySessions.isEmpty ? 'None' : DateFormat('EEEE').format(DateTime(2024, 1, bestDay)), // Generic date for day name
      weeklyTrend: trend,
      totalSessions: sessions.length,
      uniqueTasks: sessions.map((s) => s.taskName).toSet().length,
      mostUsedTag: topTag,
      focusToBreakRatio: sessions.isEmpty ? 0 : ((sessions.where((s) => s.type == SessionType.focus).length / sessions.length) * 100).toInt(),
    );
  }
}

class InsightStats {
  final int totalWeeklyFocusMinutes;
  final int avgSessionMinutes;
  final String bestDayName;
  final List<double> weeklyTrend;
  final int totalSessions;
  final int uniqueTasks;
  final String? mostUsedTag;
  final int focusToBreakRatio;

  InsightStats({
    required this.totalWeeklyFocusMinutes,
    required this.avgSessionMinutes,
    required this.bestDayName,
    required this.weeklyTrend,
    required this.totalSessions,
    required this.uniqueTasks,
    required this.mostUsedTag,
    required this.focusToBreakRatio,
  });
}

class _StatDetail extends StatelessWidget {
  final String label;
  final String value;
  const _StatDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const Spacer(),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
