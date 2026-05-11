import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../widgets/game_timer_bar.dart';

class WordChainGame extends StatefulWidget {
  final int remainingSeconds;
  const WordChainGame({super.key, required this.remainingSeconds});
  @override
  State<WordChainGame> createState() => _WordChainState();
}

class _WordChainState extends State<WordChainGame> {
  static const _id = 'word_chain';
  static const _pool = [
    'araba','at','top','nar','ev','ağaç','çiçek','kalem','masa','kedi',
    'it','taş','çay','yol','dal','limon','nehir','resim','sis','kağıt',
    'toprak','renk','kule','elma','dilek','kapı','arı','ot','ip','ada',
  ];

  final _ctrl  = TextEditingController();
  final _used  = <String>[];
  String _current = 'araba';
  int _score = 0, _level = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _level = StorageService.i.getGameLevel(_id);
  }

  void _submit() {
    final word = _ctrl.text.trim().toLowerCase();
    _ctrl.clear();
    if (word.isEmpty) return;

    final lastChar = _current[_current.length - 1];
    if (word[0] != lastChar) {
      setState(() => _error = '❌ Kelime "$lastChar" ile başlamalı!');
      return;
    }
    if (_used.contains(word)) {
      setState(() => _error = '❌ Bu kelime zaten kullanıldı!');
      return;
    }
    if (!_pool.contains(word)) {
      setState(() => _error = '❌ Kelimeyi tanımıyorum!');
      return;
    }

    _used.add(word);
    _score += 15;
    if (_score >= _level * 60) {
      _level++;
      StorageService.i.saveGameProgress(_id, _level, _score);
    }
    setState(() { _current = word; _error = null; });
  }

  @override
  Widget build(BuildContext ctx) => Scaffold(
    backgroundColor: const Color(0xFF0A0A0F),
    appBar: AppBar(backgroundColor: Colors.transparent,
      title: Text('Kelime Zinciri  Lv.$_level',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        GameTimerBar(remainingSeconds: widget.remainingSeconds),
        const SizedBox(height: 20),
        Text('Mevcut: $_current',
          style: const TextStyle(color: Color(0xFFFF6B35),
            fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('"${_current[_current.length-1]}" harfi ile başlayan kelime gir',
          style: const TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 24),
        TextField(
          controller: _ctrl, autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Kelime yaz...',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true, fillColor: const Color(0xFF1E1E2E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send_rounded, color: Color(0xFFFF6B35)),
              onPressed: _submit),
          ),
          onSubmitted: (_) => _submit(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        ],
        const SizedBox(height: 20),
        Text('$_score puan  •  ${_used.length} kelime',
          style: const TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        Expanded(child: ListView(
          reverse: true,
          children: _used.reversed.map((w) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text('✅ $w',
              style: const TextStyle(color: Colors.white60)),
          )).toList(),
        )),
      ]),
    ),
  );
}
