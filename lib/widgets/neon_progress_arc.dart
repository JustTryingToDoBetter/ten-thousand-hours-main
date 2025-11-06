import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';

class NeonProgressArc extends StatelessWidget {
  final double progress; // A value between 0.0 and 1.0

  const NeonProgressArc({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Theme.of(context).colorScheme.secondary, // Neon Purple
      Theme.of(context).colorScheme.primary,   // Neon Cyan
    ];

    return SizedBox(
      width: 250,
      height: 250,
      child: CustomPaint(
        painter: _ArcPainter(
          progress: progress,
          gradientColors: colors,
        ),
        child: Center(
          child: Text(
            '${(progress * 100).toStringAsFixed(1)}%',
            style: GoogleFonts.poppins(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final List<Color> gradientColors;

  _ArcPainter({required this.progress, required this.gradientColors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2);
    const startAngle = -math.pi / 2; // Start from the top
    final sweepAngle = (math.pi * 2) * progress;
    const strokeWidth = 18.0;

    // 1. Background Arc (the track)
    final backgroundPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
        rect, startAngle, math.pi * 2, false, backgroundPaint);

    // 2. Foreground (Progress) Arc
    final foregroundPaint = Paint()
      ..shader = SweepGradient(
        colors: gradientColors,
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        tileMode: TileMode.repeated,
        transform: GradientRotation(startAngle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round; // Rounded ends

    canvas.drawArc(
        rect, startAngle, sweepAngle, false, foregroundPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ArcPainter && oldDelegate.progress != progress;
  }
}