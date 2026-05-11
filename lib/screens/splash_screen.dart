import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gender_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    final p = await SharedPreferences.getInstance();
    final gender = p.getString('gender');
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => gender == null
          ? const GenderScreen()
          : const HomeScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          // Turuncu parlayan kronometre logosu
          Container(
            width: 110, height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF6B35),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B35).withValues(alpha: 0.55),
                  blurRadius: 48, spreadRadius: 12),
              ],
            ),
            child: const Icon(Icons.timer_rounded,
              size: 58, color: Colors.white),
          )
          .animate()
          .scale(begin: const Offset(0.6, 0.6), duration: 700.ms,
                 curve: Curves.elasticOut)
          .fadeIn(duration: 500.ms),

          const SizedBox(height: 32),

          // GRINDPOM
          Text('GRINDPOM',
            style: GoogleFonts.bebasNeue(
              fontSize: 52,
              color: Colors.white,
              letterSpacing: 8,
            ),
          )
          .animate(delay: 400.ms)
          .fadeIn(duration: 600.ms)
          .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 10),

          // Slogan
          const Text('Grind. Level Up. Repeat.',
            style: TextStyle(
              color: Color(0xFFFF6B35),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          )
          .animate(delay: 700.ms)
          .fadeIn(duration: 600.ms),

        ]),
      ),
    );
  }
}
