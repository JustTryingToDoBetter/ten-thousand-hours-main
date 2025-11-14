import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MilestoneCard extends StatelessWidget {
  final double nextMilestone;
  final double hoursToGo;
  final double progress; // 0.0 to 1.0 (relative to the current 100h block)

  const MilestoneCard({
    super.key,
    required this.nextMilestone,
    required this.hoursToGo,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Next Milestone',
                style: GoogleFonts.inter(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${nextMilestone.toInt()} Hours',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.black26,
            color: colorScheme.secondary, // Neon purple for this bar
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Text(
            '${hoursToGo.toStringAsFixed(1)} hours to go!',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}