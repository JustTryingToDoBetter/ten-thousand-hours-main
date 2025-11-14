import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // Add intl: ^0.18.1 to pubspec for date formatting
import '../providers/dashboard_provider.dart';

class SessionHistoryScreen extends ConsumerWidget {
  const SessionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(dashboardProvider).recentSessions;
    final dateFormat = DateFormat('MMM d, y - h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Theme.of(context).colorScheme.background,
      ),
      body: sessions.isEmpty
          ? Center(
              child: Text(
                'No sessions yet.\nTime to practice!',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      '${session.durationHours.toStringAsFixed(1)} Hours',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(session.date),
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.white54),
                        ),
                        if (session.notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            session.notes,
                            style: GoogleFonts.inter(color: Colors.white70),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}