import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/dashboard_provider.dart';
import '../models/session.dart';
import '../models/skill.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedTimeRange = 7; // Days: 7, 30, 90, 365

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Analytics', style: GoogleFonts.poppins()),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.date_range),
            tooltip: 'Time range',
            onSelected: (days) {
              setState(() {
                _selectedTimeRange = days;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 7, child: Text('Last 7 days')),
              const PopupMenuItem(value: 30, child: Text('Last 30 days')),
              const PopupMenuItem(value: 90, child: Text('Last 90 days')),
              const PopupMenuItem(value: 365, child: Text('Last year')),
              const PopupMenuItem(value: -1, child: Text('All time')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Stats
            _buildSummaryStats(dashboardState),
            
            const SizedBox(height: 32),

            // Weekly Progress Chart
            _buildSectionTitle('Weekly Progress', Icons.trending_up),
            const SizedBox(height: 16),
            _buildWeeklyChart(dashboardState.recentSessions, theme),

            const SizedBox(height: 32),

            // Skill Distribution
            _buildSectionTitle('Skill Distribution', Icons.pie_chart),
            const SizedBox(height: 16),
            _buildSkillDistribution(dashboardState.skills, theme),

            const SizedBox(height: 32),

            // Time Patterns
            _buildSectionTitle('Practice Patterns', Icons.access_time),
            const SizedBox(height: 16),
            _buildTimePatterns(dashboardState.recentSessions),

            const SizedBox(height: 32),

            // Session Stats
            _buildSectionTitle('Session Statistics', Icons.analytics),
            const SizedBox(height: 16),
            _buildSessionStats(dashboardState.recentSessions),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryStats(DashboardState dashboardState) {
    final filteredSessions = _getFilteredSessions(dashboardState.recentSessions);
    final totalHours = filteredSessions.fold<double>(
      0.0,
      (sum, session) => sum + session.durationHours,
    );
    final avgSession = filteredSessions.isEmpty
        ? 0.0
        : totalHours / filteredSessions.length;
    
    final streak = _calculateStreak(dashboardState.recentSessions);

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Hours',
            totalHours.toStringAsFixed(1),
            Icons.timer,
            Colors.cyan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Sessions',
            filteredSessions.length.toString(),
            Icons.event,
            Colors.purple,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Avg/Session',
            '${avgSession.toStringAsFixed(1)}h',
            Icons.show_chart,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Streak',
            '$streak days',
            Icons.local_fire_department,
            Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(List<Session> sessions, ThemeData theme) {
    final chartData = _getWeeklyChartData(sessions);
    
    if (chartData.isEmpty) {
      return _buildEmptyState('No data for this time period');
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: chartData.map((e) => e.hours).reduce((a, b) => a > b ? a : b) * 1.2,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < chartData.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        chartData[value.toInt()].label,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}h',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: chartData.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.hours,
                  color: theme.colorScheme.primary,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSkillDistribution(List<Skill> skills, ThemeData theme) {
    if (skills.isEmpty) {
      return _buildEmptyState('No skills to show');
    }

    final totalHours = skills.fold<double>(0.0, (sum, skill) => sum + skill.totalHours);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: skills.map((skill) {
          final percentage = totalHours > 0 ? (skill.totalHours / totalHours * 100) : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(skill.emoji ?? '🎯', style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          skill.name,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(
                      '${skill.totalHours.toStringAsFixed(1)}h (${percentage.toStringAsFixed(1)}%)',
                      style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    color: Color(skill.colorValue),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTimePatterns(List<Session> sessions) {
    final hourlyData = _getHourlyDistribution(sessions);
    final dayOfWeekData = _getDayOfWeekDistribution(sessions);

    return Column(
      children: [
        // Best practice time
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Most Productive Time',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTimePatternItem(
                    'Hour of Day',
                    hourlyData.isEmpty ? 'N/A' : _formatHour(hourlyData.entries.first.key),
                    Icons.schedule,
                  ),
                  _buildTimePatternItem(
                    'Day of Week',
                    dayOfWeekData.isEmpty ? 'N/A' : _getDayName(dayOfWeekData.entries.first.key),
                    Icons.calendar_today,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimePatternItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionStats(List<Session> sessions) {
    final filteredSessions = _getFilteredSessions(sessions);
    
    if (filteredSessions.isEmpty) {
      return _buildEmptyState('No sessions in this period');
    }

    final totalHours = filteredSessions.fold<double>(0.0, (sum, s) => sum + s.durationHours);
    final avgDuration = totalHours / filteredSessions.length;
    final longestSession = filteredSessions.map((s) => s.durationHours).reduce((a, b) => a > b ? a : b);
    final shortestSession = filteredSessions.map((s) => s.durationHours).reduce((a, b) => a < b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildStatRow('Average Duration', '${avgDuration.toStringAsFixed(2)} hours'),
          const Divider(height: 24),
          _buildStatRow('Longest Session', '${longestSession.toStringAsFixed(2)} hours'),
          const Divider(height: 24),
          _buildStatRow('Shortest Session', '${shortestSession.toStringAsFixed(2)} hours'),
          const Divider(height: 24),
          _buildStatRow('Total Sessions', filteredSessions.length.toString()),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          message,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.5),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // Helper methods for data processing

  List<Session> _getFilteredSessions(List<Session> sessions) {
    if (_selectedTimeRange == -1) return sessions;
    
    final cutoffDate = DateTime.now().subtract(Duration(days: _selectedTimeRange));
    return sessions.where((s) => s.date.isAfter(cutoffDate)).toList();
  }

  List<ChartData> _getWeeklyChartData(List<Session> sessions) {
    final filtered = _getFilteredSessions(sessions);
    final days = _selectedTimeRange == -1 ? 7 : (_selectedTimeRange > 7 ? 7 : _selectedTimeRange);
    
    final Map<int, double> dailyHours = {};
    for (int i = days - 1; i >= 0; i--) {
      dailyHours[i] = 0.0;
    }

    for (var session in filtered) {
      final daysAgo = DateTime.now().difference(session.date).inDays;
      if (daysAgo < days) {
        dailyHours[daysAgo] = (dailyHours[daysAgo] ?? 0) + session.durationHours;
      }
    }

    return dailyHours.entries.map((e) {
      final date = DateTime.now().subtract(Duration(days: e.key));
      return ChartData(
        label: _getDayLabel(date),
        hours: e.value,
      );
    }).toList().reversed.toList();
  }

  String _getDayLabel(DateTime date) {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[(date.weekday - 1) % 7];
  }

  Map<int, double> _getHourlyDistribution(List<Session> sessions) {
    final filtered = _getFilteredSessions(sessions);
    final Map<int, double> hourlyData = {};
    
    for (var session in filtered) {
      final hour = session.date.hour;
      hourlyData[hour] = (hourlyData[hour] ?? 0) + session.durationHours;
    }

    final sorted = hourlyData.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  Map<int, double> _getDayOfWeekDistribution(List<Session> sessions) {
    final filtered = _getFilteredSessions(sessions);
    final Map<int, double> dayData = {};
    
    for (var session in filtered) {
      final day = session.date.weekday;
      dayData[day] = (dayData[day] ?? 0) + session.durationHours;
    }

    final sorted = dayData.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  String _formatHour(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }

  String _getDayName(int weekday) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  int _calculateStreak(List<Session> sessions) {
    if (sessions.isEmpty) return 0;

    final sortedDates = sessions.map((s) => DateTime(s.date.year, s.date.month, s.date.day)).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime expectedDate = DateTime.now();
    expectedDate = DateTime(expectedDate.year, expectedDate.month, expectedDate.day);

    for (var date in sortedDates) {
      if (date.isAtSameMomentAs(expectedDate) || date.isAtSameMomentAs(expectedDate.subtract(const Duration(days: 1)))) {
        streak++;
        expectedDate = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }
}

class ChartData {
  final String label;
  final double hours;

  ChartData({required this.label, required this.hours});
}
