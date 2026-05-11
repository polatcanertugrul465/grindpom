import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class MathBlitzGame extends StatefulWidget {
  final int remainingSeconds;
  const MathBlitzGame({super.key, required this.remainingSeconds});
  @override
  State<MathBlitzGame> createState() => _MathBlitzState();
}

class _MathBlitzState extends State<MathBlitzGame> {
  static const _id = 'math_blitz';
  final _rng = Random();
  int _a = 0, _b = 0, _correct = 0;
  late List<int> _options;
  int _score = 0, _level = 1;
  String _op = '+';

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
    _next();
  }

  void _next() {
    _op = _level < 3 ? '+' : ['+', '-', '×'][_rng.nextInt(3)];
    _a = _rng.nextInt(10 * _level) + 1;
    _b = _rng.nextInt(10) + 1;
    _correct = _op == '+' ? _a + _b : _op == '-' ? _a - _b : _a * _b;
    final wrong = List.generate(3, (_) {
      int v;
      do { v = _correct + _rng.nextInt(11) - 5; } while (v == _correct);
      return v;
    });
    _options = [...wrong, _correct]..shuffle(_rng);
    setState(() {});
  }

  void _answer(int v) {
    if (v == _correct) {
      _score += 10 * _level;
      if (_score >= _level * 80) {
        _level++;
        StorageService.i.saveGameProgress(_id, _level, _score);
      }
    } else {
      _score = (_score - 5).clamp(0, 9999);
    }
    _next();
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Matematik Blitz  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const Spacer(),
        Text('$_a $_op $_b = ?',
          style: const TextStyle(color: Colors.white,
            fontSize: 52, fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          mainAxisSpacing: 14, crossAxisSpacing: 14,
          children: _options.map((v) => GestureDetector(
            onTap: () => _answer(v),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12)),
              child: Center(child: Text('$v',
                style: const TextStyle(color: Colors.white,
                  fontSize: 28, fontWeight: FontWeight.bold))),
            ),
          )).toList(),
        ),
        const Spacer(),
        Text('$_score puan',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
      ]),
    ),
  );
}
