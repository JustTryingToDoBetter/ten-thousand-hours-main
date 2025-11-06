import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// We still need our custom arc widget
import '../widgets/neon_progress_arc.dart'; 
import 'timer_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // <-- ADD THIS
import 'package:next_10000_hours/providers/dashboard_provider.dart'; // <-- ADD THIS

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // --- MOCK DATA ---
    // Instead of fetching from Firestore, we just define our data here.
    const String userEmail = "demo@next10k.com";
    const double totalHours = 150.5; // Our mock hours
    const int streak = 12; // Our mock streak
    
    // Calculate progress based on our mock hours
    const double progress = totalHours / 10000.0;
    // --- END MOCK DATA ---

    return Scaffold(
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
            const SizedBox(height: 40),

            // The "Wow" Factor - this widget works perfectly with our mock 'progress'
            NeonProgressArc(progress: progress),
            
            const SizedBox(height: 40),

            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn('Total Hours', totalHours.toStringAsFixed(1)),
                _buildStatColumn('Current Streak', '$streak Days'),
              ],
            ),

            const SizedBox(height: 40),
            
            // Motivational Quote
            _buildMotivationalQuote(context),

            const SizedBox(height: 40),

            // Main Call to Action
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to TimerScreen
                // We'll build this screen next
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TimerScreen()),
                );
              },
              child: const Text('Start Practice Session'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets (No changes needed) ---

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