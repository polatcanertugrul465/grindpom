import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:google_fonts/google_fonts.dart';

class ZenScreen extends StatefulWidget {
  final int remainingSeconds;
  final bool isBreak;
  final VoidCallback onExit;

  const ZenScreen({
    super.key,
    required this.remainingSeconds,
    required this.isBreak,
    required this.onExit,
  });

  @override
  State<ZenScreen> createState() => _ZenScreenState();
}

class _ZenScreenState extends State<ZenScreen> {
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _seconds = widget.remainingSeconds;
    // Tam ekran + ekranı uyanık tut
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();
    super.dispose();
  }

  String get _timeStr {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.onExit,     // Uzun basınca çık
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            // Durum etiketi
            Text(
              widget.isBreak ? '☕  MOLA' : '🧘  ZEN MODU',
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 24),

            // Büyük saat
            Text(_timeStr,
              style: GoogleFonts.spaceMono(
                fontSize: 80,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),

            const SizedBox(height: 40),

            const Text(
              'Çıkmak için uzun bas',
              style: TextStyle(color: Colors.white24, fontSize: 12),
            ),

          ]),
        ),
      ),
    );
  }
}
