import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class GenderScreen extends StatelessWidget {
  const GenderScreen({super.key});

  void _selectGender(BuildContext context, String gender) async {
    await StorageService.i.setGender(gender);
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'KARAKTERİNİ SEÇ',
                style: GoogleFonts.bebasNeue(
                  fontSize: 48,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2),
              
              const SizedBox(height: 16),
              
              const Text(
                'Avatarını ve tarzını belirlemek için bir seçim yap.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 16,
                ),
              ).animate(delay: 200.ms).fadeIn(duration: 600.ms),
              
              const SizedBox(height: 60),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GenderCard(
                    icon: Icons.face_4_rounded,
                    title: 'KADIN',
                    color: Colors.pinkAccent,
                    onTap: () => _selectGender(context, 'female'),
                  ).animate(delay: 400.ms).fadeIn().slideX(begin: -0.5),
                  
                  const SizedBox(width: 24),
                  
                  _GenderCard(
                    icon: Icons.face_6_rounded,
                    title: 'ERKEK',
                    color: Colors.blueAccent,
                    onTap: () => _selectGender(context, 'male'),
                  ).animate(delay: 400.ms).fadeIn().slideX(begin: 0.5),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _GenderCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: color),
            const SizedBox(height: 24),
            Text(
              title,
              style: GoogleFonts.bebasNeue(
                fontSize: 28,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
