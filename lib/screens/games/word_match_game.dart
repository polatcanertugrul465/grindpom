import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class WordMatchGame extends StatefulWidget {
  final int remainingSeconds;   // GamesMenu'dan gelir
  const WordMatchGame({super.key, required this.remainingSeconds});
  @override
  State<WordMatchGame> createState() => _WordMatchState();
}

class _WordMatchState extends State<WordMatchGame> {
  static const _id = 'word_match';
  static const _pairs = [
    ['Büyük', 'Küçük'], ['Hızlı', 'Yavaş'], ['Mutlu', 'Üzgün'],
    ['Açık', 'Kapalı'], ['Sıcak', 'Soğuk'], ['Eski', 'Yeni'],
    ['Güzel', 'Çirkin'], ['Güçlü', 'Zayıf'], ['Dolu', 'Boş'],
    ['Uzun', 'Kısa'], ['Yukarı', 'Aşağı'], ['İleri', 'Geri'],
  ];

  int _score = 0;
  int _level = 1;
  String? _selected;
  late List<String> _cards;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _buildRound();
  }

  void _buildRound() {
    final r = Random();
    final picked = (_pairs..shuffle(r)).take(3 + _level.clamp(0, 3)).toList();
    _cards = picked.expand((p) => p).toList()..shuffle(r);
    setState(() => _selected = null);
  }

  void _onTap(String word) {
    if (_selected == null) {
      setState(() => _selected = word);
      return;
    }
    final match = _pairs.any((p) =>
      (p[0] == _selected && p[1] == word) ||
      (p[1] == _selected && p[0] == word));

    if (match) {
      _score += 10;
      if (_score >= _level * 50) {
        _level++;
        StorageService.i.saveGameProgress(_id, _level, _score);
      }
      _buildRound();
    } else {
      setState(() => _selected = null);
    }
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: Text('Kelime Eşleştirme  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      actions: [Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(child: Text('$_score puan',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontWeight: FontWeight.bold))),
      )],
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Sadece gösterim — sayaç GamesMenu'da çalışıyor
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 12),
        const Text('Zıt anlamlıları eşleştir',
          style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 20),
        Expanded(child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12, crossAxisSpacing: 12,
          children: _cards.map((w) {
            final sel = w == _selected;
            return GestureDetector(
              onTap: () => _onTap(w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: sel
                    ? const Color(0xFFFF6B35).withValues(alpha: .25)
                    : const Color(0xFF1E1E2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sel ? const Color(0xFFFF6B35) : Colors.white12)),
                child: Center(child: Text(w,
                  style: TextStyle(
                    color: sel ? const Color(0xFFFF6B35) : Colors.white,
                    fontSize: 16, fontWeight: FontWeight.bold))),
              ),
            );
          }).toList(),
        )),
      ]),
    ),
  );
}
