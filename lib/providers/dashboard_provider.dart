import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import '../models/skill.dart';

// Updated State for multi-skill support
class DashboardState {
  final List<Skill> skills;
  final String? activeSkillId;
  final List<Session> recentSessions;
  final bool isLoading;

  // Get the currently selected skill
  Skill? get activeSkill {
    if (activeSkillId == null) return null;
    try {
      return skills.firstWhere((skill) => skill.id == activeSkillId);
    } catch (e) {
      return null;
    }
  }

  // Get sessions for the active skill
  List<Session> get activeSkillSessions {
    if (activeSkillId == null) return [];
    return recentSessions.where((session) => session.skillId == activeSkillId).toList();
  }

  // Calculate total hours across all skills
  double get totalHours {
    return skills.fold(0.0, (sum, skill) => sum + skill.totalHours);
  }

  // Calculate next milestone for active skill
  double get nextMilestone {
    final activeHours = activeSkill?.totalHours ?? 0;
    return ((activeHours / 1000).ceil() * 1000) + 1000;
  }

  double get hoursToNextMilestone {
    final activeHours = activeSkill?.totalHours ?? 0;
    return nextMilestone - activeHours;
  }

  double get progressToNextMilestone {
    final activeHours = activeSkill?.totalHours ?? 0;
    return activeHours / nextMilestone;
  }

  DashboardState({
    required this.skills,
    this.activeSkillId,
    required this.recentSessions,
    this.isLoading = false,
  });
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(DashboardState(skills: [], recentSessions: [], isLoading: true)) {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load skills
    final String? skillsString = prefs.getString('skills');
    List<Skill> loadedSkills = [];
    if (skillsString != null) {
      final List<dynamic> decoded = jsonDecode(skillsString);
      loadedSkills = decoded.map((json) => Skill.fromJson(json)).toList();
    } else {
      // Migration: Check if old data exists (single-skill mode)
      final double? oldTotalHours = prefs.getDouble('totalHours');
      if (oldTotalHours != null && oldTotalHours > 0) {
        // Create a default skill from old data
        final defaultSkill = Skill(
          id: const Uuid().v4(),
          name: 'My Skill',
          category: 'General',
          emoji: '🎯',
          colorValue: 0xFF00BCD4, // Cyan
          totalHours: oldTotalHours,
          createdAt: DateTime.now(),
        );
        loadedSkills = [defaultSkill];
        
        // Save migrated data
        await prefs.setString('skills', jsonEncode([defaultSkill.toJson()]));
        await prefs.remove('totalHours'); // Clean up old key
      }
    }
    
    // Load sessions
    final String? sessionsString = prefs.getString('sessions');
    List<Session> loadedSessions = [];
    if (sessionsString != null) {
      final List<dynamic> decoded = jsonDecode(sessionsString);
      loadedSessions = decoded.map((json) => Session.fromJson(json)).toList();
    }
    
    // Migration: Update old sessions without skillId
    bool needsMigration = false;
    for (var session in loadedSessions) {
      if (session.skillId.isEmpty && loadedSkills.isNotEmpty) {
        needsMigration = true;
        break;
      }
    }
    
    if (needsMigration && loadedSkills.isNotEmpty) {
      // Assign all old sessions to the first skill
      final defaultSkillId = loadedSkills.first.id;
      loadedSessions = loadedSessions.map((session) {
        if (session.skillId.isEmpty) {
          return Session(
            id: session.id,
            skillId: defaultSkillId,
            date: session.date,
            durationHours: session.durationHours,
            notes: session.notes,
          );
        }
        return session;
      }).toList();
      
      // Save migrated sessions
      await prefs.setString('sessions', jsonEncode(loadedSessions.map((s) => s.toJson()).toList()));
    }
    
    // Load active skill ID (defaults to first skill if available)
    final String? savedActiveSkillId = prefs.getString('activeSkillId');
    String? activeSkillId = savedActiveSkillId;
    if (activeSkillId == null && loadedSkills.isNotEmpty) {
      activeSkillId = loadedSkills.first.id;
    }

    state = DashboardState(
      skills: loadedSkills,
      activeSkillId: activeSkillId,
      recentSessions: loadedSessions,
      isLoading: false,
    );
  }

