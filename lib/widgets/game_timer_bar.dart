import 'package:flutter/material.dart';

class GameTimerBar extends StatelessWidget {
  final int remainingSeconds;   // GamesMenu'dan iletilen kalan süre
  const GameTimerBar({super.key, required this.remainingSeconds});

  static const _total = 5 * 60;

  @override
  Widget build(BuildContext ctx) {
    final pct = remainingSeconds / _total;
    final color = pct > 0.4
        ? Colors.greenAccent
        : pct > 0.15
            ? Colors.orange
            : Colors.redAccent;
    final m = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds % 60).toString().padLeft(2, '0');
    return Column(children: [
      LinearProgressIndicator(
        value: pct.clamp(0.0, 1.0),
        backgroundColor: const Color(0xFF1E1E2E),
        color: color,
        minHeight: 6,
        borderRadius: BorderRadius.circular(4),
      ),
      const SizedBox(height: 4),
      Text('$m:$s kaldı',
        style: TextStyle(color: color, fontSize: 11,
          fontWeight: FontWeight.bold)),
    ]);
  }
}
