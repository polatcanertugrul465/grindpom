import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class BubblePopGame extends StatefulWidget {
  final int remainingSeconds;
  const BubblePopGame({super.key, required this.remainingSeconds});
  @override
  State<BubblePopGame> createState() => _BubbleState();
}

class _BubbleState extends State<BubblePopGame> {
  static const _id = 'bubble_pop';
  final _rng = Random();
  late List<int> _numbers;
  int _next = 1, _score = 0, _level = 1;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _build();
  }

  void _build() {
    final count = 9 + _level * 3;
    _numbers = List.generate(count, (i) => i + 1)..shuffle(_rng);
    setState(() => _next = 1);
  }

  void _pop(int n) {
    if (n != _next) return;
    _score += 5;
    _next++;
    if (_numbers.where((x) => x >= _next).isEmpty) {
      _level++;
      StorageService.i.saveGameProgress(_id, _level, _score);
      _build();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Balon Patlatma  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 8),
        Text('Sıradaki: $_next',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Expanded(child: GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 10, crossAxisSpacing: 10,
          children: _numbers.map((n) {
            final popped = n < _next;
            return GestureDetector(
              onTap: () => _pop(n),
              child: AnimatedOpacity(
                opacity: popped ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4A90D9 + (n * 777777) % 0x444444),
                    boxShadow: [BoxShadow(
                      color: Colors.blue.withValues(alpha: .3), blurRadius: 8)]),
                  child: Center(child: Text('$n',
                    style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16))),
                ),
              ),
            );
          }).toList(),
        )),
      ]),
    ),
  );
}
