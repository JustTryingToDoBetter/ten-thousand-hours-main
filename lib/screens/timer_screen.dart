import 'dart:async'; // Required for the Timer
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '.'

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  // --- State Variables ---
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;
  
  // Controller for the notes text field
  final TextEditingController _notesController = TextEditingController();

  // --- Timer Logic ---
  void _toggleTimer() {
    if (_isRunning) {
      // Stop the timer
      _timer?.cancel();
    } else {
      // Start the timer
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _elapsed = _elapsed + const Duration(seconds: 1);
        });
      });
    }
    
    // Update the running state
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _elapsed = Duration.zero;
    });
  }

  void _logSession() {
    if (_isRunning || _elapsed == Duration.zero) return; // Safety check

    final double hoursLogged = _elapsed.inSeconds / 3600.0;
    final String notes = _notesController.text;

    // --- MOCK LOGIC ---
    // For tonight's demo, we just print to the console.
    // In the next step, this is where we'd call:
    // ref.read(firestoreServiceProvider).logSession(hours: hoursLogged, notes: notes);
    
    print('--- SESSION LOGGED ---');
    print('Hours: ${hoursLogged.toStringAsFixed(2)}');
    print('Notes: $notes');
    print('----------------------');

    // Go back to the dashboard
    Navigator.of(context).pop();
  }

  // --- Clean up ---
  @override
  void dispose() {
    _timer?.cancel(); // Always cancel timers to prevent memory leaks
    _notesController.dispose();
    super.dispose();
  }

  // Helper function to format 00:00:00
  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Practice Session'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timer Display
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _formatDuration(_elapsed),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Timer Controls (Start/Stop and Reset)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // The main Start/Stop toggle button
                ElevatedButton.icon(
                  onPressed: _toggleTimer,
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'Pause' : 'Start'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    backgroundColor: _isRunning
                        ? Colors.orange // Pause button
                        : Theme.of(context).colorScheme.primary, // Start button
                  ),
                ),
                const SizedBox(width: 16),
                
                // Reset Button
                IconButton(
                  onPressed: _isRunning ? null : _resetTimer, // Disable if running
                  icon: const Icon(Icons.refresh),
                  iconSize: 30,
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Notes Section
            Text(
              'Session Notes',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'What did you focus on? Any breakthroughs?',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Main "Log Session" Button
            ElevatedButton(
              // Disable button if timer is running OR if no time has passed
              onPressed: (_isRunning || _elapsed == Duration.zero) ? null : _logSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9A4CFF), // Neon Purple
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              child: const Text('Log Session'),
            ),
          ],
        ),
      ),
    );
  }