import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static StorageService? _instance;
  static StorageService get i => _instance ??= StorageService._();
  StorageService._();

  late SharedPreferences _p;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  // ── XP & Level ─────────────────────────────────────────────────
  int  get xp          => _p.getInt('xp') ?? 0;
  int  get pomodoros   => _p.getInt('pomodoros') ?? 0;
  bool get penalty     => _p.getBool('penalty') ?? false;
  bool get focusLocked => _p.getBool('focus_locked') ?? false;

  Future<void> setXP(int v)        => _p.setInt('xp', v);
  Future<void> setPomodoros(int v) => _p.setInt('pomodoros', v);
  Future<void> setPenalty(bool v)  => _p.setBool('penalty', v);

  // ── Cinsiyet ───────────────────────────────────────────────────
  String? get gender => _p.getString('gender');
  Future<void> setGender(String v) => _p.setString('gender', v);

  // ── Oyun Levelleri (her oyun için ayrı key) ────────────────────
  int getGameLevel(String gameId) => _p.getInt('game_level_$gameId') ?? 1;
  int getGameXP(String gameId)    => _p.getInt('game_xp_$gameId') ?? 0;

  Future<void> saveGameProgress(String gameId, int level, int xp) async {
    await _p.setInt('game_level_$gameId', level);
    await _p.setInt('game_xp_$gameId', xp);
  }

  // ── Oyun kilit durumu (sadece pomodoro sonrası açık) ───────────
  bool get gamesUnlocked => _p.getBool('games_unlocked') ?? false;
  Future<void> setGamesUnlocked(bool v) => _p.setBool('games_unlocked', v);

  // ── Açık karakterler (id listesi JSON) ────────────────────────
  List<int> get unlockedCharacters {
    final s = _p.getString('unlocked_chars') ?? '[1,16]';
    return List<int>.from(jsonDecode(s));
  }

  Future<void> unlockCharacter(int id) async {
    final list = unlockedCharacters;
    if (!list.contains(id)) {
      list.add(id);
      await _p.setString('unlocked_chars', jsonEncode(list));
    }
  }

  // ── Seçili karakter ───────────────────────────────────────────
  int get selectedCharId => _p.getInt('selected_char') ?? 1;
  Future<void> setSelectedChar(int id) => _p.setInt('selected_char', id);
}