  // Add a new skill
  Future<void> addSkill(String name, String category, String emoji, int colorValue) async {
    final newSkill = Skill(
      id: const Uuid().v4(),
      name: name,
      category: category,
      emoji: emoji,
      colorValue: colorValue,
      totalHours: 0,
      createdAt: DateTime.now(),
    );

    final updatedSkills = [...state.skills, newSkill];
    
    // If this is the first skill, make it active
    final newActiveSkillId = state.skills.isEmpty ? newSkill.id : state.activeSkillId;

    state = DashboardState(
      skills: updatedSkills,
      activeSkillId: newActiveSkillId,
      recentSessions: state.recentSessions,
      isLoading: false,
    );

    await _saveSkills(updatedSkills);
    if (newActiveSkillId != state.activeSkillId) {
      await _saveActiveSkillId(newActiveSkillId!);
    }
  }

  // Set the active skill
  Future<void> setActiveSkill(String skillId) async {
    state = DashboardState(
      skills: state.skills,
      activeSkillId: skillId,
      recentSessions: state.recentSessions,
      isLoading: false,
    );
    await _saveActiveSkillId(skillId);
  }

  // Log a session for the active skill
  Future<void> logSession(double duration, String notes) async {
    if (state.activeSkillId == null) {
      // No active skill - cannot log session
      return;
    }

    final newSession = Session(
      id: const Uuid().v4(),
      skillId: state.activeSkillId!,
      date: DateTime.now(),
      durationHours: duration,
      notes: notes,
    );

    // Update the active skill's total hours
    final updatedSkills = state.skills.map((skill) {
      if (skill.id == state.activeSkillId) {
        return skill.copyWith(totalHours: skill.totalHours + duration);
      }
      return skill;
    }).toList();

    // Add session to the beginning of the list
    final updatedSessions = [newSession, ...state.recentSessions];

    state = DashboardState(
      skills: updatedSkills,
      activeSkillId: state.activeSkillId,
      recentSessions: updatedSessions,
      isLoading: false,
    );

    await _saveSkills(updatedSkills);
    await _saveSessions(updatedSessions);
  }

  // Update an existing session
  Future<void> updateSession(String sessionId, double newDuration, String newNotes) async {
    // Find the session to update
    final sessionIndex = state.recentSessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return; // Session not found

    final oldSession = state.recentSessions[sessionIndex];
    final durationDifference = newDuration - oldSession.durationHours;

    // Create updated session
    final updatedSession = Session(
      id: oldSession.id,
      skillId: oldSession.skillId,
      date: oldSession.date,
      durationHours: newDuration,
      notes: newNotes,
    );

    // Update sessions list
    final updatedSessions = List<Session>.from(state.recentSessions);
    updatedSessions[sessionIndex] = updatedSession;

    // Update the skill's total hours
    final updatedSkills = state.skills.map((skill) {
      if (skill.id == oldSession.skillId) {
        return skill.copyWith(totalHours: skill.totalHours + durationDifference);
      }
      return skill;
    }).toList();

    state = DashboardState(
      skills: updatedSkills,
      activeSkillId: state.activeSkillId,
      recentSessions: updatedSessions,
      isLoading: false,
    );

    await _saveSkills(updatedSkills);
    await _saveSessions(updatedSessions);
  }

  // Delete a session
  Future<void> deleteSession(String sessionId) async {
    // Find the session to delete
    final session = state.recentSessions.firstWhere(
      (s) => s.id == sessionId,
      orElse: () => throw Exception('Session not found'),
    );

    // Remove session from list
    final updatedSessions = state.recentSessions.where((s) => s.id != sessionId).toList();

    // Subtract hours from the skill
    final updatedSkills = state.skills.map((skill) {
      if (skill.id == session.skillId) {
        return skill.copyWith(
          totalHours: (skill.totalHours - session.durationHours).clamp(0.0, double.infinity),
        );
      }
      return skill;
    }).toList();

    state = DashboardState(
      skills: updatedSkills,
      activeSkillId: state.activeSkillId,
      recentSessions: updatedSessions,
      isLoading: false,
    );

    await _saveSkills(updatedSkills);
    await _saveSessions(updatedSessions);
  }

  Future<void> _saveSkills(List<Skill> skills) async {
    final prefs = await SharedPreferences.getInstance();
    final skillsJson = skills.map((s) => s.toJson()).toList();
    await prefs.setString('skills', jsonEncode(skillsJson));
  }

  Future<void> _saveSessions(List<Session> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = sessions.map((s) => s.toJson()).toList();
    await prefs.setString('sessions', jsonEncode(sessionsJson));
  }

  Future<void> _saveActiveSkillId(String skillId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('activeSkillId', skillId);
  }

  Future<void> _saveData(double total, List<Session> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('totalHours', total);
    
    // Convert list of Session objects -> list of Maps -> JSON string
    final sessionsJson = sessions.map((s) => s.toJson()).toList();
    await prefs.setString('sessions', jsonEncode(sessionsJson));
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});