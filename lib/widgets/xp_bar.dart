import 'package:flutter/material.dart';
import '../services/xp_service.dart';

class XPBar extends StatelessWidget {
  final int totalXP;
  const XPBar({super.key, required this.totalXP});

  @override
  Widget build(BuildContext context) {
    final level = XPService.i.getLevel(totalXP);
    final currentLevelXP = XPService.i.getCurrentLevelXP(totalXP);
    final nextLevelXP = XPService.i.getRequiredXPForNextLevel(totalXP);
    final percent = currentLevelXP / nextLevelXP;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lv.$level',
                style: const TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                '$currentLevelXP / $nextLevelXP XP',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percent.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            color: const Color(0xFFFF6B35),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
