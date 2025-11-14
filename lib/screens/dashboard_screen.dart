

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // <-- ADD THIS
import 'package:google_fonts/google_fonts.dart';
import '../widgets/neon_progress_arc.dart';
import './timer_screen.dart';
import './add_skill_screen.dart';
import './analytics_screen.dart';
import '../providers/dashboard_provider.dart'; // <-- ADD THIS
import '../screens/session_history_screen.dart'; // <-- ADD THIS
import '../widgets/milestone_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {

  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final dashboardState = ref.watch(dashboardProvider);

    if (dashboardState.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final activeSkill = dashboardState.activeSkill;
    final double totalHours = activeSkill?.totalHours ?? 0;
    final double progress = totalHours / 10000.0;

    // --- MOCK DATA ---
    const String userEmail = "demo@next10k.com";
    const int streak = 12; // Our mock streak
    // --- END MOCK DATA ---

    return Scaffold(
      floatingActionButton: dashboardState.skills.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showAddSkillDialog(context),
              tooltip: 'Add Skill',
              child: const Icon(Icons.add),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Text(
              'Welcome Back,',
              style: textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.normal,
                color: Colors.white.withOpacity(0.7)
              ),
            ),
            Text(
              userEmail, // From our mock data
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),

            // Skill Selector Section
            _buildSkillSelector(context, dashboardState),
            
            const SizedBox(height: 32),

            // Show content only if there's an active skill
            if (activeSkill != null) ...[
              // The "Wow" Factor - this widget works perfectly with our mock 'progress'
              NeonProgressArc(progress: progress),
              
              const SizedBox(height: 40),

              // Stats Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn('Total Hours', totalHours.toStringAsFixed(1)),
                  _buildStatColumn('Current Streak', '$streak Days'),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.bar_chart),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                          );
                        },
                        tooltip: 'Analytics',
                      ),
                      IconButton(
                        icon: const Icon(Icons.history),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SessionHistoryScreen()),
                          );
                        },
                        tooltip: 'History',
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 40),
              
              // Milestone Progress Card
              MilestoneCard(
                nextMilestone: dashboardState.nextMilestone,
                hoursToGo: dashboardState.hoursToNextMilestone,
                progress: dashboardState.progressToNextMilestone,
              ),

              const SizedBox(height: 24),
              
              // Motivational Quote
              _buildMotivationalQuote(context),

              const SizedBox(height: 40),

              // Main Call to Action
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TimerScreen()),
                  );
                },
                child: const Text('Start Practice Session'),
              ),
            ] else ...[
              // No skills yet - show onboarding
              _buildEmptyState(context),
            ],
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets (No changes needed) ---

  Widget _buildSkillSelector(BuildContext context, DashboardState dashboardState) {
    if (dashboardState.skills.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add_circle_outline,
              color: Theme.of(context).colorScheme.primary,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No skills yet',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Add your first skill to start tracking',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final activeSkill = dashboardState.activeSkill;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(activeSkill?.colorValue ?? 0xFF00BCD4).withOpacity(0.2),
            Color(activeSkill?.colorValue ?? 0xFF00BCD4).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(activeSkill?.colorValue ?? 0xFF00BCD4).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Color(activeSkill?.colorValue ?? 0xFF00BCD4).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                activeSkill?.emoji ?? '🎯',
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeSkill?.name ?? 'Select a skill',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  activeSkill?.category ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          if (dashboardState.skills.length > 1)
            PopupMenuButton<String>(
              icon: const Icon(Icons.swap_horiz, size: 28),
              tooltip: 'Switch skill',
              onSelected: (skillId) {
                ref.read(dashboardProvider.notifier).setActiveSkill(skillId);
              },
              itemBuilder: (context) {
                return dashboardState.skills.map((skill) {
                  final isActive = skill.id == dashboardState.activeSkillId;
                  return PopupMenuItem<String>(
                    value: skill.id,
                    child: Row(
                      children: [
                        Text(
                          skill.emoji ?? '🎯',
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.name,
                                style: GoogleFonts.poppins(
                                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                              Text(
                                '${skill.formattedHours} • ${skill.category}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isActive)
                          Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                      ],
                    ),
                  );
                }).toList();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.workspaces_outlined,
            size: 120,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'Start Your Journey',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Add your first skill to begin tracking your progress towards mastery',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              _showAddSkillDialog(context);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Your First Skill'),
          ),
        ],
      ),
    );
  }

  void _showAddSkillDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddSkillScreen()),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }
  
  Widget _buildMotivationalQuote(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '"The journey of 10,000 hours begins with a single session."',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: Colors.white.withOpacity(0.9)
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '— The Founders',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}