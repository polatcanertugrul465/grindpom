import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';

class TimerRing extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isBreak;
  final bool isRunning;

  const TimerRing({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.isBreak,
    required this.isRunning,
  });

  String get _timeStr {
    final m = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    double percent = remainingSeconds / totalSeconds;
    if (percent < 0) percent = 0;
    if (percent > 1) percent = 1;

    final color = isBreak ? Colors.greenAccent : const Color(0xFFFF6B35);

    return CircularPercentIndicator(
      radius: 120.0,
      lineWidth: 12.0,
      percent: percent,
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: const Color(0xFF1E1E2E),
      progressColor: color,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isBreak ? 'MOLA' : 'ODAK',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _timeStr,
            style: GoogleFonts.spaceMono(
              fontSize: 48,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
