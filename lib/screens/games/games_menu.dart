import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/storage_service.dart';
import 'word_match_game.dart';
import 'memory_game.dart';
import 'math_blitz_game.dart';
import 'bubble_pop_game.dart';
import 'word_chain_game.dart';

class GamesMenu extends StatefulWidget {
  const GamesMenu({super.key});
  @override
  State<GamesMenu> createState() => _GamesMenuState();
}

class _GamesMenuState extends State<GamesMenu> {
  // ── Tek global sayaç: 5 dakika, GamesMenu açılınca başlar ──────
  static const _totalSec = 5 * 60;
  int _remaining = _totalSec;
  Timer? _timer;

  static const _games = [
    {'id': 'word_match',  'name': 'Kelime Eşleştirme', 'emoji': '🔤',
     'desc': 'Zıt anlamlıları eşleştir'},
    {'id': 'memory',      'name': 'Hafıza Kartları',    'emoji': '🃏',
     'desc': 'Kartları ezberle ve eşleştir'},
    {'id': 'math_blitz',  'name': 'Matematik Blitz',    'emoji': '🔢',
     'desc': 'Hızlı aritmetik soruları çöz'},
    {'id': 'bubble_pop',  'name': 'Balon Patlatma',     'emoji': '🫧',
     'desc': 'Sıralı sayıları patlat'},
    {'id': 'word_chain',  'name': 'Kelime Zinciri',     'emoji': '🔗',
     'desc': 'Son harfle yeni kelime türet'},
  ];

  @override
  void initState() {
    super.initState();
    _startGlobalTimer();
  }

  void _startGlobalTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 0) {
        _timer?.cancel();
        _onTimeUp();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  // 5 dk doldu → oyun hakkı sıfırla, ana ekrana dön
  void _onTimeUp() {
    StorageService.i.setGamesUnlocked(false);   // Bir sonraki pomodoroya kadar kilitli
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeStr {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // Oyun ekranına geçerken kalan süreyi ilet — sayaç durmaz
  void _openGame(BuildContext ctx, String id) {
    final screen = _screenFor(id, _remaining);
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen)).then((_) {
      // Oyundan döndüğünde sayaç zaten GamesMenu'da çalışmaya devam ediyordu
      if (_remaining <= 0) _onTimeUp();
    });
  }

  Widget _screenFor(String id, int remainingSec) {
    switch (id) {
      case 'word_match':  return WordMatchGame(remainingSeconds: remainingSec);
      case 'memory':      return MemoryGame(remainingSeconds: remainingSec);
      case 'math_blitz':  return MathBlitzGame(remainingSeconds: remainingSec);
      case 'bubble_pop':  return BubblePopGame(remainingSeconds: remainingSec);
      case 'word_chain':  return WordChainGame(remainingSeconds: remainingSec);
      default:            return WordMatchGame(remainingSeconds: remainingSec);
    }
  }

  Widget _buildTimerHeader() {
    final pct = _remaining / _totalSec;
    final color = pct > 0.4
        ? Colors.greenAccent
        : pct > 0.15
            ? Colors.orange
            : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .5)),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('🎮 Oyun Süresi',
            style: TextStyle(color: Colors.white70,
              fontWeight: FontWeight.bold, fontSize: 14)),
          Text(_timeStr,
            style: TextStyle(color: color, fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'SpaceMono')),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: pct,
          backgroundColor: Colors.white12,
          color: color,
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 6),
        const Text('Süre dolunca ana ekrana dönülür — oyunlar arasında sayaç durmaz',
          style: TextStyle(color: Colors.white38, fontSize: 11),
          textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildGameCard(BuildContext ctx, Map game) {
    final level = StorageService.i.getGameLevel(game['id']!);
    return GestureDetector(
      onTap: () => _openGame(ctx, game['id']!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: .3)),
        ),
        child: Row(children: [
          Text(game['emoji']!, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(game['name']!, style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              Text(game['desc']!, style: const TextStyle(
                color: Colors.white54, fontSize: 12)),
            ],
          )),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: .15),
              borderRadius: BorderRadius.circular(12)),
            child: Text('Lv.$level', style: const TextStyle(
              color: Color(0xFFFF6B35), fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: Text('Oyunlar', style: GoogleFonts.bebasNeue(
        fontSize: 26, color: const Color(0xFFFF6B35), letterSpacing: 2)),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildTimerHeader(),
        ..._games.map((g) => _buildGameCard(ctx, g)),
      ],
    ),
  );
}
