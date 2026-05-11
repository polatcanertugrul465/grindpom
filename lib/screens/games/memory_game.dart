import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class MemoryGame extends StatefulWidget {
  final int remainingSeconds;
  const MemoryGame({super.key, required this.remainingSeconds});
  @override
  State<MemoryGame> createState() => _MemoryState();
}

class _MemoryState extends State<MemoryGame> {
  static const _id = 'memory';
  static const _emojis = ['🍎','🚀','🌙','⚡','🎯','🔥','💎','🌊','🎵','🦋'];

  late List<String> _cards;
  List<int> _flipped = [];
  List<int> _matched = [];
  bool _checking     = false;
  int _score = 0, _level = 1;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _buildDeck();
  }

  void _buildDeck() {
    final count = 4 + (_level * 2).clamp(0, 6);
    final picked = _emojis.take(count).toList();
    _cards = [...picked, ...picked]..shuffle(Random());
    setState(() { _flipped = []; _matched = []; });
  }

  void _flip(int i) {
    if (_checking || _flipped.contains(i) || _matched.contains(i)) return;
    setState(() => _flipped.add(i));
    if (_flipped.length == 2) {
      _checking = true;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (_cards[_flipped[0]] == _cards[_flipped[1]]) {
          _matched.addAll(_flipped);
          _score += 20;
          if (_matched.length == _cards.length) {
            _level++;
            StorageService.i.saveGameProgress(_id, _level, _score);
            _buildDeck();
          }
        }
        setState(() { _flipped = []; _checking = false; });
      });
    }
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Hafıza Kartları  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 16),
        Expanded(child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
          itemCount: _cards.length,
          itemBuilder: (_, i) {
            final show = _flipped.contains(i) || _matched.contains(i);
            return GestureDetector(
              onTap: () => _flip(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: _matched.contains(i)
                    ? Colors.green.shade900
                    : show ? const Color(0xFF2E2E4E) : const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(
                  show ? _cards[i] : '?',
                  style: TextStyle(fontSize: show ? 28 : 22,
                    color: show ? null : Colors.white))),
              ),
            );
          },
        )),
      ]),
    ),
  );
}
