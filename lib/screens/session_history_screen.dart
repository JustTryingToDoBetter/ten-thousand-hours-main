import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_provider.dart';
import '../models/skill.dart';
import './session_details_screen.dart';

class SessionHistoryScreen extends ConsumerStatefulWidget {
  const SessionHistoryScreen({super.key});

  @override
  ConsumerState<SessionHistoryScreen> createState() => _SessionHistoryScreenState();
}

class _SessionHistoryScreenState extends ConsumerState<SessionHistoryScreen> {
  String? _filterSkillId; // null means "All Skills"

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final allSessions = dashboardState.recentSessions;
    final skills = dashboardState.skills;
    
    // Filter sessions by selected skill
    final sessions = _filterSkillId == null
        ? allSessions
        : allSessions.where((s) => s.skillId == _filterSkillId).toList();
    
    final dateFormat = DateFormat('MMM d, y');
    final timeFormat = DateFormat('h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: Text('History', style: GoogleFonts.poppins()),
        backgroundColor: Theme.of(context).colorScheme.background,
        actions: [
          if (skills.length > 1)
            PopupMenuButton<String?>(
              icon: const Icon(Icons.filter_list),
              tooltip: 'Filter by skill',
              onSelected: (skillId) {
                setState(() {
                  _filterSkillId = skillId;
                });
              },
              itemBuilder: (context) {
                return [
                  PopupMenuItem<String?>(
                    value: null,
                    child: Row(
                      children: [
                        const Icon(Icons.all_inclusive, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          'All Skills',
                          style: GoogleFonts.poppins(
                            fontWeight: _filterSkillId == null ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        const Spacer(),
                        if (_filterSkillId == null)
                          Icon(
                            Icons.check,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  ...skills.map((skill) {
                    final isSelected = _filterSkillId == skill.id;
                    return PopupMenuItem<String?>(
                      value: skill.id,
                      child: Row(
                        children: [
                          Text(skill.emoji ?? '🎯', style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Text(
                            skill.name,
                            style: GoogleFonts.poppins(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ];
              },
            ),
        ],
      ),
      body: sessions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _filterSkillId == null ? Icons.history : Icons.filter_list_off,
                    size: 64,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _filterSkillId == null
                        ? 'No sessions yet.\nTime to practice!'
                        : 'No sessions for this skill yet.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white54,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                final skill = _getSkillById(skills, session.skillId);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: Theme.of(context).colorScheme.surface,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SessionDetailsScreen(session: session),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Skill indicator
                          if (skill != null)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Color(skill.colorValue).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  skill.emoji ?? '🎯',
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                          const SizedBox(width: 16),
                          
                          // Session info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      session.formattedDuration,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    if (skill != null && skills.length > 1) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        '• ${skill.name}',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${dateFormat.format(session.date)} at ${timeFormat.format(session.date)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Colors.white54,
                                  ),
                                ),
                                if (session.notes.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    session.notes,
                                    style: GoogleFonts.inter(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          
                          // Arrow indicator
                          Icon(
                            Icons.chevron_right,
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Skill? _getSkillById(List<Skill> skills, String skillId) {
    try {
      return skills.firstWhere((s) => s.id == skillId);
    } catch (e) {
      return null;
    }
  }
}